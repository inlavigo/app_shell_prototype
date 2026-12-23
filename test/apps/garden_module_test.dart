// @license
// Copyright (c) inlavigo
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:app_shell_prototype/src/apps/garden/garden_module.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gg_shell/gg_shell.dart';
import 'package:gg_shell_core/gg_shell_core.dart';
import 'package:gg_shell_shadcn/gg_shell_shadcn.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('GardenModule with all its apps', () {
    late ShellRuntime runtime;

    setUp(() => runtime = ShellRuntime(const GardenModule()));
    tearDown(() => runtime.dispose());

    test('has a UI tree without mistakes', () {
      final check = UiCheck(
        runtime.tree,
        actions: runtime.shell.actions.keys.toSet(),
      );
      expect(check.errors, isEmpty);
    });

    test('needs nothing the look cannot draw', () {
      expect(missingInLook(runtime, const ShadcnLook()), isEmpty);
    });
  });
}
