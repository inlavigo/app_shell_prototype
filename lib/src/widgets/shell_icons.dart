// @license
// Copyright (c) inlavigo
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// The Lucide icons the UI tree can refer to. Flutter removes icons that are
/// not named in the code, so each one has to be listed.
const shellIcons = <String, IconData>{
  'arrowDown': LucideIcons.arrowDown,
  'arrowLeft': LucideIcons.arrowLeft,
  'arrowRight': LucideIcons.arrowRight,
  'arrowUp': LucideIcons.arrowUp,
  'bot': LucideIcons.bot,
  'check': LucideIcons.check,
  'cherry': LucideIcons.cherry,
  'chevronDown': LucideIcons.chevronDown,
  'chevronLeft': LucideIcons.chevronLeft,
  'chevronRight': LucideIcons.chevronRight,
  'circleHelp': LucideIcons.circleHelp,
  'droplet': LucideIcons.droplet,
  'droplets': LucideIcons.droplets,
  'flower2': LucideIcons.flower2,
  'grid3x3': LucideIcons.grid3x3,
  'info': LucideIcons.info,
  'languages': LucideIcons.languages,
  'layers': LucideIcons.layers,
  'leaf': LucideIcons.leaf,
  'listTree': LucideIcons.listTree,
  'pause': LucideIcons.pause,
  'play': LucideIcons.play,
  'plus': LucideIcons.plus,
  'redo2': LucideIcons.redo2,
  'search': LucideIcons.search,
  'settings': LucideIcons.settings,
  'shoppingBasket': LucideIcons.shoppingBasket,
  'shovel': LucideIcons.shovel,
  'slidersHorizontal': LucideIcons.slidersHorizontal,
  'slidersVertical': LucideIcons.slidersVertical,
  'sparkles': LucideIcons.sparkles,
  'sprout': LucideIcons.sprout,
  'trash2': LucideIcons.trash2,
  'trees': LucideIcons.trees,
  'undo2': LucideIcons.undo2,
  'x': LucideIcons.x,
};

// #############################################################################
/// Shows an icon by its name. A name that is no icon is shown as text.
class ShellIcon extends StatelessWidget {
  /// Constructor
  const ShellIcon(this.name, {super.key, this.size = 20, this.color});

  /// The name of the icon
  final String name;

  /// The size of the icon
  final double size;

  /// The color of the icon
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final icon = shellIcons[name];
    return icon != null
        ? Icon(icon, size: size, color: color)
        : Text(
            name,
            style: TextStyle(
              fontSize: size * 0.65,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          );
  }
}
