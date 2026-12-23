// @license
// Copyright (c) inlavigo
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:gg_json/gg_json.dart';
import 'package:gg_tree/gg_tree.dart';

import '../../shell/shell.dart';
import '../../ui_tree/ui.dart';
import '../../ui_tree/ui_node.dart';
import '../../ui_tree/ui_text.dart';
import '../../workflow/flow.dart';

// #############################################################################
/// A watering plan: a place with its own data and the workflow to create it
abstract final class WateringPlan {
  // ...........................................................................
  /// Creates the part of the UI tree for a watering plan
  /// - [name] A name given by the user. It is the same in all languages.
  /// - [valves] The valves, by key and name
  static Tree<Json> create(
    String key, {
    required String name,
    Json setup = const {},
    Map<String, String> valves = const {},
  }) => Ui.page(
    key,
    label: name,
    help: text(
      'A watering plan is made in two steps. First you describe the garden, '
      'then you try the plan.',
      de:
          'Ein Bewässerungsplan entsteht in zwei Schritten. Zuerst beschreibst '
          'du den Garten, dann probierst du den Plan aus.',
      fr:
          'Un plan d’arrosage se crée en deux étapes : décrire le jardin, '
          'puis essayer le plan.',
    ),
    view: 'plan',
    undo: true,
    tile: tile(icon: 'droplets', color: '60a5fa'),
    values: {
      'setup': {
        'template': 'none',
        'kind': 'vegetables',
        'name': name,
        'source': 'valves',
        'interval': 3,
        ...setup,
      },
    },
    rents: rent(title: '{crumbs}', search: false),
    children: [_setup(valves), _testRun],
  );

  // ...........................................................................
  static Tree<Json> _setup(Map<String, String> valves) => Ui.workflow(
    'setup',
    label: text(
      'Set up the plan',
      de: 'Plan einrichten',
      fr: 'Préparer le plan',
    ),
    // The workflow is named in the subtitle already
    rents: rent(crumb: false, toolbar: ['undo', 'redo']),
    tile: tile(
      icon: 'slidersHorizontal',
      color: 'c4a7f7',
      summary: text(
        'Describe the garden',
        de: 'Den Garten beschreiben',
        fr: 'Décrire le jardin',
      ),
    ),
    steps: [
      Ui.step(
        'takeOver',
        label: text(
          'Take over a template',
          de: 'Vorlage übernehmen',
          fr: 'Reprendre un modèle',
        ),
        question: text(
          'Do you want to take over an existing template?',
          de: 'Möchtest du eine bestehende Vorlage übernehmen?',
          fr: 'Voulez-vous reprendre un modèle existant ?',
        ),
        help: text(
          'The template is noted with the plan. You go through all questions '
          'in any case.',
          de:
              'Die Vorlage wird am Plan vermerkt. Du gehst in jedem Fall alle '
              'Fragen durch.',
          fr:
              'Le modèle est noté avec le plan. Vous passez toutes les '
              'questions dans tous les cas.',
        ),
        children: [
          Ui.choice(
            'template',
            label: text('Template', de: 'Vorlage', fr: 'Modèle'),
            value: '#setup/template',
            style: UiChoiceStyle.list,
            options: [
              UiOption(
                'beds',
                label: text(
                  'Vegetable beds, standard',
                  de: 'Gemüsebeete Standard',
                  fr: 'Potager standard',
                ),
              ),
              UiOption(
                'pots',
                label: text(
                  'Pots on the balcony',
                  de: 'Töpfe auf dem Balkon',
                  fr: 'Pots sur le balcon',
                ),
              ),
              UiOption(
                'none',
                label: text(
                  'Start without a template',
                  de: 'Ohne Vorlage neu beginnen',
                  fr: 'Commencer sans modèle',
                ),
              ),
            ],
          ),
        ],
      ),
      Ui.step(
        'plantKind',
        label: text(
          'Kind of plants',
          de: 'Art der Pflanzen',
          fr: 'Type de plantes',
        ),
        question: text(
          'What kind of plants are watered?',
          de: 'Welche Art von Pflanzen wird gegossen?',
          fr: 'Quel type de plantes est arrosé ?',
        ),
        help: text(
          'Say what grows where the plan waters.',
          de: 'Sag, was dort wächst, wo der Plan gießt.',
          fr: 'Indiquez ce qui pousse là où le plan arrose.',
        ),
        children: [
          Ui.choice(
            'kind',
            label: text('Kind', de: 'Art', fr: 'Type'),
            value: '#setup/kind',
            options: [
              UiOption(
                'vegetables',
                label: text('Vegetables', de: 'Gemüse', fr: 'Légumes'),
              ),
              UiOption(
                'flowers',
                label: text('Flowers', de: 'Blumen', fr: 'Fleurs'),
              ),
              UiOption(
                'lawn',
                label: text('Lawn', de: 'Rasen', fr: 'Gazon'),
              ),
              UiOption(
                'trees',
                label: text('Trees', de: 'Bäume', fr: 'Arbres'),
              ),
            ],
          ),
        ],
      ),
      Ui.step(
        'name',
        label: text('Name', fr: 'Nom'),
        question: text(
          'What is the watering plan called?',
          de: 'Wie heißt der Bewässerungsplan?',
          fr: 'Comment s’appelle le plan d’arrosage ?',
        ),
        help: text(
          'Without a name you cannot go on.',
          de: 'Ohne Namen geht es nicht weiter.',
          fr: 'Sans nom, impossible de continuer.',
        ),
        status: 'stepReports',
        children: [
          Ui.textField(
            'name',
            label: text('Name', fr: 'Nom'),
            value: '#setup/name',
          ),
        ],
      ),
      Ui.step(
        'source',
        label: text('Source', de: 'Quelle'),
        question: text(
          'How does the water get to the plants?',
          de: 'Wie kommt das Wasser zu den Pflanzen?',
          fr: 'Comment l’eau arrive-t-elle aux plantes ?',
        ),
        help: text(
          'Valves open on their own. If you water by hand, the step for the '
          'valves is skipped.',
          de:
              'Ventile öffnen sich von selbst. Gießt du von Hand, entfällt der '
              'Schritt für die Ventile.',
          fr:
              'Les vannes s’ouvrent seules. Si vous arrosez à la main, l’étape '
              'des vannes est omise.',
        ),
        children: [
          Ui.choice(
            'source',
            label: text('Source', de: 'Quelle'),
            value: '#setup/source',
            options: [
              UiOption(
                'valves',
                label: text('Valves', de: 'Ventile', fr: 'Vannes'),
              ),
              UiOption(
                'byHand',
                label: text('Watering can', de: 'Gießkanne', fr: 'Arrosoir'),
              ),
            ],
          ),
        ],
      ),
      Ui.step(
        'waterValves',
        label: text('Valves', de: 'Ventile', fr: 'Vannes'),
        question: text(
          'Which valves are opened?',
          de: 'Welche Ventile werden geöffnet?',
          fr: 'Quelles vannes sont ouvertes ?',
        ),
        help: text(
          'Every valve that is switched on opens, each at its own time.',
          de: 'Jedes eingeschaltete Ventil öffnet sich, jedes zu seiner Zeit.',
          fr: 'Chaque vanne activée s’ouvre, chacune à son heure.',
        ),
        view: 'valves',
        texts: {
          'on': text(
            'On · valve {number}',
            de: 'An · Ventil {number}',
            fr: 'Activée · vanne {number}',
          ),
          'off': text('Off', de: 'Aus', fr: 'Désactivée'),
        },
        status: 'stepReports',
        onlyIf: ('setup/source', 'valves'),
        children: [
          Ui.trigger(
            'add',
            label: text(
              'Add a valve',
              de: 'Ventil hinzufügen',
              fr: 'Ajouter une vanne',
            ),
            action: 'startValve',
          ),
          Ui.trigger(
            'taps',
            label: text(
              'Manage the taps',
              de: 'Wasserhähne verwalten',
              fr: 'Gérer les robinets',
            ),
            action: 'openTaps',
          ),
          for (final MapEntry(:key, :value) in valves.entries)
            valve(key, name: value),
          _addValve,
        ],
      ),
      Ui.step(
        'days',
        label: text('Days', de: 'Tage', fr: 'Jours'),
        question: text(
          'How often is it watered?',
          de: 'Wie oft wird gegossen?',
          fr: 'À quelle fréquence arrose-t-on ?',
        ),
        help: text(
          'Rare and plenty is better than often and little: the roots grow '
          'deeper.',
          de:
              'Selten und viel ist besser als oft und wenig: Die Wurzeln '
              'wachsen tiefer.',
          fr:
              'Mieux vaut arroser rarement et beaucoup : les racines '
              'descendent plus bas.',
        ),
        children: [
          Ui.number(
            'interval',
            label: text(
              'Every n-th day',
              de: 'Jeden n-ten Tag',
              fr: 'Tous les n jours',
            ),
            value: '#setup/interval',
            min: 1,
            max: 12,
          ),
        ],
      ),
    ],
  );

  // ...........................................................................
  /// A valve. Its settings are a dialog over the step.
  static Tree<Json> valve(
    String key, {
    required String name,
    String tap = 'houseTap',
    int number = 1,
    bool isEnabled = true,
  }) => Ui.dialog(
    key,
    label: name,
    help: text(
      'These settings only hold in this plan: the valve with this number '
      'opens, earlier or later than the others.',
      de:
          'Gilt nur in diesem Plan: Das Ventil mit dieser Nummer öffnet sich, '
          'früher oder später als die anderen.',
      fr:
          'Valable dans ce plan seulement : la vanne portant ce numéro '
          's’ouvre, plus tôt ou plus tard que les autres.',
    ),
    undo: true,
    values: {
      'isEnabled': isEnabled,
      'valve': {'tap': tap, 'number': number, 'hours': 0, 'minutes': 0},
    },
    rents: rent(
      subtitle: text(
        'Valve settings',
        de: 'Ventil-Einstellungen',
        fr: 'Réglages de la vanne',
      ),
      toolbar: ['undo', 'redo'],
    ),
    children: [
      Ui.toggle(
        'isEnabled',
        label: text('Switched on', de: 'Eingeschaltet', fr: 'Activée'),
        value: '#isEnabled',
      ),
      Ui.choice(
        'tap',
        label: text('Tap', de: 'Wasserhahn', fr: 'Robinet'),
        help: text(
          'The tap the valve gets its water from.',
          de: 'Der Hahn, von dem das Ventil sein Wasser bekommt.',
          fr: 'Le robinet qui alimente la vanne.',
        ),
        value: '#valve/tap',
        optionsFrom: '>taps',
      ),
      Ui.choice(
        'number',
        label: text('Valve number', de: 'Ventilnummer', fr: 'Numéro de vanne'),
        help: text(
          'The number is printed on the valve.',
          de: 'Die Nummer steht auf dem Ventil.',
          fr: 'Le numéro est inscrit sur la vanne.',
        ),
        value: '#valve/number',
        options: UiOption.range(1, 16),
        style: UiChoiceStyle.grid,
      ),
      Ui.choice(
        'hours',
        label: text(
          'Hours later',
          de: 'Stunden später',
          fr: 'Heures plus tard',
        ),
        help: text(
          'Moves the start by whole hours.',
          de: 'Verschiebt den Beginn um ganze Stunden.',
          fr: 'Décale le début d’heures entières.',
        ),
        value: '#valve/hours',
        options: UiOption.range(-2, 2),
      ),
      Ui.number(
        'minutes',
        label: text(
          'Minutes later',
          de: 'Minuten später',
          fr: 'Minutes plus tard',
        ),
        help: text(
          'Moves the start by minutes.',
          de: 'Verschiebt den Beginn um Minuten.',
          fr: 'Décale le début de quelques minutes.',
        ),
        value: '#valve/minutes',
        min: -59,
        max: 59,
      ),
      Ui.trigger(
        'remove',
        label: text(
          'Remove the valve',
          de: 'Ventil entfernen',
          fr: 'Supprimer la vanne',
        ),
        action: 'removeValve',
      ),
    ],
  );

  // ...........................................................................
  /// A child workflow: it lies over the step and has steps of its own. What
  /// is entered is a draft until it is confirmed.
  static Tree<Json> get _addValve => Ui.workflow(
    'addValve',
    label: text(
      'Add a valve',
      de: 'Ventil hinzufügen',
      fr: 'Ajouter une vanne',
    ),
    isChild: true,
    onStart: 'prepareValve',
    onConfirm: 'finishValve',
    // The workflow is named in the subtitle already
    rents: rent(crumb: false),
    steps: [
      Ui.step(
        'tap',
        label: text('Tap', de: 'Wasserhahn', fr: 'Robinet'),
        question: text(
          'Which tap is it connected to?',
          de: 'An welchem Wasserhahn ist es angeschlossen?',
          fr: 'À quel robinet est-elle raccordée ?',
        ),
        help: text(
          'Taps are switched on in the settings.',
          de: 'Wasserhähne werden in den Einstellungen eingeschaltet.',
          fr: 'Les robinets s’activent dans les réglages.',
        ),
        children: [
          Ui.choice(
            'tap',
            label: text('Tap', de: 'Wasserhahn', fr: 'Robinet'),
            value: '#draft/tap',
            style: UiChoiceStyle.list,
            optionsFrom: '>taps',
          ),
        ],
      ),
      Ui.step(
        'number',
        label: text('Number', de: 'Nummer', fr: 'Numéro'),
        question: text(
          'Which number does the valve have?',
          de: 'Welche Nummer hat das Ventil?',
          fr: 'Quel numéro porte la vanne ?',
        ),
        help: text(
          'You find the number on the valve.',
          de: 'Die Nummer findest du auf dem Ventil.',
          fr: 'Le numéro se trouve sur la vanne.',
        ),
        children: [
          Ui.choice(
            'number',
            label: text(
              'Valve number',
              de: 'Ventilnummer',
              fr: 'Numéro de vanne',
            ),
            value: '#draft/number',
            options: UiOption.range(1, 16),
            style: UiChoiceStyle.grid,
          ),
        ],
      ),
      Ui.step(
        'name',
        label: text('Name', fr: 'Nom'),
        question: text(
          'What do you want to call it?',
          de: 'Wie möchtest du es nennen?',
          fr: 'Comment voulez-vous l’appeler ?',
        ),
        help: text(
          'The check adds the valve.',
          de: 'Der Haken legt das Ventil an.',
          fr: 'La coche ajoute la vanne.',
        ),
        status: 'stepReports',
        children: [
          Ui.textField(
            'name',
            label: text('Name', fr: 'Nom'),
            value: '#draft/name',
          ),
        ],
      ),
    ],
  );

  // ...........................................................................
  static Tree<Json> get _testRun => Ui.page(
    'testRun',
    label: text('Test run', de: 'Probelauf', fr: 'Essai'),
    help: text(
      'While the water runs, the right button stops it.',
      de: 'Während das Wasser läuft, stoppt die rechte Taste den Probelauf.',
      fr: 'Pendant que l’eau coule, le bouton de droite l’arrête.',
    ),
    view: 'testRun',
    texts: {
      'running': text(
        'The water is running …',
        de: 'Das Wasser läuft …',
        fr: 'L’eau coule …',
      ),
    },
    tile: tile(
      icon: 'play',
      color: 'f87171',
      summary: text(
        'Let the water run and watch',
        de: 'Wasser laufen lassen und zusehen',
        fr: 'Laisser couler et regarder',
      ),
    ),
    children: [
      Ui.trigger(
        'start',
        label: text(
          'Start a test run',
          de: 'Probelauf starten',
          fr: 'Démarrer un essai',
        ),
        action: 'startTest',
      ),
    ],
  );

  // ######################
  // Status of the steps
  // ######################

  // ...........................................................................
  /// Says about each step of a watering plan whether it is complete
  static Map<String, StepReport> reportsOf(Tree<Json> plan) {
    final setup = plan.childByPath('setup');
    final valves = valvesOf(plan);
    final draft = (UiNode(plan).values['draft'] as Json?) ?? const {};
    final setupValues = UiNode(plan).values['setup'] as Json;

    return {
      '${setup.path}/name': _needsName(setupValues['name']),
      '${setup.path}/waterValves/addValve/name': _needsName(draft['name']),
      '${setup.path}/waterValves': StepReport(
        status: valves.any((e) => UiNode(e).values['isEnabled'] == true)
            ? 'done'
            : 'problem',
      ),
    };
  }

  // ...........................................................................
  /// The valves of a watering plan
  static Iterable<Tree<Json>> valvesOf(Tree<Json> plan) => plan
      .childByPath('setup/waterValves')
      .children
      .where((e) => UiNode(e).values.containsKey('isEnabled'));

  // ...........................................................................
  static StepReport _needsName(Object? name) =>
      name is String && name.trim().isNotEmpty
      ? const StepReport(status: 'done')
      : StepReport(
          status: 'problem',
          blockedBy: text(
            'Enter a name first.',
            de: 'Gib zuerst einen Namen ein.',
            fr: 'Saisissez d’abord un nom.',
          ),
        );

  // ...........................................................................
  /// Returns the number of visible steps that are done
  static int doneStepsOf(Tree<Json> plan) {
    final flow = Flow(plan.childByPath('setup'));
    return flow.steps.where((e) => flow.visited.contains(e.key)).length;
  }
}
