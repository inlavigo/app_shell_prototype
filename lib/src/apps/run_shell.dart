// @license
// Copyright (c) inlavigo
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:gg_shell/gg_shell.dart';
import 'package:gg_shell_shadcn/gg_shell_shadcn.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'phone_frame.dart';

// .............................................................................
/// Starts an app in the shell
void runShell(AppModule module) {
  // The browser's address is read when the binding starts. So this must come
  // first, or a deep link is lost.
  usePathUrlStrategy();
  WidgetsFlutterBinding.ensureInitialized();

  final runtime = ShellRuntime(module, languages: const ['de', 'en']);
  runApp(
    ShellApp(
      runtime: runtime,
      // An app that runs alone keeps its position under its own name
      storage: PreferencesStorage(
        module is HostModule ? module.app.key : module.key,
      ),
      look: const ShadcnLook(),
      title: 'App Shell Prototype',
      wrap: (context, screen) => PhoneFrame(child: screen),
    ),
  );
}

// #############################################################################
/// Keeps values in the preferences of the device
class PreferencesStorage implements ShellStorage {
  /// Constructor
  /// - [prefix] Keeps the values of several apps apart
  PreferencesStorage(this.prefix);

  /// Keeps the values of several apps apart
  final String prefix;

  final _preferences = SharedPreferencesAsync();

  // ...........................................................................
  @override
  Future<String?> read(String key) async {
    // A state that cannot be read must not keep the app from starting
    try {
      return await _preferences.getString('$prefix.$key');
    } catch (_) {
      return null;
    }
  }

  // ...........................................................................
  @override
  Future<void> write(String key, String value) =>
      _preferences.setString('$prefix.$key', value);
}
