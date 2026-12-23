// @license
// Copyright (c) inlavigo
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:app_shell_prototype/src/search/tree_search.dart';
import 'package:app_shell_prototype/src/ui_tree/ui.dart';
import 'package:app_shell_prototype/src/ui_tree/ui_text.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final tree = Ui.page(
    'root',
    label: text('Start'),
    children: [
      Ui.page(
        'water',
        label: text('Water', de: 'Wasser'),
        help: text('Choose a valve.', de: 'Wähle ein Ventil.'),
        children: [
          Ui.element(
            'valve',
            label: text('Valve number', de: 'Ventilnummer', fr: 'Vanne'),
          ),
          Ui.element(
            'amount',
            label: text('Amount', de: 'Menge'),
            keywords: text('open the valve'),
          ),
        ],
      ),
      Ui.data('data', label: text('Valve data')),
    ],
  );

  List<String> find(String query, List<String> languages) => [
    for (final hit in searchTree(tree, query, languages)) hit.node.key,
  ];

  group('searchTree(below, query, languages)', () {
    test('finds names first, then keywords, then help texts', () {
      expect(find('valve', ['en']), ['valve', 'amount', 'water']);
    });

    test('finds texts in every language of the user, and English', () {
      expect(find('ventil', ['de', 'en']), ['valve', 'water']);
      expect(find('vanne', ['de', 'en']), isEmpty);
      expect(find('vanne', ['de', 'en', 'fr']), ['valve']);
      expect(find('Amount', ['de']), ['amount']);
    });

    test('says which text it has found and in which language', () {
      final hit = searchTree(tree, 'VENTIL', ['en', 'de']).first;
      expect(hit.text, 'Ventilnummer');
      expect(hit.language, 'de');
    });

    test('finds names without a language', () {
      final names = Ui.page('root', label: 'South Terrace');
      expect(searchTree(names, 'terrace', ['de']).single.language, isNull);
    });

    test('finds data at the place that shows them, and nowhere else', () {
      final app = Ui.page(
        'app',
        label: text('App'),
        children: [
          Ui.data(
            'things',
            children: [Ui.element('lamp', label: text('Lamp'))],
          ),
          Ui.page('list', label: text('List'), elementsFrom: const ['>things']),
        ],
      )..data['inputs'] = {'things': 'things'};

      final hit = searchTree(app, 'lamp', ['en']).single;
      expect(hit.node.key, 'lamp');
      expect(hit.shownAt?.key, 'list');
      expect(hit.target.path, '/list');
    });

    test('leaves out a step that is skipped right now', () {
      final flow = Ui.page(
        'plan',
        label: text('Plan'),
        values: {'source': 'hand'},
        children: [
          Ui.step(
            'pump',
            label: text('Pump'),
            help: text('Choose the pump.'),
            onlyIf: ('source', 'pump'),
            children: [Ui.element('power', label: text('Pump power'))],
          ),
        ],
      );
      expect(searchTree(flow, 'pump', ['en']), isEmpty);

      flow.set('./#values/source', 'pump');
      expect(searchTree(flow, 'pump', ['en']), hasLength(2));
    });

    test('finds nothing for an empty text', () {
      expect(find('  ', ['en']), isEmpty);
    });
  });
}
