// @license
// Copyright (c) inlavigo
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:gg_json/gg_json.dart';
import 'package:gg_shell_core/gg_shell_core.dart';
import 'package:gg_tree/gg_tree.dart';

// .............................................................................
/// The areas a planting is edited in. All values belong to the planting chosen
/// in the region `planting`.
List<Tree<Json>> editorAreas() => [
  Ui.page(
    'overview',
    label: text('Overview', de: 'Übersicht', fr: 'Aperçu'),
    help: text(
      'Tap an area at the right to edit the chosen planting. The plus adds a '
      'planting below it.',
      de:
          'Tippe rechts auf einen Bereich, um die gewählte Pflanzung zu '
          'bearbeiten. Mit dem Plus fügst du darunter eine Pflanzung hinzu.',
      fr:
          'Touchez une zone à droite pour modifier la plantation choisie. Le '
          'plus en ajoute une en dessous.',
    ),
    view: 'overview',
  ),
  Ui.page(
    'display',
    label: text('Display', de: 'Anzeige', fr: 'Affichage'),
    help: text(
      'How the planting is shown on the plan of the garden.',
      de: 'Wie die Pflanzung im Gartenplan gezeigt wird.',
      fr: 'Comment la plantation est affichée sur le plan du jardin.',
    ),
    tile: tile(
      icon: 'plantings.slidersHorizontal',
      color: '94a3b8',
      summary: text(
        'Collection · color',
        de: 'Sammlung · Farbe',
        fr: 'Collection · couleur',
      ),
    ),
    children: [
      Ui.textField(
        'collection',
        label: text('Collection', de: 'Sammlung'),
        help: text(
          'The collection is shown below the name of the planting.',
          de: 'Die Sammlung steht unter dem Namen der Pflanzung.',
          fr: 'La collection est affichée sous le nom de la plantation.',
        ),
        value: '@planting#collection',
      ),
      Ui.choice(
        'color',
        label: text('Color', de: 'Farbe', fr: 'Couleur'),
        help: text(
          'The color of the planting on the plan.',
          de: 'Die Farbe der Pflanzung im Plan.',
          fr: 'La couleur de la plantation sur le plan.',
        ),
        value: '@planting#display/color',
        initial: 'violet',
        options: [
          UiOption(
            'violet',
            label: text('Violet', de: 'Violett', fr: 'Violet'),
          ),
          UiOption(
            'blue',
            label: text('Blue', de: 'Blau', fr: 'Bleu'),
          ),
          UiOption(
            'green',
            label: text('Green', de: 'Grün', fr: 'Vert'),
          ),
        ],
      ),
    ],
  ),
  Ui.page(
    'waterSupply',
    label: text('Water Supply', de: 'Wasseranschluss', fr: 'Arrivée d’eau'),
    help: text(
      'Where the water comes from. A planting without a tap of its own takes '
      'the one of the planting above.',
      de:
          'Woher das Wasser kommt. Eine Pflanzung ohne eigenen Hahn nimmt den '
          'der Pflanzung darüber.',
      fr:
          'D’où vient l’eau. Une plantation sans robinet propre prend celui '
          'de la plantation au-dessus.',
    ),
    tile: tile(
      icon: 'plantings.droplets',
      color: '38bdf8',
      summary: text(
        'Tap and valve',
        de: 'Hahn und Ventil',
        fr: 'Robinet et vanne',
      ),
    ),
    children: [
      Ui.choice(
        'tap',
        label: text('Tap', de: 'Wasserhahn', fr: 'Robinet'),
        help: text(
          'The tap whose water reaches this planting.',
          de: 'Der Hahn, dessen Wasser diese Pflanzung erreicht.',
          fr: 'Le robinet dont l’eau arrive à cette plantation.',
        ),
        value: '@planting#supply/tap',
        optionsFrom: '>taps',
      ),
      Ui.choice(
        'valve',
        label: text('Valve number', de: 'Ventilnummer', fr: 'Numéro de vanne'),
        help: text(
          'Only this valve opens for the planting.',
          de: 'Nur dieses Ventil öffnet sich für die Pflanzung.',
          fr: 'Seule cette vanne s’ouvre pour la plantation.',
        ),
        value: '@planting#supply/valve',
        initial: 1,
        options: UiOption.range(1, 16),
        style: UiChoiceStyle.grid,
      ),
    ],
  ),
  Ui.page(
    'layout',
    label: text('Layout', de: 'Anordnung', fr: 'Disposition'),
    help: text(
      'How close together the plants stand.',
      de: 'Wie dicht die Pflanzen beieinander stehen.',
      fr: 'À quelle distance les plantes sont les unes des autres.',
    ),
    tile: tile(
      icon: 'plantings.grid3x3',
      color: 'c4a7f7',
      summary: text(
        'Plants per row',
        de: 'Pflanzen pro Reihe',
        fr: 'Plantes par rang',
      ),
    ),
    children: [
      Ui.number(
        'perRow',
        label: text(
          'Plants per row',
          de: 'Pflanzen pro Reihe',
          fr: 'Plantes par rang',
        ),
        help: text(
          'The fewer plants there are, the more room each one has.',
          de: 'Je weniger Pflanzen, desto mehr Platz hat jede.',
          fr: 'Moins il y a de plantes, plus chacune a de place.',
        ),
        value: '@planting#layout/perRow',
        initial: 8,
        min: 1,
        max: 32,
      ),
    ],
  ),
  Ui.page(
    'care',
    label: text('Care', de: 'Pflege', fr: 'Entretien'),
    help: text(
      'Rules for the care. Each planting can switch them on or off for itself '
      'and the plantings below.',
      de:
          'Regeln für die Pflege. Jede Pflanzung kann sie für sich und die '
          'Pflanzungen darunter ein- oder ausschalten.',
      fr:
          'Règles d’entretien. Chaque plantation peut les activer pour elle '
          'et celles en dessous.',
    ),
    tile: tile(
      icon: 'plantings.shovel',
      color: 'fbbf24',
      summary: text(
        'Mulch and neighbours',
        de: 'Mulch und Nachbarn',
        fr: 'Paillage et voisins',
      ),
    ),
    children: [
      Ui.toggle(
        'mulch',
        label: text(
          'Cover the ground with mulch',
          de: 'Boden mulchen',
          fr: 'Pailler le sol',
        ),
        help: text(
          'Covered ground dries out more slowly.',
          de: 'Bedeckter Boden trocknet langsamer aus.',
          fr: 'Un sol couvert sèche moins vite.',
        ),
        value: '@planting#care/mulch',
      ),
      Ui.toggle(
        'mixed',
        label: text(
          'Allow mixed rows',
          de: 'Gemischte Reihen erlauben',
          fr: 'Autoriser les rangs mixtes',
        ),
        help: text(
          'Different plants may stand in the same row.',
          de: 'In einer Reihe dürfen verschiedene Pflanzen stehen.',
          fr: 'Un rang peut réunir des plantes différentes.',
        ),
        value: '@planting#care/mixed',
      ),
    ],
  ),
  Ui.page(
    'harvest',
    label: text('Harvest', de: 'Ernte', fr: 'Récolte'),
    help: text(
      'What happens when the plants are ripe.',
      de: 'Was geschieht, wenn die Pflanzen reif sind.',
      fr: 'Ce qui se passe quand les plantes sont mûres.',
    ),
    tile: tile(
      icon: 'plantings.shoppingBasket',
      color: 'c4a7f7',
      summary: text(
        'At once or bit by bit',
        de: 'Auf einmal oder nach und nach',
        fr: 'En une fois ou peu à peu',
      ),
    ),
    children: [
      Ui.choice(
        'style',
        label: text('Kind of harvest', de: 'Art der Ernte', fr: 'Type'),
        help: text(
          'Picked bit by bit, many plants keep growing.',
          de: 'Nach und nach geerntet wachsen viele Pflanzen weiter.',
          fr: 'Récoltées peu à peu, beaucoup de plantes repoussent.',
        ),
        value: '@planting#harvest/style',
        initial: 'gradual',
        style: UiChoiceStyle.list,
        options: [
          UiOption(
            'gradual',
            label: text('Bit by bit', de: 'Nach und nach', fr: 'Peu à peu'),
          ),
          UiOption(
            'atOnce',
            label: text('All at once', de: 'Alles auf einmal', fr: 'Tout'),
          ),
          UiOption(
            'never',
            label: text(
              'Let them flower',
              de: 'Blühen lassen',
              fr: 'Laisser fleurir',
            ),
          ),
        ],
      ),
    ],
  ),
  Ui.page(
    'watering',
    label: text('Watering', de: 'Gießen', fr: 'Arrosage'),
    help: text(
      'How much water the planting gets, and when.',
      de: 'Wie viel Wasser die Pflanzung bekommt, und wann.',
      fr: 'Combien d’eau reçoit la plantation, et quand.',
    ),
    view: 'watering',
    tile: tile(
      icon: 'plantings.slidersVertical',
      color: '38bdf8',
      summary: text(
        'Amount · time',
        de: 'Menge · Zeitpunkt',
        fr: 'Quantité · moment',
      ),
    ),
    children: [
      Ui.number(
        'amount',
        label: text('Amount of water', de: 'Wassermenge', fr: 'Quantité d’eau'),
        help: text(
          'How far the valve opens.',
          de: 'Wie weit sich das Ventil öffnet.',
          fr: 'L’ouverture de la vanne.',
        ),
        value: '@planting#watering/amount',
        initial: 80,
        min: 0,
        max: 100,
        unit: '%',
      ),
      Ui.number(
        'shift',
        label: text(
          'After sunrise',
          de: 'Nach Sonnenaufgang',
          fr: 'Après le lever du soleil',
        ),
        help: text(
          'Below zero, the watering starts before sunrise.',
          de: 'Unter null beginnt das Gießen vor Sonnenaufgang.',
          fr: 'En dessous de zéro, l’arrosage commence avant le lever.',
        ),
        value: '@planting#watering/shift',
        initial: 0,
        min: -50,
        max: 50,
        unit: 'min',
      ),
    ],
  ),
  Ui.page(
    'ground',
    label: text('Ground', de: 'Untergrund', fr: 'Support'),
    help: text(
      'What the plants grow in.',
      de: 'Worin die Pflanzen wachsen.',
      fr: 'Dans quoi poussent les plantes.',
    ),
    tile: tile(
      icon: 'plantings.layers',
      color: '60a5fa',
      summary: text(
        'Bed, raised bed or pot',
        de: 'Beet, Hochbeet oder Topf',
        fr: 'Pleine terre, bac ou pot',
      ),
    ),
    children: [
      Ui.choice(
        'kind',
        label: text('Grows in', de: 'Wächst in', fr: 'Pousse dans'),
        value: '@planting#ground/kind',
        initial: 'bed',
        options: [
          UiOption(
            'bed',
            label: text('Bed', de: 'Beet', fr: 'Terre'),
          ),
          UiOption(
            'raisedBed',
            label: text('Raised bed', de: 'Hochbeet', fr: 'Bac'),
          ),
          UiOption('pot', label: text('Pot', de: 'Topf')),
        ],
      ),
    ],
  ),
  Ui.page(
    'manage',
    label: text('Manage', de: 'Verwalten', fr: 'Gérer'),
    help: text(
      'Move the chosen planting among its neighbours, or remove it with all '
      'plantings below it.',
      de:
          'Verschiebe die gewählte Pflanzung unter ihren Nachbarn, oder '
          'entferne sie samt allen Pflanzungen darunter.',
      fr:
          'Déplacez la plantation choisie parmi ses voisines, ou supprimez-la '
          'avec toutes celles qu’elle contient.',
    ),
    tile: tile(
      icon: 'plantings.listTree',
      color: '5eead4',
      summary: text(
        'Order and remove',
        de: 'Ordnen und entfernen',
        fr: 'Ordonner et supprimer',
      ),
    ),
    children: [
      Ui.trigger(
        'moveUp',
        label: text('Move up', de: 'Nach oben', fr: 'Monter'),
        action: 'moveUp',
      ),
      Ui.trigger(
        'moveDown',
        label: text('Move down', de: 'Nach unten', fr: 'Descendre'),
        action: 'moveDown',
      ),
      Ui.trigger(
        'remove',
        label: text(
          'Remove the planting',
          de: 'Pflanzung entfernen',
          fr: 'Supprimer la plantation',
        ),
        action: 'removePlanting',
      ),
    ],
  ),
];
