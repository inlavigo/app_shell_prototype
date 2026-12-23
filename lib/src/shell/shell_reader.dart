// @license
// Copyright (c) inlavigo
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:gg_json/gg_json.dart';
import 'package:gg_tree/gg_tree.dart';

import '../ui_tree/ui_node.dart';
import '../ui_tree/ui_text.dart';
import '../ui_tree/ui_value.dart';
import '../ui_tree/ui_value.dart' as ui show elementsOf;
import '../workflow/flow.dart';
import 'place.dart';
import 'shell.dart';
import 'shell_action.dart';
import 'slot_resolver.dart';

// #############################################################################
/// Reads what the shell shows right now as JSON.
///
/// The widgets of the shell show it, and code outside reads the same. Texts
/// are given in the language asked for, whatever the screen shows.
class ShellReader {
  /// Constructor
  /// - [languages] By default the languages of the user
  ShellReader(this.shell, {List<String>? languages})
    : _languages = languages ?? shell.languages,
      _places = shell.navigation.places,
      _rents = shell.rents;

  /// The shell to be read
  final Shell shell;

  // ######################
  // Slots
  // ######################

  // ...........................................................................
  /// What is shown in the slots
  Json get slots => {
    UiSlot.navLeft: _button(UiSlot.navLeft),
    UiSlot.navRight: _button(UiSlot.navRight),
    UiSlot.icon: _valueOf(UiSlot.icon),
    UiSlot.title: _title,
    UiSlot.subtitle: _subtitle,
    UiSlot.toolbar: _toolbar(UiSlot.toolbar),
    UiSlot.toolbarGlobal: _toolbar(UiSlot.toolbarGlobal),
    UiSlot.search: _search,
    UiSlot.help: _help,
  };

  // ...........................................................................
  /// Which place rents which slot, and how
  Json get origins => {
    for (final MapEntry(:key, :value) in _rents.entries)
      key: '${value.place.node.path} (${value.by.name})',
  };

  // ######################
  // Workflow
  // ######################

  // ...........................................................................
  /// The steps of the workflow the user is in, or null
  Json? get workflow {
    final place = _places.firstOf(UiKind.workflow);
    return place == null
        ? null
        : {
            'path': place.node.path,
            'label': _text(UiNode(place.node).label),
            'steps': _stepsOf(place.node),
          };
  }

  // ######################
  // Screen
  // ######################

  // ...........................................................................
  /// Everything that is shown, as one document
  Json get screen => {
    'uri': '${shell.navigation.uri}',
    'positions': shell.navigation.positions,
    'slots': slots,
    'workflow': ?workflow,
    'prompt': ?prompt,
    'places': [for (final place in _visiblePlaces) _describe(place)],
  };

  // ...........................................................................
  /// The question waiting for an answer
  Json? get prompt {
    final prompt = shell.prompt;
    return prompt == null
        ? null
        : {...prompt, 'question': _text(prompt['question'])};
  }

  // ...........................................................................
  /// Describes a control for somebody who does not see it
  Json describeElement(Tree<Json> element) {
    final node = UiNode(element);
    final value = UiValue(element);
    final inheritedFrom = value.inheritedFrom;
    final action = element.data['action'] as String?;

    return {
      'path': element.path,
      'label': _text(node.label),
      if (node.help != null) 'help': _text(node.help),
      'control': ?value.control,
      if (action != null)
        // The action works on the place the button is on
        ..._describeAction(action, element.parent!)
      else if (value.control != null) ...{
        'value': value.value,
        if (inheritedFrom != null)
          'inheritedFrom': _text(UiNode(inheritedFrom).label),
        for (final limit in ['min', 'max', 'step', 'unit', 'maxLength'])
          limit: ?element.data[limit],
        if (value.control == 'choice')
          'options': [
            for (final option in value.options)
              {
                'value': option['value'],
                'label': _text(option['label'] ?? option['value']),
              },
          ],
      },
    };
  }

  // ...........................................................................
  /// The controls of a place: its own ones, and those of the data it shows
  static Iterable<Tree<Json>> elementsOf(Tree<Json> place) =>
      ui.elementsOf(place);

  // ######################
  // Private
  // ######################

  final List<String> _languages;
  final List<Place> _places;
  final Map<String, SlotRent> _rents;

  // ...........................................................................
  String _text(Object? value) => pickText(value, _languages);

  // ...........................................................................
  Object? _valueOf(String slot) {
    final rent = _rents[slot];
    return rent == null || rent.isEmpty ? null : rent.value;
  }

  // ...........................................................................
  Json? _button(String slot) {
    final value = _valueOf(slot) as Json?;
    final action = value?['action'] as String?;
    return action == null
        ? null
        : {
            ..._describeAction(action, _rents[slot]!.place.node),
            // A place may show the action with another icon or name
            'icon': ?value!['icon'],
            if (value['label'] != null) 'label': _text(value['label']),
          };
  }

  // ...........................................................................
  List<Json> _toolbar(String slot) => [
    for (final id in ((_valueOf(slot) as List?) ?? const []).cast<String>())
      // Without a place renting the search there is nothing to be opened
      if (id != 'search' || _search != null)
        _describeAction(id, _rents[slot]!.place.node),
  ];

  // ...........................................................................
  Json _describeAction(String id, Tree<Json> place) {
    final action = shell.actions[id];
    final context = ActionContext(shell: shell, place: place);
    final reason = action?.blockedBy?.call(context);

    return {
      'action': id,
      'place': place.path,
      'icon': action?.icon ?? 'circleHelp',
      'label': _text(action?.label ?? id),
      if (action?.help != null) 'help': _text(action!.help),
      'isEnabled': reason == null,
      if (reason != null) 'reason': _text(reason),
      if (action?.isActive?.call(context) ?? false) 'isActive': true,
      if (action?.isDestructive ?? false) 'isDestructive': true,
    };
  }

  // ...........................................................................
  String get _title => _filled(UiSlot.title, _valueOf(UiSlot.title));

  // ...........................................................................
  Json? get _subtitle {
    final value = _valueOf(UiSlot.subtitle);
    if (value == null) {
      return null;
    }

    final hasProgress = value is Json && value['progress'] == true;
    return {
      'text': _filled(UiSlot.subtitle, hasProgress ? value['text'] : value),
      if (hasProgress) 'steps': _stepsOf(_rents[UiSlot.subtitle]!.place.node),
    };
  }

  // ...........................................................................
  Json? get _search {
    final value = _valueOf(UiSlot.search) as Json?;
    return value == null
        ? null
        : {
            'tenant': value['tenant'],
            'place': _rents[UiSlot.search]!.place.node.path,
            'hint': _text(
              value['hint'] ?? text('Search', de: 'Suchen', fr: 'Chercher'),
            ),
            'isOpen': shell.isSearching,
          };
  }

  // ...........................................................................
  /// The help of the element the user has touched, else the one of the place
  Json? get _help {
    final focused = shell.focused;
    if (focused != null && UiNode(focused).help != null) {
      return {
        'label': _text(UiNode(focused).label),
        'text': _text(UiNode(focused).help),
        'path': focused.path,
      };
    }

    final rent = _rents[UiSlot.help];
    return rent == null || rent.isEmpty
        ? null
        : {
            'label': _text(UiNode(rent.place.node).label),
            'text': _text(rent.value),
            'path': rent.place.node.path,
          };
  }

  // ...........................................................................
  List<Json> _stepsOf(Tree<Json> workflow) {
    final flow = Flow(workflow);
    return [
      for (final step in flow.steps)
        {
          'path': step.path,
          'label': _text(UiNode(step).label),
          'status': flow.statusOf(step, shell.reportOf(step)?.status).name,
        },
    ];
  }

  // ...........................................................................
  /// Fills the placeholders of a text shown in a slot
  String _filled(String slot, Object? value) {
    final rent = _rents[slot];
    if (rent == null || value == null) {
      return '';
    }

    final Place(:node, :active) = rent.place;
    return fillText(
      _text(value),
      (name) => switch (name) {
        'self' => _text(UiNode(node).label),
        'label' => _text(UiNode(active).label),
        'crumbs' => _crumbs(from: node, to: active),
        // Everything else is app data of the active place
        _ => _text(active.getOrNull<Object>('#${UiKey.values}/$name')),
      },
    );
  }

  // ...........................................................................
  String _crumbs({required Tree<Json> from, required Tree<Json> to}) => [
    for (final place in to.ancestors(includeSelf: true, startAtRoot: true))
      if (_isCrumb(place, below: from)) _text(UiNode(place).label),
  ].join(' · ');

  // ...........................................................................
  static bool _isCrumb(Tree<Json> place, {required Tree<Json> below}) =>
      place.data['crumb'] != false &&
      UiNode(place).label != null &&
      place.ancestors(includeSelf: true).contains(below);

  // ...........................................................................
  /// The active places that are not covered by a modal place or an overlay
  Iterable<Tree<Json>> get _visiblePlaces sync* {
    final seen = <Tree<Json>>{};
    for (final Place(:active) in _places) {
      if (!seen.add(active)) {
        continue;
      }
      yield active;

      final covers = UiNode(active).upwards
          .takeWhile((e) => UiNode(e).kind != UiKind.region)
          .any((e) => UiNode(e).isModal);
      final region = UiNode(active).upwards
          .where((e) => UiNode(e).kind == UiKind.region)
          .firstOrNull;
      if (covers || (region != null && UiNode(region).isOverlay)) {
        return;
      }
    }
  }

  // ...........................................................................
  Json _describe(Tree<Json> place) => {
    'path': place.path,
    'label': _text(UiNode(place).label),
    if (UiNode(place).help != null) 'help': _text(UiNode(place).help),
    if (place.data['question'] != null)
      'question': _text(place.data['question']),
    'elements': [for (final e in elementsOf(place)) describeElement(e)],
    'leadsTo': [
      for (final target in _targetsOf(place))
        {'path': target.path, 'label': _text(UiNode(target).label)},
    ],
  };

  // ...........................................................................
  /// The places the user can open from [place]
  static Iterable<Tree<Json>> _targetsOf(Tree<Json> place) sync* {
    final region = UiNode(place).upwards
        .where((e) => UiNode(e).kind == UiKind.region)
        .firstOrNull;

    if (UiNode(place).kind == UiKind.item && region != null) {
      yield* region.lsNodesWhere(
        (e) => UiNode(e).kind == UiKind.item && !identical(e, place),
      );
      return;
    }

    const notOpened = {UiKind.element, UiKind.data, UiKind.region, UiKind.step};
    final beside = identical(place.parent, region)
        ? place.parent?.children ?? const <Tree<Json>>[]
        : const <Tree<Json>>[];
    yield* [
      ...place.children,
      ...beside,
    ].where((e) => !identical(e, place) && !notOpened.contains(UiNode(e).kind));
  }
}
