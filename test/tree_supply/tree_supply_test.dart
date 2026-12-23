// @license
// Copyright (c) inlavigo
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:app_shell_prototype/src/tree_supply/realtime.dart';
import 'package:app_shell_prototype/src/tree_supply/tree_supply.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gg_json/gg_json.dart';
import 'package:gg_tree/gg_tree.dart';
import 'package:supply_chain/supply_chain.dart';

void main() {
  late Tree<Json> root;
  late Tree<Json> herbs;
  late Tree<Json> basil;
  late Scope scope;
  late TreeSupply supply;

  setUp(() {
    basil = Tree<Json>(key: 'basil', data: {});
    herbs = Tree<Json>(
      key: 'herbs',
      data: {
        'values': <String, dynamic>{'valve': 3},
      },
      children: [basil],
    );
    root = Tree<Json>(key: 'root', data: {}, children: [herbs]);
    scope = Scope.root(key: 'app', scm: Scm());
    supply = TreeSupply(tree: root, parent: scope);
  });

  tearDown(() => supply.dispose());

  /// Lets all nodes produce. Nobody ticks the supply chain.
  Future<void> settle() => Future<void>.delayed(Duration.zero);

  test('reports all changes of a cycle at once', () async {
    herbs.set('./#a', 1, extend: true);
    basil.set('./#b', 2, extend: true);
    await settle();
    expect(supply.changes.product.revision, 1);
    expect(supply.changes.product.toJson(), {
      'revision': 1,
      'changes': ['/herbs#a: null -> 1', '/herbs/basil#b: null -> 2'],
    });
  });

  test('a filter keeps the nodes behind it asleep', () async {
    TreeSupply.addFilter(
      scope: scope,
      key: 'basilFilter',
      matches: TreeSupply.below(basil),
    );
    var productions = 0;
    NodeBluePrint<int>(
      key: 'behind',
      initialProduct: 0,
      suppliers: const ['basilFilter'],
      produce: (_, _, _) => ++productions,
    ).addTo(scope);
    await settle();
    final before = productions;

    herbs.set('./#a', 1, extend: true);
    await settle();
    expect(productions, before);

    basil.set('./#a', 1, extend: true);
    await settle();
    expect(productions, before + 1);
  });

  test('a value follows the node it is inherited from', () async {
    final valve = TreeSupply.addValue<int>(
      scope: scope,
      key: 'valve',
      node: basil,
      path: 'valve',
      initial: 1,
    );
    expect(valve.product, 3);

    herbs.set('./#values/valve', 5);
    await settle();
    expect(valve.product, 5);

    basil.set('./#values/valve', 7, extend: true);
    await settle();
    expect(valve.product, 7);

    // Taken out of the herbs, it has nobody to inherit from
    basil
      ..remove('./#values/valve')
      ..parent = root;
    await settle();
    expect(valve.product, 1);
  });

  test('a value follows its node out of the tree', () async {
    final valve = TreeSupply.addValue<int>(
      scope: scope,
      key: 'valve',
      node: basil,
      path: 'valve',
      initial: 1,
    );
    expect(valve.product, 3);

    basil.parent = null;
    await settle();
    expect(valve.product, 1);

    herbs.addChildren([basil]);
    await settle();
    expect(valve.product, 3);
  });

  test('a circle through tree and supply chain comes to rest', () async {
    TreeSupply.addValue<int>(
      scope: scope,
      key: 'valve',
      node: herbs,
      path: 'valve',
      initial: 1,
    );
    NodeBluePrint<Object?>(
      key: 'limited',
      initialProduct: null,
      suppliers: const ['valve'],
      produce: (components, _, _) => (components.first as int).clamp(1, 16),
    ).addTo(scope);
    TreeSupply.addSink(
      scope: scope,
      key: 'sink',
      supplier: 'limited',
      node: herbs,
      path: 'valve',
    );
    await settle();

    herbs.set('./#values/valve', 40);
    await settle();
    await settle();
    expect(herbs.get<int>('#values/valve'), 16);

    final revision = supply.changes.product.revision;
    await settle();
    expect(supply.changes.product.revision, revision);
  });
}
