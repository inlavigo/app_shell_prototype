// @license
// Copyright (c) inlavigo
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:gg_json/gg_json.dart';
import 'package:gg_tree/gg_tree.dart';

import 'shell.dart';

// #############################################################################
/// What an action works on
class ActionContext {
  /// Constructor
  const ActionContext({required this.shell, required this.place});

  /// The shell the action was started in
  final Shell shell;

  /// The place that offers the action
  final Tree<Json> place;
}

// #############################################################################
/// Something the user can do. The UI tree refers to it by an id.
class ShellAction {
  /// Constructor
  /// - [icon] The name of a Lucide icon
  /// - [label] and [help] Texts in several languages
  /// - [run] Does it
  /// - [blockedBy] Returns why the action is not possible right now, or null
  /// - [confirmation] A question. The action destroys something, so it only
  ///   runs after the user has answered it with yes.
  const ShellAction({
    required this.icon,
    required this.label,
    this.help,
    required this.run,
    this.blockedBy,
    this.confirmation,
    this.isActive,
  });

  /// The name of a Lucide icon, or a short text to be shown instead
  final String icon;

  /// The name of the action
  final Object label;

  /// Explains the action
  final Object? help;

  /// Does it
  final void Function(ActionContext context) run;

  /// Returns why the action is not possible right now, or null if it is
  final Object? Function(ActionContext context)? blockedBy;

  /// The question to be answered before something is destroyed
  final Object? confirmation;

  /// Returns true while what the action switches on is on
  final bool Function(ActionContext context)? isActive;

  /// Does the action destroy something?
  bool get isDestructive => confirmation != null;
}
