// @license
// Copyright (c) inlavigo
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:gg_json/gg_json.dart';
import 'package:gg_shell/gg_shell.dart';
import 'package:gg_shell_core/gg_shell_core.dart';
import 'package:gg_shell_shadcn/gg_shell_shadcn.dart';
import 'package:gg_tree/gg_tree.dart';
import 'package:gg_tree_supply_chain/gg_tree_supply_chain.dart';
import 'package:shadcn_ui/shadcn_ui.dart' show LucideIcons;
import 'package:supply_chain/supply_chain.dart';

import '../example_taps.dart';
import '../plantings/plantings_module.dart';
import '../water_taps/water_taps_module.dart';
import '../watering_plans/watering_plans_module.dart';

// #############################################################################
/// The outermost app: it contains the other ones and rents what is global
class GardenModule extends AppModule {
  /// Constructor
  /// - [languages] The languages of the user at the first start
  const GardenModule({this.languages = const ['de', 'en']});

  /// The languages of the user at the first start
  final List<String> languages;

  // ...........................................................................
  @override
  String get key => 'garden';

  // ...........................................................................
  @override
  Tree<Json> buildUiTree() => Ui.app(
    key,
    label: text(
      'Garden Planner',
      de: 'Gartenplaner',
      fr: 'Planificateur de jardin',
    ),
    help: text(
      'Every area is an app of its own. The magnifier searches all of them, '
      'in all your languages.',
      de:
          'Jeder Bereich ist eine eigene App. Die Lupe durchsucht alle, in '
          'allen deinen Sprachen.',
      fr:
          'Chaque zone est une application. La loupe les parcourt toutes, '
          'dans toutes vos langues.',
    ),
    view: 'home',
    rents: rent(
      icon: 'garden.sprout',
      subtitle: text(
        'What do you want to open?',
        de: 'Was möchtest du öffnen?',
        fr: 'Que voulez-vous ouvrir ?',
      ),
      navRight: 'openHandsOn',
      toolbarGlobal: ['search', 'openSettings'],
      search: 'treeSearch',
      searchHint: text(
        'Search everything',
        de: 'Alles durchsuchen',
        fr: 'Tout parcourir',
      ),
    ),
    children: [
      exampleWaterTaps(),
      _settings,
      Ui.region(
        'handsOn',
        label: text('Hands-on', de: 'Von Hand', fr: 'À la main'),
        isOverlay: true,
        rents: rent(navRight: false, toolbarGlobal: const []),
        children: [_hose],
      )..data['transition'] = 'slideUp',
    ],
  )..data['languages'] = ['en', 'de', 'fr'];

  // ...........................................................................
  /// Each app is an independent unit. None of them knows the garden planner.
  @override
  List<Mount> get mounts => const [
    Mount(PlantingsModule(), inputs: {'taps': 'taps'}),
    Mount(WateringPlansModule(), inputs: {'taps': 'taps'}),
    Mount(WaterTapsModule(), at: 'settings', inputs: {'taps': 'taps'}),
  ];

  // ...........................................................................
  @override
  Map<String, ShellIconBuilder> get icons => {
    'garden.info': fontIcon(LucideIcons.info),
    'garden.languages': fontIcon(LucideIcons.languages),
    'garden.settings': fontIcon(LucideIcons.settings),
    'garden.sprout': fontIcon(LucideIcons.sprout),
  };

  // ...........................................................................
  @override
  Map<String, PlaceBuilder> get views => {
    'home': (_, place) => _TilesView(
      places: [for (final app in UiNode(place).childrenOf(UiKind.app)) app],
    ),
    'menu': (_, place) => _TilesView(
      places: [
        for (final page in place.parent!.children)
          if (!identical(page, place)) page,
      ],
    ),
  };

  // ...........................................................................
  /// Who rents this search has the part of the UI tree searched that is below
  /// it. The settings rent it as well, and find settings only.
  @override
  Map<String, SearchTenant> get searches => {
    'treeSearch': SearchTenant(
      results: (_, place, query) =>
          TreeSearchResults(below: place, query: query),
    ),
  };

  // ...........................................................................
  @override
  Map<String, ShellAction> get actions => {
    'openSettings': ShellAction(
      icon: 'garden.settings',
      label: text('Settings', de: 'Einstellungen', fr: 'Réglages'),
      run: (c) => c.shell.navigation.open(c.shell.tree.childByPath('settings')),
    ),
    'openHandsOn': ShellAction(
      icon: 'sparkles',
      label: text('Hands-on', de: 'Von Hand', fr: 'À la main'),
      run: (c) => c.shell.navigation.open(c.shell.tree.childByPath('handsOn')),
    ),
  };

  // ...........................................................................
  @override
  void onMount(MountedApp app) {
    final [first, second] = [...languages, 'en'].take(2).toList();
    app.node.set<Object>('./#${UiKey.values}', <String, dynamic>{
      'language': {'first': first, 'second': second, 'third': 'none'},
      'hose': {'pressure': 60, 'fineSpray': false},
    }, extend: true);

    // The languages are chosen in the UI tree and used in the supply chain
    const keys = ['first', 'second', 'third'];
    for (final key in keys) {
      UiSupplyChain.addValue<String>(
        scope: app.scope,
        key: '${key}Language',
        node: app.node,
        path: 'language/$key',
        initial: 'none',
      );
    }

    NodeBluePrint<List<String>>(
      key: 'chosenLanguages',
      initialProduct: app.shell.languages,
      suppliers: [for (final key in keys) '${key}Language'],
      produce: (components, _, _) {
        final languages = <String>{
          for (final language in components.cast<String>())
            if (language != 'none') language,
        }.toList();
        scheduleMicrotask(() => app.shell.languages = languages);
        return languages;
      },
    ).addTo(app.scope);
  }

  // ######################
  // Settings
  // ######################

  // ...........................................................................
  Tree<Json> get _settings => Ui.region(
    'settings',
    label: text('Settings', de: 'Einstellungen', fr: 'Réglages'),
    isOverlay: true,
    rents: rent(
      icon: 'garden.settings',
      subtitle: text(
        'They hold for all apps',
        de: 'Sie gelten für alle Apps',
        fr: 'Ils valent pour toutes les applications',
      ),
      navRight: false,
      toolbar: const [],
      toolbarGlobal: ['search'],
      search: 'treeSearch',
      searchHint: text(
        'Search the settings',
        de: 'Einstellungen durchsuchen',
        fr: 'Parcourir les réglages',
      ),
    ),
    children: [
      Ui.page(
        'menu',
        label: text('Settings', de: 'Einstellungen', fr: 'Réglages'),
        help: text(
          'The settings lie over everything else. The X brings you back to '
          'where you were.',
          de:
              'Die Einstellungen liegen über allem anderen. Das X bringt '
              'dich dorthin zurück, wo du warst.',
          fr: 'Les réglages recouvrent tout. Le X vous ramène où vous étiez.',
        ),
        view: 'menu',
      ),
      _languages,
      Ui.page(
        'about',
        label: text('About', de: 'Über', fr: 'À propos'),
        help: text(
          'A prototype for an app shell. The garden is only an example.',
          de: 'Ein Prototyp für eine App Shell. Der Garten ist nur ein Beispiel.',
          fr:
              'Un prototype pour une coque applicative. Le jardin n’est qu’un '
              'exemple.',
        ),
        tile: tile(
          icon: 'garden.info',
          color: '94a3b8',
          summary: 'Prototype 0.1',
        ),
      ),
    ],
  );

  // ...........................................................................
  Tree<Json> get _languages {
    List<UiOption> options({required bool canBeNone}) => [
      const UiOption('en', label: 'English'),
      const UiOption('de', label: 'Deutsch'),
      const UiOption('fr', label: 'Français'),
      if (canBeNone)
        UiOption(
          'none',
          label: text('None', de: 'Keine', fr: 'Aucune'),
        ),
    ];

    return Ui.page(
      'language',
      label: text('Languages', de: 'Sprachen', fr: 'Langues'),
      help: text(
        'The app is shown in the first language. Missing texts are taken from '
        'the next one. The search finds texts in all of them.',
        de:
            'Die App erscheint in der ersten Sprache. Fehlende Texte kommen '
            'aus der nächsten. Die Suche findet Texte in allen.',
        fr:
            'L’application s’affiche dans la première langue. Les textes '
            'manquants viennent de la suivante. La recherche trouve les '
            'textes dans toutes.',
      ),
      tile: tile(
        icon: 'garden.languages',
        color: '60a5fa',
        summary: text(
          'Display and search',
          de: 'Anzeige und Suche',
          fr: 'Affichage et recherche',
        ),
      ),
      children: [
        Ui.choice(
          'first',
          label: text(
            'First language',
            de: 'Erste Sprache',
            fr: 'Première langue',
          ),
          value: '#language/first',
          options: options(canBeNone: false),
        ),
        Ui.choice(
          'second',
          label: text(
            'Second language',
            de: 'Zweite Sprache',
            fr: 'Deuxième langue',
          ),
          value: '#language/second',
          options: options(canBeNone: true),
        ),
        Ui.choice(
          'third',
          label: text(
            'Third language',
            de: 'Dritte Sprache',
            fr: 'Troisième langue',
          ),
          value: '#language/third',
          options: options(canBeNone: true),
        ),
      ],
    );
  }

  // ######################
  // Hands-on
  // ######################

  // ...........................................................................
  Tree<Json> get _hose => Ui.page(
    'hose',
    label: text('Hands-on', de: 'Von Hand', fr: 'À la main'),
    help: text(
      'Water by hand without leaving your place in the app.',
      de: 'Gieße von Hand, ohne deinen Platz in der App zu verlassen.',
      fr: 'Arrosez à la main sans quitter votre place dans l’application.',
    ),
    rents: rent(
      icon: 'sparkles',
      subtitle: text(
        'Lies over everything',
        de: 'Liegt über allem',
        fr: 'Recouvre tout',
      ),
      toolbar: const [],
      search: false,
    ),
    children: [
      Ui.number(
        'pressure',
        label: text('Pressure', de: 'Wasserdruck', fr: 'Pression'),
        value: '#hose/pressure',
        min: 1,
        max: 100,
        unit: '%',
      ),
      Ui.toggle(
        'fineSpray',
        label: text('Fine spray', de: 'Feiner Strahl', fr: 'Jet fin'),
        value: '#hose/fineSpray',
      ),
    ],
  );
}

// #############################################################################
class _TilesView extends StatelessWidget {
  const _TilesView({required this.places});

  final List<Tree<Json>> places;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 16),
    child: TileGrid(tiles: [for (final place in places) PlaceTile(place)]),
  );
}
