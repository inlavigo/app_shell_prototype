// @license
// Copyright (c) inlavigo
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'dart:async';

import 'package:gg_json/gg_json.dart';
import 'package:supply_chain/supply_chain.dart';

import '../supply/shell_supply.dart';
import '../tree_supply/realtime.dart';

// #############################################################################
/// Controls the shell from outside.
///
/// It uses nothing but the nodes of the scope `shell`. What it can do, an MCP
/// server can do as well: read the screen as a document, open places, run
/// actions, set values, and wait until everything has come to rest.
class ShellRemote {
  // ...........................................................................
  /// Constructor
  /// - [scope] The scope containing the scope `shell`
  /// - [language] The language the screen is read in
  ShellRemote(this.scope, {String language = 'en'}) {
    _node<String>('outsideLanguage').product = language;
    _listener = NodeBluePrint<int>(
      key: 'remoteListener${_count++}',
      initialProduct: 0,
      suppliers: const ['shell/log', 'shell/settled'],
      produce: (_, previous, _) {
        scheduleMicrotask(_check);
        return previous + 1;
      },
    ).addTo(scope);
  }

  /// The scope containing the scope `shell`
  final Scope scope;

  // ...........................................................................
  /// Ends the control. Commands that are not answered yet stay unanswered.
  void dispose() {
    _isDisposed = true;
    _listener.dispose();
  }

  // ######################
  // Read
  // ######################

  // ...........................................................................
  /// Everything that is shown right now
  Json get screen => _node<LazyJson>('screen').product.json;

  /// All places there are
  Json get uiTree => _node<LazyJson>('uiTree').product.json;

  // ######################
  // Command
  // ######################

  // ...........................................................................
  /// Opens a deep link or a place by its path in the UI tree
  Future<Json> navigate(String target) =>
      _command('navigation/request', {'target': target});

  // ...........................................................................
  /// Runs an action
  Future<Json> run(String action, {String? place}) =>
      _command('actions/run', {'action': action, 'place': ?place});

  // ...........................................................................
  /// Sets the value of an element. Null brings an inherited value back.
  Future<Json> setValue(String element, Object? value) =>
      _command('values/set', {'element': element, 'value': value});

  // ...........................................................................
  /// Completes when state and transitions have come to rest
  Future<void> waitUntilSettled() {
    if (_node<bool>('settled').product) {
      return Future.value();
    }
    final completer = Completer<void>();
    _waiting.add(completer);
    return completer.future;
  }

  // ######################
  // Private
  // ######################

  static int _count = 0;
  int _lastId = 0;
  late final Node<int> _listener;
  final Map<String, Completer<Json>> _commands = {};
  final List<Completer<void>> _waiting = [];

  // ...........................................................................
  Node<T> _node<T>(String path) => scope.findNode<T>('shell/$path')!;

  // ...........................................................................
  /// Sends a command when the one before is answered. So commands are
  /// carried out in the order they are given, whatever input they go to.
  Future<Json> _command(String input, Json command) {
    final id = '${_listener.key}-${++_lastId}';
    final completer = _commands[id] = Completer<Json>();

    _lastCommand = _lastCommand.then<Object?>((_) {
      if (_isDisposed) {
        return null;
      }
      final node = _node<List<Json>>(input);
      node.product = [
        ...node.product,
        {'id': id, ...command},
      ];
      return completer.future;
    });
    return completer.future;
  }

  Future<Object?> _lastCommand = Future<Object?>.value();
  bool _isDisposed = false;

  // ...........................................................................
  void _check() {
    for (final answer in _node<List<Json>>('log').product) {
      _commands.remove(answer['id'])?.complete(answer);
    }

    if (_node<bool>('settled').product) {
      for (final completer in _waiting) {
        completer.complete();
      }
      _waiting.clear();
    }
  }
}
