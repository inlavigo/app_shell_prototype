// @license
// Copyright (c) inlavigo
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'dart:async';
import 'dart:collection';

import 'package:gg_json/gg_json.dart';
import 'package:gg_tree/gg_tree.dart';
import 'package:supply_chain/supply_chain.dart';

import '../shell/shell.dart';
import '../shell/shell_reader.dart';
import '../shell/shell_texts.dart';
import '../tree_supply/realtime.dart';
import '../tree_supply/tree_supply.dart';
import '../ui_tree/ui_node.dart';
import '../ui_tree/ui_text.dart';

// #############################################################################
/// A document that is only created when somebody reads it
class LazyJson {
  /// Constructor
  LazyJson(this.revision, this._read);

  /// Grows whenever the document has changed
  final int revision;

  /// The document
  late final Json json = _read();

  final Json Function() _read;
}

// #############################################################################
/// The interface of the shell to the outside: a scope `shell` in the supply
/// chain.
///
/// - Everything the shell shows can be read. These nodes mirror the UI tree
///   and cannot be written.
/// - `navigation/request`, `actions/run` and `values/set` are the only
///   inputs. Each takes a list of commands. So nothing gets lost when
///   several commands are given at once.
/// - `lastResult`, `log` and `settled` are the answers.
class ShellSupply {
  // ...........................................................................
  /// Constructor
  /// - [shell] The shell
  /// - [parent] The scope the scope `shell` is created in
  ShellSupply({required this.shell, required Scope parent}) {
    scope = const ScopeBluePrint(key: 'shell').instantiate(scope: parent);
    _initSources();
    _initState();
    _initInputs();
  }

  /// The shell
  final Shell shell;

  /// The scope `shell`
  late final Scope scope;

  /// The languages of the user, the preferred one first
  late final Node<List<String>> languages;

  /// The language code outside reads the screen in
  late final Node<String> outsideLanguage;

  /// Has everything come to rest?
  late final Node<bool> settled;

  /// The answers to the last commands, the newest one last
  late final Node<List<Json>> log;

  /// Is called with each command from outside
  void Function(Json command, ShellResult result) onCommand = (_, _) {};

  // ...........................................................................
  /// Has the shell read again. Call it when something has changed the tree
  /// does not know about, e.g. a history or the status of a step.
  void refresh() {
    if (!scope.isDisposed) {
      _revision.product = _revision.product + 1;
    }
  }

  // ...........................................................................
  /// Removes the interface
  void dispose() => scope.dispose();

  // ######################
  // Private
  // ######################

  late final Node<int> _revision;
  late final Node<Json> _lastResult;

  static const _logLength = 50;

  // ...........................................................................
  void _initSources() {
    languages = _source('languages', shell.languages);
    outsideLanguage = _source('outsideLanguage', fallbackLanguage);
    settled = _source('settled', true);
    log = _source('log', const <Json>[]);
    _lastResult = _source('lastResult', const <String, dynamic>{});
    _revision = _source('revision', 0);
  }

  // ...........................................................................
  /// Reads the shell once per change and hands the parts out as nodes
  void _initState() {
    TreeSupply.addFilter(
      scope: scope,
      key: 'surface',
      matches: _concernsSurface,
    );

    NodeBluePrint<Json>(
      key: 'state',
      initialProduct: _read(),
      suppliers: const ['surface', 'revision', 'languages'],
      produce: (_, _, _) => _read(),
    ).addTo(scope);

    _derive(scope, 'workflow');
    _derive(scope, 'undo');
    _derive(scope, 'prompt');
    _derive(scope, 'origins');

    final navigation = _child('navigation');
    _derive(navigation, 'uri');
    _derive(navigation, 'positions');
    _derive(navigation, 'activePlaces');

    final slots = _child('slots');
    for (final slot in UiSlot.all) {
      _derive(slots, slot, within: 'slots');
    }

    _document('screen', () {
      final language = outsideLanguage.product;
      return ShellReader(shell, languages: [language]).screen;
    });
    _document('uiTree', shell.tree.toJson);
  }

  // ...........................................................................
  Json _read() {
    final reader = ShellReader(shell);
    return {
      'slots': reader.slots,
      'origins': reader.origins,
      'workflow': reader.workflow,
      'prompt': reader.prompt,
      'undo': {'canUndo': shell.canUndo, 'canRedo': shell.canRedo},
      'uri': '${shell.navigation.uri}',
      'positions': shell.navigation.positions,
      'activePlaces': [for (final e in shell.navigation.places) e.node.path],
    };
  }

  // ...........................................................................
  /// App data do not change what the shell shows. When they do, because a
  /// step depends on them, the shell asks for it with [refresh].
  static bool _concernsSurface(TreeChange<Json> change) =>
      change is! TreeDataChange<Json> ||
      !change.dataPath.startsWith(UiKey.values);

  // ...........................................................................
  Scope _child(String key) =>
      ScopeBluePrint(key: key).instantiate(scope: scope);

  // ...........................................................................
  Node<T> _source<T>(String key, T initial, {Scope? scope}) => NodeBluePrint<T>(
    key: key,
    initialProduct: initial,
  ).addTo(scope ?? this.scope);

  // ...........................................................................
  /// Adds a node with one part of the state. It only produces when its part
  /// has changed.
  void _derive(Scope scope, String key, {String? within}) {
    Object? pick(Json state) =>
        within == null ? state[key] : (state[within] as Json)[key];

    NodeBluePrint<Object?>(
      key: key,
      initialProduct: pick(_read()),
      suppliers: const ['shell/state'],
      propagateOnChangeOnly: true,
      changeComparator: _isEqual,
      produce: (components, _, _) => pick(components.first as Json),
    ).addTo(scope);
  }

  // ...........................................................................
  void _document(String key, Json Function() read) {
    var revision = 0;
    NodeBluePrint<LazyJson>(
      key: key,
      initialProduct: LazyJson(0, read),
      suppliers: const ['shell/state', 'tree/changes', 'outsideLanguage'],
      produce: (_, _, _) => LazyJson(++revision, read),
    ).addTo(scope);
  }

  // ######################
  // Commands
  // ######################

  // ...........................................................................
  void _initInputs() {
    _input(scope.child('navigation')!, 'request', (command) {
      final target = command['target'] as String;
      return shell.navigate(target);
    });

    _input(_child('actions'), 'run', (command) {
      final path = command['place'] as String?;
      final place = path == null ? null : shell.tree.childByPathOrNull(path);
      return path != null && place == null
          ? ShellResult.refused(ShellText.noSuchPlace)
          : shell.run(command['action'] as String, place: place);
    });

    _input(_child('values'), 'set', (command) {
      final path = command['element'] as String;
      final element = shell.tree.childByPathOrNull(path);
      return element == null
          ? ShellResult.refused(ShellText.noSuchElement(path))
          : shell.setValue(element, command['value'] as Object?);
    });
  }

  // ...........................................................................
  /// Adds an input with a node behind it that carries the commands out
  void _input(
    Scope scope,
    String key,
    ShellResult Function(Json command) execute,
  ) {
    final input = _source<List<Json>>(key, const [], scope: scope);
    var isScheduled = false;

    void handle() {
      isScheduled = false;
      final commands = input.product;
      if (commands.isEmpty || this.scope.isDisposed) {
        return;
      }
      input.product = const [];
      _commands.addAll([for (final command in commands) (command, execute)]);
      _carryOutNext();
    }

    NodeBluePrint<int>(
      key: '${key}Handler',
      initialProduct: 0,
      suppliers: [key],
      produce: (components, previous, _) {
        // Nodes must not write to other nodes while they produce
        if (!isScheduled) {
          isScheduled = true;
          scheduleMicrotask(handle);
        }
        return previous + 1;
      },
    ).addTo(scope);
  }

  // ...........................................................................
  /// Carries out one command per turn of the event loop. So every command
  /// meets the state the one before has left, the supply chain included, and
  /// every answer can be read before the next one comes.
  void _carryOutNext() {
    if (_isBusy || _commands.isEmpty || scope.isDisposed) {
      return;
    }

    _isBusy = true;
    final (command, execute) = _commands.removeFirst();
    _answer(command, _executeSafely(command, execute));
    Timer.run(() {
      _isBusy = false;
      _carryOutNext();
    });
  }

  final Queue<(Json, ShellResult Function(Json))> _commands = Queue();
  bool _isBusy = false;

  // ...........................................................................
  ShellResult _executeSafely(
    Json command,
    ShellResult Function(Json command) execute,
  ) {
    // What comes from outside may be anything. It must not break the app,
    // nor keep the commands after it from being carried out.
    try {
      final refusal = shell.access.refusalOf(
        action: command['action'] as String?,
      );
      return refusal == null ? execute(command) : ShellResult.refused(refusal);
    } catch (error) {
      return ShellResult.refused('$error');
    }
  }

  // ...........................................................................
  void _answer(Json command, ShellResult result) {
    final answer = {
      ...command,
      'isOk': result.isOk,
      if (!result.isOk)
        'reason': pickText(result.reason, [outsideLanguage.product]),
    };

    _lastResult.product = answer;
    final entries = [...log.product, answer];
    log.product = entries.length > _logLength
        ? entries.sublist(entries.length - _logLength)
        : entries;
    refresh();
    onCommand(command, result);
  }

  // ...........................................................................
  static bool _isEqual(Object? a, Object? b) => switch ((a, b)) {
    (final Map<Object?, Object?> a, final Map<Object?, Object?> b) =>
      a.length == b.length &&
          a.entries.every(
            (e) => b.containsKey(e.key) && _isEqual(e.value, b[e.key]),
          ),
    (final List<Object?> a, final List<Object?> b) =>
      a.length == b.length && a.indexed.every((e) => _isEqual(e.$2, b[e.$1])),
    _ => a == b,
  };
}
