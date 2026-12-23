// @license
// Copyright (c) inlavigo
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:app_shell_prototype/src/shell/place.dart';
import 'package:app_shell_prototype/src/shell/slot_resolver.dart';
import 'package:app_shell_prototype/src/ui_tree/ui.dart';
import 'package:app_shell_prototype/src/ui_tree/ui_node.dart';
import 'package:app_shell_prototype/src/ui_tree/ui_rules.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gg_json/gg_json.dart';
import 'package:gg_tree/gg_tree.dart';

void main() {
  final resolver = SlotResolver(UiRules());

  Place place(Tree<Json> node) => Place(node: node, active: node);

  group('SlotResolver.resolve(places)', () {
    test('gives a slot to the first place that has something for it', () {
      final specific = Ui.page(
        'a',
        label: 'A',
        rents: rent(title: 'Specific'),
      );
      final general = Ui.page(
        'b',
        label: 'B',
        rents: rent(title: 'General', icon: 'leaf'),
      );

      final rents = resolver.resolve([place(specific), place(general)]);
      expect(rents[UiSlot.title]!.value, 'Specific');
      expect(rents[UiSlot.title]!.place.node, same(specific));
      expect(rents[UiSlot.icon]!.value, 'leaf');
      expect(rents[UiSlot.icon]!.place.node, same(general));
    });

    test('takes a slot as a whole and merges nothing', () {
      final child = Ui.page(
        'a',
        label: 'A',
        rents: rent(navLeft: 'close'),
      );
      final parent = Ui.page(
        'b',
        label: 'B',
        rents: rent(navLeft: {'action': 'back', 'icon': 'x'}),
      );

      final rents = resolver.resolve([place(child), place(parent)]);
      expect(rents[UiSlot.navLeft]!.value, {'action': 'close'});
    });

    test('prefers what a running view rents to what the place says', () {
      final node = Ui.page(
        'a',
        label: 'A',
        rents: rent(title: 'Declared'),
      );
      UiNode(node).setLive('rents', rent(title: 'Live'));

      final rents = resolver.resolve([place(node)]);
      expect(rents[UiSlot.title]!.value, 'Live');
      expect(rents[UiSlot.title]!.by, RentKind.live);
    });

    test('falls back to the rules for the kind of a place', () {
      final dialog = Ui.dialog('a', label: 'A');

      final rents = resolver.resolve([place(dialog)]);
      expect(rents[UiSlot.navLeft]!.by, RentKind.rule);
      expect(rents[UiSlot.navLeft]!.value, {'action': 'flow.cancel'});
      expect(rents[UiSlot.navRight]!.value, {'action': 'flow.confirm'});
    });

    test('lets a place empty a slot with false', () {
      final child = Ui.page('a', label: 'A', rents: rent(navRight: false));
      final parent = Ui.page(
        'b',
        label: 'B',
        rents: rent(navRight: 'next'),
      );

      final rents = resolver.resolve([place(child), place(parent)]);
      expect(rents[UiSlot.navRight]!.isEmpty, isTrue);
    });
  });
}
