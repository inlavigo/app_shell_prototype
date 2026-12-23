// @license
// Copyright (c) inlavigo
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:app_shell_prototype/src/app/shell_runtime.dart';
import 'package:app_shell_prototype/src/apps/garden/garden_module.dart';
import 'package:app_shell_prototype/src/automation/shell_remote.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gg_json/gg_json.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ShellRuntime runtime;
  late ShellRemote remote;

  setUp(() {
    runtime = ShellRuntime(
      const GardenModule(languages: ['en']),
      languages: const ['en'],
    );
    runtime.shell.navigate('/');
    remote = ShellRemote(runtime.scope);
  });

  tearDown(() {
    remote.dispose();
    runtime.dispose();
  });

  String uri() => '${runtime.shell.navigation.uri}';

  group('ShellRemote', () {
    test('has commands carried out in the order they are given', () async {
      // Three commands to two different inputs, sent in one go
      final answers = await Future.wait([
        remote.navigate('/wateringPlans'),
        remote.run('wateringPlans:addPlan'),
        remote.navigate('/'),
      ]);

      expect(
        [for (final answer in answers) answer['isOk']],
        [true, true, true],
      );
      expect(runtime.tree.childByPathOrNull('/wateringPlans/plan1'), isNotNull);
      expect(uri(), '/');
    });

    test('lets a command meet what the one before has changed', () async {
      const step = '/wateringPlans/southTerrace/setup/name';
      await remote.navigate(step);

      // Whether the step is complete is computed in the supply chain
      final answers = await Future.wait([
        remote.setValue('$step/name', ''),
        remote.run('workflow.next'),
      ]);

      expect(answers.last['isOk'], isFalse);
      expect(answers.last['reason'], 'Enter a name first.');
      expect(uri(), endsWith('/setup/name'));
    });

    test('gets an answer to every command, however many there are', () async {
      final answers = await Future.wait([
        for (var i = 0; i < 60; i++) remote.navigate('/'),
      ]);
      expect(answers, hasLength(60));
    });

    test('is told when a place does not exist', () async {
      final answer = await remote.run('openSettings', place: '/typo');
      expect(answer['isOk'], isFalse);
      expect(answer['reason'], 'There is no such place.');
      expect(uri(), '/');
    });

    test('cannot run what the screen does not offer', () async {
      await remote.navigate('/wateringPlans/southTerrace');
      final answer = await remote.run('plantings:removePlanting');
      expect(answer['isOk'], isFalse);
      expect(answer['reason'], 'This is not offered here.');
      expect(runtime.shell.prompt, isNull);
    });
  });

  group('a command that cannot be read', () {
    test('is answered, and the ones after it are carried out', () async {
      runtime.scope.findNode<List<Json>>('shell/actions/run')!.product = [
        {'id': 'a', 'action': 5},
        {'id': 'b', 'action': 'openSettings'},
      ];
      await Future<void>.delayed(const Duration(milliseconds: 30));

      expect(
        [
          for (final entry in runtime.supply.log.product)
            (entry['id'], entry['isOk']),
        ],
        [('a', false), ('b', true)],
      );
      expect(uri(), contains('settings=menu'));
    });
  });
}
