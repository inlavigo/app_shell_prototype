// @license
// Copyright (c) inlavigo
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

// #############################################################################
/// The colors of the shell
abstract final class ShellColors {
  static const background = Color(0xFF0B0C11);
  static const card = Color(0xFF161920);
  static const raised = Color(0xFF2B2F3B);
  static const border = Color(0xFF2B2F3B);
  static const line = Color(0xFF3B3E48);
  static const text = Color(0xFFFAFAFA);
  static const muted = Color(0xFF9499A8);
  static const accent = Color(0xFFC4A7F7);
  static const ear = Color(0xFFE4E4E7);
  static const danger = Color(0xFFF87171);
  static const done = Color(0xFF86EFAC);
  static const pending = Color(0xFF525869);
}

// #############################################################################
/// The texts styles of the shell
abstract final class ShellTexts {
  /// The font of `shadcn_ui`
  static const fontFamily = 'packages/shadcn_ui/Geist';

  static const title = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    height: 1.25,
    fontWeight: FontWeight.w600,
    color: ShellColors.text,
  );
  static const small = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    height: 1.34,
    color: ShellColors.muted,
  );
  static const row = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    height: 1.3,
    fontWeight: FontWeight.w500,
    color: ShellColors.text,
  );
  static const question = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: ShellColors.text,
  );
  static const section = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    letterSpacing: 0.72,
    fontWeight: FontWeight.w500,
    color: ShellColors.muted,
  );
}

// .............................................................................
/// The theme of all widgets of `shadcn_ui`
final shellTheme = ShadThemeData(
  brightness: Brightness.dark,
  radius: BorderRadius.circular(8),
  colorScheme: const ShadZincColorScheme.dark(
    background: ShellColors.background,
    foreground: ShellColors.text,
    card: ShellColors.card,
    cardForeground: ShellColors.text,
    popover: ShellColors.card,
    popoverForeground: ShellColors.text,
    primary: ShellColors.text,
    primaryForeground: ShellColors.background,
    secondary: ShellColors.raised,
    secondaryForeground: ShellColors.text,
    muted: ShellColors.raised,
    mutedForeground: ShellColors.muted,
    accent: ShellColors.raised,
    accentForeground: ShellColors.text,
    destructive: ShellColors.danger,
    border: ShellColors.border,
    input: ShellColors.border,
    ring: ShellColors.accent,
  ),
);

// .............................................................................
/// Reads a color written as hex value, e.g. `c4a7f7`
Color colorOf(Object? hex, {Color fallback = ShellColors.accent}) =>
    hex is String ? Color(0xFF000000 | int.parse(hex, radix: 16)) : fallback;
