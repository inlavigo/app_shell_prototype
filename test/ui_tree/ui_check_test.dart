// @license
// Copyright (c) inlavigo
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:app_shell_prototype/src/app/shell_runtime.dart';
import 'package:app_shell_prototype/src/apps/garden/garden_module.dart';
import 'package:app_shell_prototype/src/ui_tree/ui.dart';
import 'package:app_shell_prototype/src/ui_tree/ui_check.dart';
import 'package:app_shell_prototype/src/ui_tree/ui_text.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gg_json/gg_json.dart';
import 'package:gg_tree/gg_tree.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('UiCheck', () {
    test('finds nothing wrong in the garden planner with all its apps', () {
      final runtime = ShellRuntime(const GardenModule());
      final check = UiCheck(
        runtime.tree,
        actions: runtime.shell.actions.keys.toSet(),
      );
      expect(check.errors, isEmpty);
      runtime.dispose();
    });

    test('finds texts without English, but accepts names', () {
      final tree = Ui.page(
        'page',
        label: const {'de': 'Seite'},
        children: [Ui.item('plan', label: 'South Terrace')],
      );
      expect(UiCheck(tree).errors, ['/#label: has no English text']);
    });

    test('lists missing translations without calling them errors', () {
      final tree = Ui.page('page', label: text('Page', de: 'Seite'));
      final check = UiCheck(tree, languages: const ['en', 'de', 'fr']);
      expect(check.errors, isEmpty);
      expect(check.missingTranslations, ['/#label: fr']);
    });

    test('finds unknown actions and values nobody owns', () {
      final tree = Ui.page(
        'page',
        label: 'Page',
        rents: rent(navLeft: 'unknown'),
        children: [Ui.toggle('toggle', label: 'Toggle', value: '@nowhere#x')],
      );
      expect(UiCheck(tree).errors, [
        '/: there is no action "unknown"',
        '/toggle: nobody owns the value "@nowhere#x"',
      ]);
    });

    test('finds nodes without kind or label', () {
      final tree = Tree<Json>(key: 'root', data: {});
      expect(UiCheck(tree).errors, [
        '/: the kind "null" is unknown',
        '/: has no label',
      ]);
    });

    test('finds regions that would share a query parameter', () {
      Tree<Json> withRegion(String key) => Ui.page(
        key,
        label: key,
        children: [Ui.region('area', label: 'Area')],
      );

      // Never open at the same time
      final apart = Ui.page(
        'root',
        label: 'Root',
        children: [withRegion('a'), withRegion('b')],
      );
      expect(UiCheck(apart).errors, isEmpty);

      final together = Ui.page(
        'root',
        label: 'Root',
        children: [
          Ui.region('area', label: 'Area'),
          withRegion('a'),
        ],
      );
      expect(UiCheck(together).errors, [
        '/area and /a/area have the same name',
      ]);
    });
  });
}
