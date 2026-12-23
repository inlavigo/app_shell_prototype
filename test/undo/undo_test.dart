// @license
// Copyright (c) inlavigo
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:app_shell_prototype/src/undo/undo.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gg_json/gg_json.dart';
import 'package:gg_tree/gg_tree.dart';

void main() {
  late Tree<Json> tree;
  late Tree<Json> a;
  late Tree<Json> b;
  late UndoHistory history;

  setUp(() {
    a = Tree<Json>(key: 'a', data: {'x': 1});
    b = Tree<Json>(key: 'b', data: {});
    tree = Tree<Json>(key: 'root', data: {}, children: [a, b]);
    history = UndoHistory();
  });

  void edit(void Function() change, {Object? gesture}) =>
      history.add(UndoStep.record(tree, change), gesture: gesture);

  test('takes back and makes again every kind of change', () {
    final before = tree.toJson();
    edit(() {
      a.set('./#x', 2);
      a.set('./#deep/list', [1, 2], extend: true);
      b.key = 'c';
      final d = Tree<Json>(key: 'd', data: {'y': true});
      tree.addChildren([d]);
      tree.insertChild(0, d);
      a.parent = null;
    });
    final after = tree.toJson();

    for (var i = 0; i < 2; i++) {
      history.undo();
      expect(a.data['x'], 1);
      expect(tree.children, [a, b]);
      expect(tree.toJson()['_children'][1], before['_children'][1]);
      history.redo();
      expect(tree.toJson(), after);
    }
  });

  test('is not affected by later changes of the same value', () {
    final map = <String, dynamic>{'n': 1};
    edit(() => a.set('./#map', map, extend: true));
    edit(() => a.set('./#map/n', 2));
    history
      ..undoAll()
      ..redo();
    expect(a.data['map'], {'n': 1});
  });

  test('records only what is of interest', () {
    final step = UndoStep.record(
      tree,
      () => a.set('./#route/active', 'x', extend: true),
      isRecorded: (path) => !path.startsWith('route'),
    );
    expect(step.isEmpty, isTrue);
    history.add(step);
    expect(history.canUndo, isFalse);
  });

  test('forgets what was undone when something new is done', () {
    edit(() => a.set('./#x', 2));
    history.undo();
    expect(history.canRedo, isTrue);
    edit(() => a.set('./#x', 3));
    expect(history.canRedo, isFalse);
  });

  test('joins the steps of a gesture, but not of two gestures', () {
    edit(() => a.set('./#x', 2), gesture: 'drag 1');
    edit(() => a.set('./#x', 3), gesture: 'drag 1');
    edit(() => a.set('./#x', 4), gesture: 'drag 2');
    history.undo();
    expect(a.data['x'], 3);
    history.undo();
    expect(a.data['x'], 1);
    expect(history.canUndo, isFalse);
  });

  test('takes back what an edit has changed before it failed', () {
    expect(
      () => UndoStep.record(tree, () {
        a.set('./#x', 2);
        b.parent = null;
        throw StateError('failed');
      }),
      throwsStateError,
    );
    expect(a.data['x'], 1);
    expect(tree.children, [a, b]);

    // And it does not go on recording
    edit(() {});
    a.set('./#x', 9);
    expect(history.canUndo, isFalse);
  });

  test('puts a node back as near as possible when its place is gone', () {
    final c = Tree<Json>(key: 'c', data: {}, parent: tree);
    edit(() => c.parent = null);

    // Somebody else has removed the siblings since
    a.parent = null;
    b.parent = null;

    history.undo();
    expect(tree.children, [c]);
    expect(history.canRedo, isTrue);
  });

  test('keeps a step that could not be taken back', () {
    edit(() => a.set('./#x', 2));
    a.isReadOnly = true;
    expect(history.undo, throwsException);
    expect(history.canUndo, isTrue);
    expect(history.canRedo, isFalse);

    a.isReadOnly = false;
    history.undo();
    expect(a.data['x'], 1);
  });

  test('place is where the first change was made', () {
    expect(UndoStep.record(tree, () {}).place, isNull);
    expect(UndoStep.record(tree, () => a.set('./#x', 2)).place, same(a));
    expect(UndoStep.record(tree, () => b.parent = null).place, same(tree));
  });

  test('takeAll() makes one step out of all', () {
    edit(() => a.set('./#x', 2));
    edit(() => a.set('./#x', 3));
    final other = UndoHistory()..add(history.takeAll());
    expect(history.canUndo, isFalse);
    other.undo();
    expect(a.data['x'], 1);
  });
}
