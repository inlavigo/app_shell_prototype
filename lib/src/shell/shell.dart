// @license
// Copyright (c) inlavigo
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:gg_json/gg_json.dart';
import 'package:gg_tree/gg_tree.dart';

import '../ui_tree/ui_node.dart';
import '../ui_tree/ui_rules.dart';
import '../ui_tree/ui_text.dart';
import '../ui_tree/ui_value.dart';
import '../undo/undo.dart';
import '../workflow/flow.dart';
import 'place.dart';
import 'shell_action.dart';
import 'shell_texts.dart';
import 'slot_resolver.dart';

// #############################################################################
/// The answer to a command
class ShellResult {
  /// The command was carried out
  const ShellResult.ok() : reason = null;

  /// The command was refused
  const ShellResult.refused(Object this.reason);

  /// Why the command was refused, a text in several languages
  final Object? reason;

  /// Was the command carried out?
  bool get isOk => reason == null;
}

// #############################################################################
/// What an app says about a step of a workflow
class StepReport {
  /// Constructor
  const StepReport({required this.status, this.blockedBy});

  /// `done`, `problem` or `pending`
  final String status;

  /// Why the user cannot go on yet
  final Object? blockedBy;
}

// #############################################################################
/// The shell: takes commands and keeps the state of the surface in the UI
/// tree. It shows nothing itself and knows neither widgets nor a router.
class Shell {
  /// Constructor
  /// - [tree] The UI tree
  /// - [navigation] Moves the user within the tree
  /// - [actions] All actions the tree refers to, by their ids
  /// - [rules] What places rent by their kind
  Shell({
    required this.tree,
    required this.navigation,
    required this.actions,
    UiRules? rules,
    this._languages = const [fallbackLanguage],
  }) : _resolver = SlotResolver(rules ?? UiRules());

  /// The UI tree
  final Tree<Json> tree;

  /// Moves the user within the tree
  final ShellNavigation navigation;

  /// All actions the tree refers to
  final Map<String, ShellAction> actions;

  /// The languages of the user, the preferred one first
  List<String> get languages => _languages;
  set languages(List<String> value) {
    _languages = value;
    onLanguagesChange(value);
  }

  /// Is called when the user has chosen other languages
  void Function(List<String> languages) onLanguagesChange = (_) {};

  /// Asks the app for the status of a step
  StepReport? Function(Tree<Json> step) reportOf = (_) => null;

  /// Outside control may be limited, see [ShellAccess]
  ShellAccess access = const ShellAccess();

  /// Is called when something has changed the tree does not know about: the
  /// history of a place, or app data a step depends on
  void Function() onStateChange = () {};

  // ######################
  // Slots
  // ######################

  // ...........................................................................
  /// Returns who rents which slot right now
  Map<String, SlotRent> get rents => _resolver.resolve(navigation.places);

  // ...........................................................................
  /// Returns a text in the first language of the user it has
  String textOf(Object? value) => pickText(value, languages);

  // ######################
  // Commands
  // ######################

  // ...........................................................................
  /// Opens a deep link or the path of a node in the UI tree
  ShellResult navigate(String target) {
    final node = tree.childByPathOrNull(target);
    var exists = true;
    if (node != null) {
      navigation.open(node);
    } else {
      exists = navigation.openUri(Uri.parse(target));
    }
    _onNavigated();

    return exists
        ? const ShellResult.ok()
        : ShellResult.refused(ShellText.noSuchPlace);
  }

  // ...........................................................................
  /// Runs an action. It has to be offered: a place rents it for a slot, or
  /// a page that is shown has a button for it. While a question waits, only
  /// its answers are offered.
  /// - [place] The place offering it. By default the one renting it.
  ShellResult run(String id, {Tree<Json>? place}) {
    final action = actions[id];
    if (action == null) {
      return ShellResult.refused(ShellText.noSuchAction(id));
    }

    final offering = _placeOffering(id, place);
    if (offering == null) {
      return ShellResult.refused(
        prompt == null ? ShellText.notOffered : ShellText.waitsForAnswer,
      );
    }

    final context = ActionContext(shell: this, place: offering);
    final reason = action.blockedBy?.call(context);
    if (reason != null) {
      return ShellResult.refused(reason);
    }

    if (action.isDestructive) {
      _prompt = context;
      UiNode(tree).setLive('prompt', {
        'action': id,
        'place': context.place.path,
        'question': action.confirmation,
      });
      return ShellResult.refused(ShellText.waitsForAnswer);
    }

    action.run(context);
    _onNavigated();
    return const ShellResult.ok();
  }

  // ...........................................................................
  /// Returns why an action is not possible right now, or null if it is
  Object? blockedBy(String id, Tree<Json> place) =>
      actions[id]?.blockedBy?.call(ActionContext(shell: this, place: place));

  // ...........................................................................
  /// Sets the value of an element. Null brings the inherited value back.
  /// - [gesture] Changes made with the same gesture are undone together
  ShellResult setValue(Tree<Json> element, Object? value, {Object? gesture}) {
    final target = UiValue(element);
    final reason = target.check(value);
    if (reason != null) {
      return ShellResult.refused(reason);
    }

    edit(
      () => value == null ? target.reset() : target.set(value),
      gesture: gesture,
    );
    return const ShellResult.ok();
  }

  // ######################
  // Prompt
  // ######################

  // ...........................................................................
  /// The question waiting for an answer
  Json? get prompt => UiNode(tree).live['prompt'] as Json?;

  // ...........................................................................
  /// Answers the question. Yes runs the action.
  void answer({required bool yes}) {
    final context = _prompt;
    final id = prompt?['action'] as String?;
    _dropPrompt();

    if (yes && context != null && id != null) {
      actions[id]!.run(context);
      _onNavigated();
    }
  }

  // ######################
  // Changing app data
  // ######################

  // ...........................................................................
  /// Changes app data in the tree. The change goes into the history of the
  /// place the data belong to: the next one above them that keeps a history.
  /// While a child workflow or dialog is open, it goes into its history, so
  /// that cancelling takes everything back. A [change] that fails is taken
  /// back as a whole.
  /// - [gesture] Changes made with the same gesture are undone together
  void edit(void Function() change, {Object? gesture}) {
    if (_isEditing) {
      change();
      return;
    }

    _isEditing = true;
    try {
      final step = UndoStep.record(tree, change, isRecorded: _isAppData);
      final place = _historyPlaceOf(step);
      if (place != null) {
        _historyOf(place).add(step, gesture: gesture);
      }
    } finally {
      _isEditing = false;
      onStateChange();
    }
  }

  // ...........................................................................
  /// Can the last change at the current place be taken back?
  bool get canUndo => _historyOf(_undoPlace).canUndo;

  /// Can a change taken back at the current place be made again?
  bool get canRedo => _historyOf(_undoPlace).canRedo;

  /// Takes the last change at the current place back
  void undo() {
    _historyOf(_undoPlace).undo();
    onStateChange();
  }

  /// Makes the change again that was taken back last
  void redo() {
    _historyOf(_undoPlace).redo();
    onStateChange();
  }

  // ######################
  // Child workflows
  // ######################

  // ...........................................................................
  /// Leaves a child workflow or dialog. All changes made in it are lost.
  void cancelFlow(Tree<Json> flow) {
    // What lies over the flow goes with it, the topmost first
    final open = [for (final place in navigation.places.modal) place.node];
    final above = open.takeWhile((e) => !identical(e, flow));

    for (final place in [if (open.contains(flow)) ...above, flow]) {
      _histories[place]?.undoAll();
      _histories[place] = null;
    }
    _leaveFlow(flow);
  }

  // ...........................................................................
  /// Leaves a workflow or dialog. The changes made in a child workflow
  /// become a single step in the history of the place below.
  void confirmFlow(Tree<Json> flow) {
    final onConfirm = flow.data['onConfirm'] as String?;
    if (onConfirm != null) {
      edit(
        () => actions[onConfirm]!.run(ActionContext(shell: this, place: flow)),
      );
    }
    _leaveFlow(flow);
  }

  // ...........................................................................
  /// Leaves whatever lies on top: a question, the search, a child workflow
  /// from any of its steps, or an overlay. On a desktop the escape key does
  /// it.
  void escape() {
    if (prompt != null) {
      answer(yes: false);
      return;
    }
    if (isSearching) {
      isSearching = false;
      return;
    }

    for (final place in navigation.places) {
      final node = UiNode(place.node);
      if (node.isModal) {
        cancelFlow(place.node);
      } else if (node.isOverlay) {
        navigation.close(place.node);
      } else {
        continue;
      }
      _onNavigated();
      return;
    }
  }

  // ######################
  // Search
  // ######################

  // ...........................................................................
  /// Is the search field shown?
  bool get isSearching => UiNode(tree).live['isSearching'] == true;

  // ...........................................................................
  /// Shows or hides the search field. Hiding it clears the text.
  set isSearching(bool value) {
    UiNode(tree).setLive('isSearching', value ? true : null);
    _searchTenant = value ? _tenantOfSearch : null;
    if (!value) {
      onQuery('');
    }
  }

  /// The place renting the search right now
  Tree<Json>? get _tenantOfSearch {
    final rent = rents[UiSlot.search];
    return rent == null || rent.isEmpty ? null : rent.place.node;
  }

  /// The place the running search belongs to
  Tree<Json>? _searchTenant;

  /// Is called with the text the user searches for
  void Function(String query) onQuery = (_) {};

  // ######################
  // Help
  // ######################

  // ...........................................................................
  /// The element the user has touched last
  Tree<Json>? get focused {
    final path = UiNode(tree).live['focus'] as String?;
    return path == null ? null : tree.childByPathOrNull(path);
  }

  // ...........................................................................
  /// Shows the help of [element] because it was tapped. It stays until the
  /// user goes somewhere else or touches another element.
  void focus(Tree<Json>? element) {
    _tapped = element;
    _writeFocus(element);
  }

  // ...........................................................................
  /// Shows the help of [element] while the mouse is over it. Null brings
  /// back what was shown before.
  void hover(Tree<Json>? element) => _writeFocus(element ?? _tapped);

  // ######################
  // Private
  // ######################

  List<String> _languages;
  final SlotResolver _resolver;

  /// The history of a place lives as long as the place does. A place that
  /// was removed keeps it while an undo step can still bring it back.
  final Expando<UndoHistory> _histories = Expando();
  List<Tree<Json>> _openFlows = const [];
  ActionContext? _prompt;
  Tree<Json>? _tapped;
  bool _isEditing = false;
  String? _lastPosition;

  // ...........................................................................
  static bool _isAppData(String dataPath) =>
      !dataPath.startsWith(UiKey.route) && !dataPath.startsWith(UiKey.live);

  // ...........................................................................
  UndoHistory _historyOf(Tree<Json> place) =>
      _histories[place] ??= UndoHistory();

  // ...........................................................................
  /// The place a step goes into the history of, or null if nobody keeps one
  Tree<Json>? _historyPlaceOf(UndoStep step) {
    final modal = navigation.places.modal.firstOrNull?.node;
    final changed = step.place;
    return modal ??
        (changed == null
            ? null
            : UiNode(changed).upwards.where(_keepsHistory).firstOrNull);
  }

  // ...........................................................................
  static bool _keepsHistory(Tree<Json> place) => UiNode(place).hasUndo;

  // ...........................................................................
  /// The place whose history is used: the first one having one. A modal
  /// place always has one, so that it can be cancelled.
  Tree<Json> get _undoPlace => navigation.places
      .map((e) => e.node)
      .firstWhere(_hasHistory, orElse: () => tree);

  // ...........................................................................
  /// The place a child workflow hands its changes over to
  Tree<Json>? _undoPlaceBelow(Tree<Json> flow) =>
      flow.ancestors().where(_hasHistory).firstOrNull;

  // ...........................................................................
  static bool _hasHistory(Tree<Json> place) =>
      UiNode(place).hasUndo || UiNode(place).isModal;

  // ...........................................................................
  /// The place that offers an action right now, or null if nobody does
  Tree<Json>? _placeOffering(String id, Tree<Json>? place) {
    const answers = {'prompt.yes', 'prompt.no'};
    if (prompt != null || answers.contains(id)) {
      return prompt != null && answers.contains(id) ? tree : null;
    }

    bool isMeant(Tree<Json> candidate) =>
        place == null || identical(candidate, place);
    bool names(Object? value) => switch (value) {
      {'action': final String action} => action == id,
      List() => value.contains(id),
      _ => false,
    };

    final renting = rents.values
        .where((e) => names(e.value))
        .map((e) => e.place.node);
    final shown = {for (final e in navigation.places) e.active};
    final withButton = shown.where(
      (e) => elementsOf(e).any((element) => element.data['action'] == id),
    );

    return [...renting, ...withButton].where(isMeant).firstOrNull;
  }

  // ...........................................................................
  void _dropPrompt() {
    _prompt = null;
    UiNode(tree).setLive('prompt', null);
  }

  // ...........................................................................
  void _leaveFlow(Tree<Json> flow) {
    final target = UiNode(flow).isModal ? flow.parent! : null;
    final above = target ?? navigation.above(flow);
    if (above != null) {
      navigation.open(above);
    }
  }

  // ...........................................................................
  void _writeFocus(Tree<Json>? element) =>
      UiNode(tree).setLive('focus', element?.path);

  // ...........................................................................
  /// Keeps focus, visited steps and histories in line with the position.
  /// Call it whenever the position may have changed.
  void onPositionChange() => _onNavigated();

  // ...........................................................................
  void _onNavigated() {
    final position =
        navigation.uri.replace(query: '').path +
        navigation.positions.toString();
    if (position == _lastPosition) {
      return;
    }
    _lastPosition = position;

    // A question belongs to the place it was asked at, and what is typed
    // into the search to the place renting it
    if (prompt != null) {
      _dropPrompt();
    }
    if (isSearching && !identical(_tenantOfSearch, _searchTenant)) {
      isSearching = false;
    }

    focus(null);
    _updateFlows();
    for (final place in navigation.places) {
      if (UiNode(place.node).kind == UiKind.workflow) {
        Flow(place.node).markVisited();
      }
    }
  }

  // ...........................................................................
  /// Starts a history for each modal place that was opened, and hands the
  /// changes of those that were left over to the place below. Nothing a user
  /// has entered gets lost by leaving a place without cancelling it.
  void _updateFlows() {
    final open = [for (final place in navigation.places.modal) place.node];

    final closed = _openFlows.where((e) => !open.contains(e)).toList();
    final opened = open.where((e) => !_openFlows.contains(e)).toList();
    _openFlows = open;

    for (final flow in closed) {
      final step = _histories[flow]?.takeAll();
      final below = _undoPlaceBelow(flow);
      _histories[flow] = null;
      if (step != null && below != null) {
        _historyOf(below).add(step);
      }
      UiNode(flow).setLive('visited', null);
    }

    // However the user got there, a flow starts with what it has prepared
    for (final flow in opened.reversed) {
      final onStart = flow.data['onStart'] as String?;
      if (onStart != null) {
        edit(
          () => actions[onStart]!.run(ActionContext(shell: this, place: flow)),
        );
      }
    }
  }
}

// #############################################################################
/// Limits what outside code may do with the shell
class ShellAccess {
  /// Constructor
  /// - [isReadOnly] Refuses every command
  /// - [allowedActions] The ids of the actions that may be run. Null allows
  ///   all of them. The list holds for running actions only: opening places
  ///   and setting values stay possible, and an action on the list does all
  ///   it stands for. `flow.confirm` finishes the workflow, `prompt.yes`
  ///   carries out what was asked.
  const ShellAccess({this.isReadOnly = false, this.allowedActions});

  /// Is every command refused?
  final bool isReadOnly;

  /// The ids of the actions that may be run
  final Set<String>? allowedActions;

  // ...........................................................................
  /// Returns why a command is refused, or null if it is allowed.
  /// - [action] The id of the action to be run, if the command runs one
  Object? refusalOf({String? action}) {
    final isAllowed =
        !isReadOnly &&
        (action == null || (allowedActions?.contains(action) ?? true));
    return isAllowed ? null : ShellText.notAllowedFromOutside;
  }
}
