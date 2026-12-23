// @license
// Copyright (c) inlavigo
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:app_shell_prototype/src/apps/garden/garden_module.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gg_shell/gg_shell.dart';
import 'package:gg_shell_shadcn/gg_shell_shadcn.dart';

class _Storage implements ShellStorage {
  _Storage([this.values = const {}, this.isBroken = false]);

  final Map<String, String> values;
  final Map<String, String> written = {};

  /// Fails like a device that refuses to read and write
  final bool isBroken;

  @override
  Future<String?> read(String key) async =>
      isBroken ? throw StateError('cannot read') : values[key];

  @override
  Future<void> write(String key, String value) async =>
      isBroken ? throw StateError('cannot write') : written[key] = value;
}

void main() {
  Future<(ShellRuntime, _Storage)> start(
    WidgetTester tester, {
    required String uri,
    Map<String, String> saved = const {},
    bool isBroken = false,
  }) async {
    tester.binding.platformDispatcher.defaultRouteNameTestValue = uri;
    addTearDown(
      tester.binding.platformDispatcher.clearDefaultRouteNameTestValue,
    );
    tester.view
      ..physicalSize = const Size(844, 390)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final runtime = ShellRuntime(const GardenModule());
    final storage = _Storage(saved, isBroken);
    await tester.pumpWidget(
      ShellApp(look: const ShadcnLook(), runtime: runtime, storage: storage),
    );
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 50));
    return (runtime, storage);
  }

  const link =
      '/plantings/editor?planting=vegetables/herbs/basil&area=water-supply';

  testWidgets('a storage that fails does not keep the app from running', (
    tester,
  ) async {
    final (runtime, _) = await start(tester, uri: '/', isBroken: true);
    expect(find.text('Gartenplaner'), findsOneWidget);

    runtime.shell.navigate('/wateringPlans');
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 50));
    expect(tester.takeException(), isNull);
    expect('${runtime.shell.navigation.uri}', '/watering-plans');
  });

  testWidgets('a saved position that cannot be read is ignored', (
    tester,
  ) async {
    await start(tester, uri: '/', saved: {'position': 'not json'});
    expect(find.text('Gartenplaner'), findsOneWidget);
  });

  testWidgets('a deep link wins over the saved position', (tester) async {
    final (first, storage) = await start(tester, uri: '/wateringPlans');
    first.shell.navigate('/wateringPlans/southTerrace');
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 50));
    expect(storage.written['position'], isNotNull);
    await tester.pumpWidget(const SizedBox());

    final (second, _) = await start(tester, uri: link, saved: storage.written);
    expect('${second.shell.navigation.uri}', link);
    await tester.pumpWidget(const SizedBox());

    final (third, _) = await start(tester, uri: '/', saved: storage.written);
    expect('${third.shell.navigation.uri}', '/watering-plans/south-terrace');
  });
}
