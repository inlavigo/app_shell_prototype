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
import '../water_taps/water_taps_module.dart';
import 'watering_plan.dart';
import 'watering_plan_views.dart';

// #############################################################################
/// The watering plans: a workflow, child workflows on top of it, and undo
class WateringPlansModule extends AppModule {
  /// Constructor
  const WateringPlansModule();

  // ...........................................................................
  @override
  String get key => 'wateringPlans';

  // ...........................................................................
  @override
  Tree<Json> buildUiTree() => Ui.app(
    key,
    label: text(
      'Watering Plans',
      de: 'Bewässerungspläne',
      fr: 'Plans d’arrosage',
    ),
    help: text(
      'Tap a watering plan to open its workflow. The plus creates a new one.',
      de:
          'Tippe auf einen Bewässerungsplan, um seinen Workflow zu öffnen. Das '
          'Plus legt einen neuen an.',
      fr:
          'Touchez un plan d’arrosage pour ouvrir son flux de travail. Le plus '
          'en crée un nouveau.',
    ),
    view: 'library',
    texts: {
      'list': text(
        'Watering plans',
        de: 'Bewässerungspläne',
        fr: 'Plans d’arrosage',
      ),
      'visited': text(
        'Steps visited: {count}',
        de: 'Besuchte Schritte: {count}',
        fr: 'Étapes visitées : {count}',
      ),
    },
    tile: tile(
      icon: 'wateringPlans.droplets',
      color: '60a5fa',
      summary: text(
        'Who gets water, and when',
        de: 'Wer wann Wasser bekommt',
        fr: 'Qui reçoit de l’eau, et quand',
      ),
    ),
    rents: rent(
      icon: 'wateringPlans.droplets',
      toolbar: ['addPlan'],
      search: 'filter',
      searchHint: text(
        'Filter the watering plans',
        de: 'Bewässerungspläne filtern',
        fr: 'Filtrer les plans d’arrosage',
      ),
    ),
    children: [
      WateringPlan.create(
        'southTerrace',
        name: 'South Terrace',
        valves: {'dripLine': 'Drip Line'},
      ),
      WateringPlan.create(
        'frontYard',
        name: 'Front Yard',
        setup: {'kind': 'flowers', 'source': 'byHand'},
      ),
    ],
  );

  // ...........................................................................
  @override
  Map<String, ShellIconBuilder> get icons => {
    'wateringPlans.droplet': fontIcon(LucideIcons.droplet),
    'wateringPlans.droplets': fontIcon(LucideIcons.droplets),
    'wateringPlans.play': fontIcon(LucideIcons.play),
    'wateringPlans.plus': fontIcon(LucideIcons.plus),
    'wateringPlans.slidersHorizontal': fontIcon(LucideIcons.slidersHorizontal),
    'wateringPlans.trash2': fontIcon(LucideIcons.trash2),
  };

  // ...........................................................................
  @override
  Map<String, PlaceBuilder> get views => {
    'library': (_, place) => WateringPlansView(place),
    'plan': (_, place) => WateringPlanView(place),
    'valves': (_, place) => ValvesView(place),
    'testRun': (_, place) => TestRunView(place),
  };

  // ...........................................................................
  @override
  Map<String, SearchTenant> get searches => const {'filter': SearchTenant()};

  // ...........................................................................
  @override
  Map<String, Tree<Json>> createInputs() => {'taps': exampleWaterTaps()};

  // ...........................................................................
  @override
  void onMount(MountedApp app) {
    for (final plan in app.node.childrenOfKind(UiKind.page)) {
      _mountTaps(app, plan);
    }
    _apps[app.node] = app;
    app.node.addListener(_onChange);

    TreeSupplyChain.addFilter(
      scope: app.scope,
      key: 'planChanges',
      matches: TreeSupplyChain.below(app.node),
    );

    // One node knows the status of all steps of all watering plans
    Map<String, StepReport> report() => {
      for (final plan in app.node.childrenOfKind(UiKind.page))
        ...WateringPlan.reportsOf(plan),
    };
    NodeBluePrint<Map<String, StepReport>>(
      key: 'stepReports',
      initialProduct: report(),
      suppliers: const ['planChanges'],
      produce: (_, _, _) => report(),
    ).addTo(app.scope);
  }

  // ...........................................................................
  /// A watering plan is called what is entered in its setup
  static void _onChange(TreeChange<Json> change) {
    if (change is TreeDataChange<Json> &&
        change.dataPath == '${UiKey.values}/setup/name') {
      final name = change.newValue;
      if (name is String && name.trim().isNotEmpty) {
        change.node.set<Object>('./#${UiKey.label}', name);
      }
    }
  }

  /// The app may be there several times, an action has to know which one
  static final Expando<MountedApp> _apps = Expando();

  // ...........................................................................
  static MountedApp _appOf(Tree<Json> place) =>
      place.ancestors(includeSelf: true).map((e) => _apps[e]).nonNulls.first;

  // ...........................................................................
  /// Every watering plan gets the app for the taps as a dialog of its own
  static void _mountTaps(MountedApp app, Tree<Json> plan) => app.runtimeMount(
    plan.childByPath('setup/waterValves'),
    const Mount(WaterTapsModule(), inputs: {'taps': '>taps'}, asDialog: true),
  );

  // ######################
  // Actions
  // ######################

  // ...........................................................................
  @override
  Map<String, ShellAction> get actions => {
    'addPlan': ShellAction(
      icon: 'wateringPlans.plus',
      label: text(
        'New watering plan',
        de: 'Neuer Bewässerungsplan',
        fr: 'Nouveau plan d’arrosage',
      ),
      run: _addPlan,
    ),
    'startValve': ShellAction(
      icon: 'wateringPlans.plus',
      label: text(
        'Add a valve',
        de: 'Ventil hinzufügen',
        fr: 'Ajouter une vanne',
      ),
      run: (c) => c.shell.navigation.open(c.place.childByPath('addValve')),
    ),
    // Run by the shell whenever the child workflow opens, also by a link
    'prepareValve': ShellAction(
      icon: 'wateringPlans.plus',
      label: text(
        'Add a valve',
        de: 'Ventil hinzufügen',
        fr: 'Ajouter une vanne',
      ),
      run: (c) => _planOf(c.place).set<Object>(
        './#${UiKey.values}/draft',
        <String, dynamic>{'tap': 'houseTap', 'number': 1, 'name': ''},
        extend: true,
      ),
    ),
    'finishValve': ShellAction(
      icon: 'check',
      label: text('Add', de: 'Hinzufügen', fr: 'Ajouter'),
      run: _finishValve,
    ),
    'removeValve': ShellAction(
      icon: 'wateringPlans.trash2',
      label: text('Remove', de: 'Entfernen', fr: 'Supprimer'),
      confirmation: text(
        'Remove this valve?',
        de: 'Dieses Ventil entfernen?',
        fr: 'Supprimer cette vanne ?',
      ),
      run: (c) {
        final valve = c.place;
        c.shell
          ..navigation.open(valve.parent!)
          ..onPositionChange()
          ..edit(() => valve.parent = null);
      },
    ),
    'openTaps': ShellAction(
      icon: 'wateringPlans.droplet',
      label: text('Water taps', de: 'Wasserhähne', fr: 'Robinets'),
      run: (c) => c.shell.navigation.open(c.place.childByPath('waterTaps')),
    ),
    'startTest': ShellAction(
      icon: 'wateringPlans.play',
      label: text(
        'Start a test run',
        de: 'Probelauf starten',
        fr: 'Démarrer un essai',
      ),
      blockedBy: (c) => _isRunning(c.place)
          ? text(
              'A test is running already.',
              de: 'Es läuft schon ein Probelauf.',
              fr: 'Un essai est déjà en cours.',
            )
          : null,
      run: (c) => UiNode(c.place).setLive('isRunning', true),
    ),
    'stopTest': ShellAction(
      icon: 'x',
      label: text(
        'Stop the test run',
        de: 'Probelauf stoppen',
        fr: 'Arrêter l’essai',
      ),
      run: (c) => UiNode(c.place).setLive('isRunning', null),
    ),
  };

  // ...........................................................................
  static bool _isRunning(Tree<Json> place) =>
      UiNode(place).live['isRunning'] == true;

  // ...........................................................................
  /// The watering plan a place belongs to
  static Tree<Json> _planOf(Tree<Json> place) =>
      UiNode(place).upwards
          .firstWhere((e) => UiNode(e).values.containsKey('setup'));

  // ...........................................................................
  static void _addPlan(ActionContext context) {
    final app = _appOf(context.place);
    var number = 1;
    while (app.node.hasChildWithKey('plan$number')) {
      number++;
    }

    final plan = WateringPlan.create('plan$number', name: 'Plan $number');
    context.shell.edit(() {
      app.node.addChildren([app.adopt(plan)]);
      _mountTaps(app, plan);
    });
    context.shell.navigation.open(plan);
  }

  // ...........................................................................
  static void _finishValve(ActionContext context) {
    final step = context.place.parent!;
    final plan = _planOf(step);
    final draft = UiNode(plan).values['draft'] as Json;
    var number = WateringPlan.valvesOf(plan).length + 1;
    while (step.hasChildWithKey('valve$number')) {
      number++;
    }

    final valve = WateringPlan.valve(
      'valve$number',
      name: draft['name'] as String,
      tap: draft['tap'] as String,
      number: draft['number'] as int,
    );
    step.insertChild(
      step.children.toList().indexOf(context.place),
      _appOf(step).adopt(valve),
    );
    plan.remove('./#${UiKey.values}/draft');
  }
}

// #############################################################################
/// Reads the children of a kind
extension on Tree<Json> {
  List<Tree<Json>> childrenOfKind(UiKind kind) =>
      UiNode(this).childrenOf(kind).toList();
}
