// @license
// Copyright (c) inlavigo
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:gg_router/gg_router.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app/shell_runtime.dart';
import 'shell_hint.dart';
import 'shell_scope.dart';
import 'shell_screen.dart';
import 'shell_theme.dart';

// #############################################################################
/// Keeps the position across restarts
abstract interface class ShellStorage {
  /// Returns what was saved, or null
  Future<String?> read(String key);

  /// Saves a value
  Future<void> write(String key, String value);
}

// #############################################################################
/// Runs an app in the shell
class ShellApp extends StatefulWidget {
  /// Constructor
  /// - [runtime] The app and everything it needs
  /// - [storage] Keeps the position across restarts. Null forgets it.
  /// - [frame] Is put around the screen, e.g. the picture of a phone
  const ShellApp({super.key, required this.runtime, this.storage, this.frame});

  /// The app and everything it needs
  final ShellRuntime runtime;

  /// Keeps the position across restarts
  final ShellStorage? storage;

  /// Is put around the screen
  final Widget Function(BuildContext context, Widget screen)? frame;

  @override
  State<ShellApp> createState() => _ShellAppState();
}

// #############################################################################
class _ShellAppState extends State<ShellApp> {
  static const _positionKey = 'position';

  late final GgRouterDelegate _delegate;

  /// Must stay the same. With another one the router of Flutter forgets the
  /// address it is just about to open.
  final _parser = GgRouteInformationParser();

  // ...........................................................................
  @override
  void initState() {
    super.initState();
    final storage = widget.storage;
    _delegate = GgRouterDelegate(
      root: widget.runtime.route,
      restoreState: storage == null ? null : () => _read(storage),
      saveState: (state) => _write(storage, state),
      child: _Screen(runtime: widget.runtime, frame: widget.frame),
    );
  }

  // ...........................................................................
  /// A position that cannot be read or saved must not keep the app from
  /// running. It then starts where the address says.
  static Future<String?> _read(ShellStorage storage) async {
    try {
      final saved = await storage.read(_positionKey);
      return saved != null && jsonDecode(saved) is Map ? saved : null;
    } catch (_) {
      return null;
    }
  }

  // ...........................................................................
  static Future<void> _write(ShellStorage? storage, String state) async {
    try {
      await storage?.write(_positionKey, state);
    } catch (_) {
      // The position is lost with the next start, nothing else
    }
  }

  // ...........................................................................
  @override
  void dispose() {
    _delegate.dispose();
    super.dispose();
  }

  // ...........................................................................
  @override
  Widget build(BuildContext context) => ShadApp.router(
    title: 'App Shell Prototype',
    themeMode: ThemeMode.dark,
    theme: shellTheme,
    darkTheme: shellTheme,
    routerDelegate: _delegate,
    routeInformationParser: _parser,
  );
}

// #############################################################################
class _Screen extends StatefulWidget {
  const _Screen({required this.runtime, this.frame});

  final ShellRuntime runtime;
  final Widget Function(BuildContext context, Widget screen)? frame;

  @override
  State<_Screen> createState() => _ScreenState();
}

class _ScreenState extends State<_Screen> {
  final _hints = ShellHints();

  ShellRuntime get runtime => widget.runtime;

  // ...........................................................................
  @override
  void dispose() {
    _hints.dispose();
    super.dispose();
  }

  // ...........................................................................
  @override
  Widget build(BuildContext context) => ShellScope(
    runtime: runtime,
    languages: runtime.shell.languages,
    hints: _hints,
    child: ShellNodeBuilder<List<String>>(
      path: 'languages',
      builder: (context, languages) => ShellScope(
        runtime: runtime,
        languages: languages,
        hints: _hints,
        child: Builder(
          builder: (context) =>
              widget.frame?.call(context, const ShellScreen()) ??
              const ShellScreen(),
        ),
      ),
    ),
  );
}
