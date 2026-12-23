// @license
// Copyright (c) inlavigo
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:gg_json/gg_json.dart';
import 'package:gg_shell_core/gg_shell_core.dart';
import 'package:gg_tree/gg_tree.dart';

// .............................................................................
/// The plantings of the user: trees in which a planting inherits what it does
/// not set itself. In a real app they are loaded from files.
List<Tree<Json>> examplePlantings() => [
  _planting(
    'vegetables',
    text('Vegetable Garden', de: 'Gemüsegarten', fr: 'Potager'),
    icon: 'plantings.listTree',
    color: '5eead4',
    values: {
      'collection': 'Kitchen Garden',
      'supply': {'tap': 'houseTap', 'valve': 1},
      'watering': {'amount': 80},
      'care': {'mulch': true, 'mixed': false},
      'harvest': {'style': 'gradual'},
    },
    children: [
      _planting(
        'pumpkins',
        text('Pumpkins', de: 'Kürbisse', fr: 'Citrouilles'),
        icon: 'plantings.sprout',
        color: 'fbbf24',
        values: {
          'supply': {'valve': 2},
        },
      ),
      _planting(
        'herbs',
        text('Herb Bed', de: 'Kräuterbeet', fr: 'Carré d’herbes'),
        icon: 'plantings.leaf',
        color: '5eead4',
        values: {
          'supply': {'tap': 'rainBarrel', 'valve': 3},
          'watering': {'amount': 65},
        },
        children: [
          for (final (key, name) in [
            ('basil', text('Basil', de: 'Basilikum', fr: 'Basilic')),
            ('parsley', text('Parsley', de: 'Petersilie', fr: 'Persil')),
            ('chives', text('Chives', de: 'Schnittlauch', fr: 'Ciboulette')),
            ('thyme', text('Thyme', de: 'Thymian', fr: 'Thym')),
          ])
            _planting(key, name, icon: 'plantings.sprout', color: 'c4a7f7'),
        ],
      ),
      _planting(
        'cherryTomatoes',
        text('Cherry Tomatoes', de: 'Kirschtomaten', fr: 'Tomates cerises'),
        icon: 'plantings.cherry',
        color: 'f87171',
      ),
    ],
  ),
  _planting(
    'fruitTrees',
    text('Fruit Trees', de: 'Obstbäume', fr: 'Arbres fruitiers'),
    icon: 'plantings.trees',
    color: 'c4a7f7',
    values: {
      'collection': 'Orchard',
      'supply': {'tap': 'rainBarrel', 'valve': 1},
      'watering': {'amount': 90},
    },
  ),
  _planting(
    'roseBed',
    text('Rose Bed', de: 'Rosenbeet', fr: 'Massif de roses'),
    icon: 'plantings.flower2',
    color: 'fbbf24',
    values: {
      'collection': 'Front Yard',
      'supply': {'tap': 'wellPump', 'valve': 10},
      'watering': {'amount': 75},
    },
  ),
];

// .............................................................................
Tree<Json> _planting(
  String key,
  Object label, {
  required String icon,
  required String color,
  Json values = const {},
  List<Tree<Json>> children = const [],
}) => Ui.item(
  key,
  label: label,
  tile: tile(icon: icon, color: color),
  values: values,
  children: children,
);
