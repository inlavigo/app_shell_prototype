// @license
// Copyright (c) inlavigo
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:gg_json/gg_json.dart';
import 'package:gg_tree/gg_tree.dart';

import '../ui_tree/ui.dart';
import '../ui_tree/ui_text.dart';

// .............................................................................
/// The taps of the garden. In a real app they are detected by a controller.
Tree<Json> exampleWaterTaps() => Ui.data(
  'taps',
  children: [
    for (final (key, place, isOn) in [
      (
        'houseTap',
        text(
          'South wall · 4 bar',
          de: 'Südwand · 4 bar',
          fr: 'Mur sud · 4 bar',
        ),
        true,
      ),
      (
        'rainBarrel',
        text(
          'Courtyard · 300 liters',
          de: 'Hof · 300 Liter',
          fr: 'Cour · 300 litres',
        ),
        true,
      ),
      (
        'wellPump',
        text(
          'Garden shed · 12 volts',
          de: 'Gartenhaus · 12 Volt',
          fr: 'Cabanon · 12 volts',
        ),
        false,
      ),
    ])
      Ui.toggle(key, label: _names[key]!, help: place, value: '#enabled')
        ..data['values'] = <String, dynamic>{'enabled': isOn},
  ],
);

// .............................................................................
final _names = {
  'houseTap': text('House tap', de: 'Hauswasser', fr: 'Robinet de la maison'),
  'rainBarrel': text('Rain barrel', de: 'Regentonne', fr: 'Cuve à pluie'),
  'wellPump': text('Well pump', de: 'Brunnenpumpe', fr: 'Pompe du puits'),
};
