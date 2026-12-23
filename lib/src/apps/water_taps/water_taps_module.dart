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
import 'package:shadcn_ui/shadcn_ui.dart' show LucideIcons;

import '../example_taps.dart';

// #############################################################################
/// Switches the water taps of the garden on and off.
///
/// The smallest app of the prototype. It is there twice: in the settings, and
/// as a dialog in the watering plans. Both show the same taps, because the
/// host connects their input `taps` to the same node.
class WaterTapsModule extends AppModule {
  /// Constructor
  const WaterTapsModule();

  // ...........................................................................
  @override
  String get key => 'waterTaps';

  // ...........................................................................
  @override
  Tree<Json> buildUiTree() => Ui.app(
    key,
    label: text('Water taps', de: 'Wasserhähne', fr: 'Robinets'),
    help: text(
      'The taps bring the water into the garden. No valve gets water from a '
      'tap that is switched off.',
      de:
          'Die Hähne bringen das Wasser in den Garten. Ein ausgeschalteter '
          'Hahn versorgt kein Ventil.',
      fr:
          'Les robinets amènent l’eau au jardin. Un robinet fermé '
          'n’alimente aucune vanne.',
    ),
    // Without a widget of its own, the elements are listed
    view: 'elements',
    tile: tile(
      icon: 'waterTaps.droplets',
      color: '38bdf8',
      summary: text(
        'Where the water comes from',
        de: 'Woher das Wasser kommt',
        fr: 'D’où vient l’eau',
      ),
    ),
  )..data['elementsFrom'] = ['>taps'];

  // ...........................................................................
  @override
  Map<String, ShellIconBuilder> get icons => {
    'waterTaps.droplets': fontIcon(LucideIcons.droplets),
  };

  // ...........................................................................
  @override
  Map<String, Tree<Json>> createInputs() => {'taps': exampleWaterTaps()};
}
