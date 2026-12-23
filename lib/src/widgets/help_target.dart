// @license
// Copyright (c) inlavigo
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:flutter/widgets.dart';
import 'package:gg_json/gg_json.dart';
import 'package:gg_tree/gg_tree.dart';

import 'shell_scope.dart';

// #############################################################################
/// Shows the help of a place or element while the user explores the app.
///
/// A tap shows it and still reaches the control. With a mouse it is enough
/// to move over it. Leaving it brings back what was shown before.
class HelpTarget extends StatelessWidget {
  /// Constructor
  /// - [node] The place or element that is explained
  const HelpTarget({super.key, required this.node, required this.child});

  /// The place or element that is explained
  final Tree<Json> node;

  /// The control
  final Widget child;

  // ...........................................................................
  @override
  Widget build(BuildContext context) {
    final shell = context.runtime.shell;
    return MouseRegion(
      opaque: false,
      onEnter: (_) => shell.hover(node),
      onExit: (_) => shell.hover(null),
      child: Listener(onPointerDown: (_) => shell.focus(node), child: child),
    );
  }
}
