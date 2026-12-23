// @license
// Copyright (c) inlavigo
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:gg_json/gg_json.dart';
import 'package:gg_tree/gg_tree.dart';

// #############################################################################
/// Changes of a tree that belong together. They can be taken back and made
/// again.
class UndoStep {
  UndoStep._(this._changes);

  // ...........................................................................
  /// Runs [edit] and returns what it has changed in the tree below [root].
  ///
  /// - [isRecorded] Tells which data are recorded, by the path of the change
  static UndoStep record(
    Tree<Json> root,
    void Function() edit, {
    bool Function(String dataPath)? isRecorded,
  }) {
    final changes = <TreeChange<Json>>[];

    void listener(TreeChange<Json> change) {
      final isOfInterest =
          change is! TreeDataChange<Json> ||
          (isRecorded?.call(change.dataPath) ?? true);
      if (isOfInterest) {
        changes.add(_snapshot(change));
      }
    }

    root.addListener(listener);
    try {
      edit();
    } catch (_) {
      // Half an edit must not stay: nobody could take it back
      root.removeListener(listener);
      UndoStep._(changes).undo();
      rethrow;
    } finally {
      root.removeListener(listener);
    }
    return UndoStep._(changes);
  }

  // ...........................................................................
  /// Makes one step out of several ones
  factory UndoStep.merge(Iterable<UndoStep> steps) =>
      UndoStep._([for (final step in steps) ...step._changes]);

  // ...........................................................................
  /// Returns true if nothing was changed
  bool get isEmpty => _changes.isEmpty;

  // ...........................................................................
  /// The node the first change was made at. For a node that was removed it
  /// is the parent it had. Null if nothing was changed.
  Tree<Json>? get place => switch (_changes.firstOrNull) {
    null => null,
    TreeRemoveChange(:final parent) => parent,
    final change => change.node,
  };

  // ...........................................................................
  /// Takes the changes back, the last one first
  void undo() => _changes.reversed.forEach(_takeBack);

  // ...........................................................................
  /// Makes the changes again
  void redo() => _changes.forEach(_makeAgain);

  // ######################
  // Private
  // ######################

  final List<TreeChange<Json>> _changes;

  // ...........................................................................
  /// Values in a tree are changed in place. So a change must keep copies.
  static TreeChange<Json> _snapshot(TreeChange<Json> change) =>
      change is TreeDataChange<Json>
      ? TreeDataChange(
          node: change.node,
          dataPath: change.dataPath,
          oldValue: _copy(change.oldValue),
          newValue: _copy(change.newValue),
        )
      : change;

  // ...........................................................................
  static Object? _copy(Object? value) => switch (value) {
    Json() => value.deepCopy(),
    List() => [for (final item in value) _copy(item)],
    _ => value,
  };

  // ...........................................................................
  static void _takeBack(TreeChange<Json> change) {
    switch (change) {
      case TreeDataChange(:final node, :final dataPath, :final oldValue):
        _write(node, dataPath, oldValue);
      case TreeKeyChange(:final node, :final oldKey):
        node.key = oldKey;
      case TreeAddChange(:final node):
        node.parent = null;
      case TreeRemoveChange(:final node, :final parent, :final index):
        _insert(parent, index, node);
      case TreeMoveChange(:final node, :final parent, :final oldIndex):
        _insert(parent, oldIndex, node);
    }
  }

  // ...........................................................................
  static void _makeAgain(TreeChange<Json> change) {
    switch (change) {
      case TreeDataChange(:final node, :final dataPath, :final newValue):
        _write(node, dataPath, newValue);
      case TreeKeyChange(:final node, :final newKey):
        node.key = newKey;
      case TreeAddChange(:final node, :final parent, :final index):
        _insert(parent, index, node);
      case TreeRemoveChange(:final node):
        node.parent = null;
      case TreeMoveChange(:final node, :final parent, :final newIndex):
        _insert(parent, newIndex, node);
    }
  }

  // ...........................................................................
  /// Puts [node] back at [index]. Another history may have changed the
  /// siblings since, so the nearest position there is has to do.
  static void _insert(Tree<Json> parent, int index, Tree<Json> node) {
    final isMove = identical(node.parent, parent);
    final last = parent.children.length - (isMove ? 1 : 0);
    parent.insertChild(index.clamp(0, last), node);
  }

  // ...........................................................................
  static void _write(Tree<Json> node, String path, Object? value) {
    node.remove('./#$path');
    if (value != null) {
      node.set<Object>('./#$path', _copy(value)!, extend: true);
    }
  }
}

// #############################################################################
/// The changes made at one place, independent of all other places
class UndoHistory {
  final List<UndoStep> _done = [];
  final List<UndoStep> _undone = [];
  Object? _gesture;

  /// Is there something to be taken back?
  bool get canUndo => _done.isNotEmpty;

  /// Is there something to be made again?
  bool get canRedo => _undone.isNotEmpty;

  // ...........................................................................
  /// Adds a step. What was taken back before cannot be made again anymore.
  /// - [gesture] Steps made in a row with the same gesture become one, e.g.
  ///   while the user drags a slider or types a text
  void add(UndoStep step, {Object? gesture}) {
    if (step.isEmpty) {
      return;
    }

    final isContinued = gesture != null && gesture == _gesture && canUndo;
    _done.add(isContinued ? UndoStep.merge([_done.removeLast(), step]) : step);
    _undone.clear();
    _gesture = gesture;
  }

  // ...........................................................................
  /// Takes the last step back
  void undo() {
    if (canUndo) {
      // The step changes its list only after it has succeeded
      final step = _done.last..undo();
      _done.removeLast();
      _undone.add(step);
      _gesture = null;
    }
  }

  // ...........................................................................
  /// Makes the last step again that was taken back
  void redo() {
    if (canRedo) {
      final step = _undone.last..redo();
      _undone.removeLast();
      _done.add(step);
    }
  }

  // ...........................................................................
  /// Takes everything back
  void undoAll() {
    while (canUndo) {
      undo();
    }
  }

  // ...........................................................................
  /// Empties the history and returns what is done as a single step
  UndoStep takeAll() {
    final result = UndoStep.merge(_done);
    _done.clear();
    _undone.clear();
    return result;
  }
}
