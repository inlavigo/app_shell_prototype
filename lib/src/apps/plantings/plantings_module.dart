// @license
// Copyright (c) inlavigo
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:gg_json/gg_json.dart';
import 'package:gg_shell/gg_shell.dart';
import 'package:gg_shell_core/gg_shell_core.dart';
import 'package:gg_shell_shadcn/gg_shell_shadcn.dart';
import 'package:gg_tree/gg_tree.dart';
import 'package:gg_tree_supply_chain/gg_tree_supply_chain.dart';
import 'package:shadcn_ui/shadcn_ui.dart' show LucideIcons;
import 'package:supply_chain/supply_chain.dart';

import '../example_taps.dart';
import 'editor_areas.dart';
import 'planting_data.dart';
import 'planting_views.dart';

// #############################################################################
/// The editor for the plantings of a garden.
///
/// It shows two navigation hierarchies side by side. The region `planting`
/// says which planting is chosen, the region `area` what is edited. What is
/// shown depends on both, and none of them knows the other.
class PlantingsModule extends AppModule {
  /// Constructor
  const PlantingsModule();

  // ...........................................................................
  @override
  String get key => 'plantings';

  // ...........................................................................
  @override
  Tree<Json> buildUiTree() => Ui.app(
    key,
    label: text(
      'Plant Library',
      de: 'Pflanzenbibliothek',
      fr: 'Bibliothèque de plantes',
    ),
    help: text(
      'Everything that grows in your garden. Tap a planting to edit it, or '
      'search for one with the magnifier.',
      de:
          'Alles, was in deinem Garten wächst. Tippe auf eine Pflanzung, um '
          'sie zu bearbeiten, oder suche mit der Lupe.',
      fr:
          'Tout ce qui pousse dans votre jardin. Touchez une plantation pour '
          'la modifier ou cherchez-en une avec la loupe.',
    ),
    view: 'library',
    texts: {'list': text('Plantings', de: 'Pflanzungen', fr: 'Plantations')},
    tile: tile(
      icon: 'plantings.sprout',
      color: 'c4a7f7',
      summary: text(
        'Everything that grows in your garden',
        de: 'Alles, was in deinem Garten wächst',
        fr: 'Tout ce qui pousse dans votre jardin',
      ),
    ),
    rents: rent(
      icon: 'plantings.sprout',
      search: 'filter',
      searchHint: text(
        'Filter the plantings',
        de: 'Pflanzungen filtern',
        fr: 'Filtrer les plantations',
      ),
    ),
    children: [_editor],
  );

  // ...........................................................................
  Tree<Json> get _editor => Ui.page(
    'editor',
    label: text('Plant Editor', de: 'Pflanzeneditor', fr: 'Éditeur de plantes'),
    view: 'editor',
    undo: true,
    rents: rent(search: false),
    children: [
      Ui.trigger(
        'add',
        label: text(
          'Add a planting',
          de: 'Pflanzung hinzufügen',
          fr: 'Ajouter une plantation',
        ),
        help: text(
          'Adds a planting below the chosen one. It inherits everything until '
          'you change it.',
          de:
              'Fügt unter der gewählten Pflanzung eine neue hinzu. Sie erbt '
              'alles, bis du etwas änderst.',
          fr:
              'Ajoute une plantation sous celle choisie. Elle hérite de tout '
              'jusqu’à ce que vous la modifiiez.',
        ),
        action: 'addPlanting',
      ),
      Ui.region(
        'planting',
        label: text('Garden', de: 'Garten', fr: 'Jardin'),
        // The name of the planting is more important than the one of the area
        priority: 1,
        // Going back must not lead through every planting that was tapped
        keepsHistory: false,
        rents: rent(
          icon: 'plantings.sprout',
          title: '{label}',
          subtitle: '{collection}',
          toolbar: ['pause', 'half', 'undo', 'redo'],
        ),
        children: examplePlantings(),
      ),
      Ui.region(
        'area',
        label: text('Area', de: 'Bereich', fr: 'Zone'),
        children: editorAreas(),
      ),
    ],
  );

  // ...........................................................................
  @override
  Map<String, ShellIconBuilder> get icons => {
    'plantings.arrowDown': fontIcon(LucideIcons.arrowDown),
    'plantings.arrowUp': fontIcon(LucideIcons.arrowUp),
    'plantings.cherry': fontIcon(LucideIcons.cherry),
    'plantings.droplets': fontIcon(LucideIcons.droplets),
    'plantings.flower2': fontIcon(LucideIcons.flower2),
    'plantings.grid3x3': fontIcon(LucideIcons.grid3x3),
    'plantings.layers': fontIcon(LucideIcons.layers),
    'plantings.leaf': fontIcon(LucideIcons.leaf),
    'plantings.listTree': fontIcon(LucideIcons.listTree),
    'plantings.pause': fontIcon(LucideIcons.pause),
    'plantings.plus': fontIcon(LucideIcons.plus),
    'plantings.shoppingBasket': fontIcon(LucideIcons.shoppingBasket),
    'plantings.shovel': fontIcon(LucideIcons.shovel),
    'plantings.slidersHorizontal': fontIcon(LucideIcons.slidersHorizontal),
    'plantings.slidersVertical': fontIcon(LucideIcons.slidersVertical),
    'plantings.sprout': fontIcon(LucideIcons.sprout),
    'plantings.trash2': fontIcon(LucideIcons.trash2),
    'plantings.trees': fontIcon(LucideIcons.trees),
    'plantings.half': textIcon('½'),
  };

  // ...........................................................................
  @override
  Map<String, PlaceBuilder> get views => {
    'library': (_, place) => PlantingLibraryView(place),
    'editor': (_, place) => PlantingEditorView(place),
    'overview': (_, place) => AreaOverview(place),
    'watering': (_, place) => WateringArea(place),
  };

  // ...........................................................................
  /// The library filters its own list with what is typed
  @override
  Map<String, SearchTenant> get searches => const {'filter': SearchTenant()};

  // ...........................................................................
  @override
  Map<String, ShellAction> get actions => {
    'pause': _switch(
      'pause',
      icon: 'plantings.pause',
      label: text(
        'Pause the watering',
        de: 'Gießen pausieren',
        fr: 'Suspendre l’arrosage',
      ),
    ),
    'half': _switch(
      'half',
      icon: 'plantings.half',
      label: text(
        'Half the water',
        de: 'Halbe Wassermenge',
        fr: 'Moitié moins d’eau',
      ),
    ),
    'addPlanting': _forPlanting(
      icon: 'plantings.plus',
      label: text(
        'Add a planting',
        de: 'Pflanzung hinzufügen',
        fr: 'Ajouter une plantation',
      ),
      run: _addPlanting,
    ),
    'moveUp': _move(
      -1,
      icon: 'plantings.arrowUp',
      label: text('Move up', de: 'Nach oben', fr: 'Monter'),
      reason: text(
        'The planting is the first one already.',
        de: 'Die Pflanzung ist schon die erste.',
        fr: 'La plantation est déjà la première.',
      ),
    ),
    'moveDown': _move(
      1,
      icon: 'plantings.arrowDown',
      label: text('Move down', de: 'Nach unten', fr: 'Descendre'),
      reason: text(
        'The planting is the last one already.',
        de: 'Die Pflanzung ist schon die letzte.',
        fr: 'La plantation est déjà la dernière.',
      ),
    ),
    'removePlanting': _forPlanting(
      icon: 'plantings.trash2',
      label: text(
        'Remove the planting',
        de: 'Pflanzung entfernen',
        fr: 'Supprimer la plantation',
      ),
      confirmation: text(
        'Remove this planting with all plantings below it?',
        de: 'Diese Pflanzung samt allen Pflanzungen darunter entfernen?',
        fr: 'Supprimer cette plantation et toutes celles qu’elle contient ?',
      ),
      blockedBy: (planting) => UiNode(planting.parent!).kind == UiKind.region
          ? text(
              'The outermost planting cannot be removed here.',
              de: 'Die oberste Pflanzung lässt sich hier nicht entfernen.',
              fr: 'La plantation principale ne peut pas être supprimée ici.',
            )
          : null,
      run: (c, planting) => c.shell.edit(() => planting.parent = null),
    ),
  };

  // ...........................................................................
  /// An action for the planting that is chosen in the region `planting`.
  /// While none is chosen, the action is blocked and says so.
  static ShellAction _forPlanting({
    required String icon,
    required Object label,
    Object? confirmation,
    Object? Function(Tree<Json> planting)? blockedBy,
    bool Function(Tree<Json> planting)? isActive,
    required void Function(ActionContext context, Tree<Json> planting) run,
  }) {
    Tree<Json>? chosen(ActionContext context) =>
        UiValue.ownerOf(context.place, '@planting');

    return ShellAction(
      icon: icon,
      label: label,
      confirmation: confirmation,
      blockedBy: (c) {
        final planting = chosen(c);
        return planting == null
            ? text(
                'Choose a planting first.',
                de: 'Wähle zuerst eine Pflanzung.',
                fr: 'Choisissez d’abord une plantation.',
              )
            : blockedBy?.call(planting);
      },
      isActive: (c) {
        final planting = chosen(c);
        return planting != null && (isActive?.call(planting) ?? false);
      },
      run: (c) => run(c, chosen(c)!),
    );
  }

  // ...........................................................................
  /// An action moving the chosen planting among its siblings
  static ShellAction _move(
    int offset, {
    required String icon,
    required Object label,
    required Object reason,
  }) {
    int target(Tree<Json> planting) =>
        planting.parent!.children.toList().indexOf(planting) + offset;

    return _forPlanting(
      icon: icon,
      label: label,
      blockedBy: (planting) {
        final count = planting.parent!.children.length;
        return target(planting) >= 0 && target(planting) < count
            ? null
            : reason;
      },
      run: (c, planting) => c.shell.edit(
        () => planting.parent!.insertChild(target(planting), planting),
      ),
    );
  }

  // ...........................................................................
  /// An action switching a value of the chosen planting on and off
  static ShellAction _switch(
    String path, {
    required String icon,
    required Object label,
  }) {
    bool isOn(Tree<Json> planting) => UiNode(planting).values[path] == true;

    return _forPlanting(
      icon: icon,
      label: label,
      isActive: isOn,
      run: (c, planting) {
        final value = !isOn(planting);
        c.shell.edit(
          () => planting.set('./#${UiKey.values}/$path', value, extend: true),
        );
      },
    );
  }

  // ...........................................................................
  static void _addPlanting(ActionContext context, Tree<Json> parent) {
    var number = parent.children.length + 1;
    while (parent.hasChildWithKey('row$number')) {
      number++;
    }

    final planting = Ui.item(
      'row$number',
      label: text('Row $number', de: 'Reihe $number', fr: 'Rang $number'),
      tile: tile(icon: 'plantings.sprout', color: '60a5fa'),
    );
    context.shell
      ..edit(() => parent.addChildren([planting]))
      ..navigation.open(planting);
  }

  // ...........................................................................
  @override
  Map<String, Tree<Json>> createInputs() => {'taps': exampleWaterTaps()};

  // ...........................................................................
  /// Shows both directions of the bridge between UI tree and supply chain.
  ///
  /// Only one planting is processed here. So there are nodes for this planting
  /// only and not for every node of the tree.
  @override
  void onMount(MountedApp app) {
    final basil = app.node.childByPath(
      'editor/planting/vegetables/herbs/basil',
    );
    final vegetables = app.node.childByPath('editor/planting/vegetables');

    // Tree -> supply chain: the valve, which is inherited from the herb bed
    UiSupplyChain.addValue<int>(
      scope: app.scope,
      key: 'basilValve',
      node: basil,
      path: 'supply/valve',
      initial: 1,
    );

    // Processing: a real app would open this valve
    NodeBluePrint<String>(
      key: 'basilOutput',
      initialProduct: '',
      suppliers: const ['basilValve'],
      produce: (components, _, _) => 'Basil → valve ${components[0]}',
    ).addTo(app.scope);

    // Supply chain -> tree: a weather station sets the water of the vegetables
    const NodeBluePrint<Object?>(
      key: 'weatherStation',
      initialProduct: null,
    ).addTo(app.scope);
    UiSupplyChain.addSink(
      scope: app.scope,
      key: 'amountSink',
      supplier: 'weatherStation',
      node: vegetables,
      path: 'watering/amount',
    );
  }
}
