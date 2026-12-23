// @license
// Copyright (c) inlavigo
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'dart:async';

import 'package:app_shell_prototype/src/app/app_module.dart';
import 'package:app_shell_prototype/src/widgets/shell_app.dart';
import 'package:app_shell_prototype/src/app/shell_runtime.dart';
import 'package:app_shell_prototype/src/apps/plantings/plantings_module.dart';
import 'package:app_shell_prototype/src/app/host_module.dart';
import 'package:app_shell_prototype/src/apps/garden/garden_module.dart';
import 'package:app_shell_prototype/src/apps/watering_script.dart';
import 'package:app_shell_prototype/src/automation/shell_remote.dart';
import 'package:app_shell_prototype/src/shell/shell.dart';
import 'package:app_shell_prototype/src/widgets/place_page.dart';
import 'package:app_shell_prototype/src/widgets/shell_header.dart';
import 'package:app_shell_prototype/src/widgets/shell_hint.dart';
import 'package:app_shell_prototype/src/widgets/shell_icons.dart';
import 'package:app_shell_prototype/src/widgets/shell_theme.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gg_json/gg_json.dart';

void main() {
  late ShellRuntime runtime;

  Future<void> start(
    WidgetTester tester, {
    AppModule module = const GardenModule(languages: ['en', 'de']),
  }) async {
    tester.view
      ..physicalSize = const Size(844, 390)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    runtime = ShellRuntime(module, languages: const ['en', 'de']);
    await tester.pumpWidget(ShellApp(runtime: runtime));
    await tester.pumpAndSettle();
  }

  /// The supply chain checks for a few milliseconds whether nodes take too
  /// long. No timer must be left at the end of a test.
  void testShell(String name, Future<void> Function(WidgetTester) body) =>
      testWidgets(name, (tester) async {
        await body(tester);
        await tester.pump(const Duration(milliseconds: 50));
      });

  Finder ear({required bool isRight}) =>
      find.byWidgetPredicate((e) => e is ShellEar && e.isRight == isRight);

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  String uri() => '${runtime.shell.navigation.uri}';

  testShell('shows the four screens of the ticket', (tester) async {
    await start(tester);
    expect(find.text('Garden Planner'), findsOneWidget);
    expect(find.text('What do you want to open?'), findsOneWidget);

    await tap(tester, find.text('Plant Library'));
    await tap(tester, find.text('Vegetable Garden'));
    expect(uri(), '/plantings/editor?planting=vegetables&area=overview');
    expect(find.text('GARDEN'), findsOneWidget);
    expect(find.text('Water Supply'), findsOneWidget);
    expect(find.text('Cherry Tomatoes'), findsOneWidget);

    runtime.shell.navigate('/wateringPlans/southTerrace/setup/takeOver');
    await tester.pumpAndSettle();
    expect(
      find.text('Do you want to take over an existing template?'),
      findsOneWidget,
    );

    runtime.shell.navigate(
      '/wateringPlans/southTerrace/setup/waterValves/dripLine',
    );
    await tester.pumpAndSettle();
    expect(find.text('Hours later'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testShell('keeps the content away from the camera of a phone', (
    tester,
  ) async {
    tester.view.padding = const FakeViewPadding(left: 59, right: 59);
    await start(tester);
    // The corner buttons stay in the corners
    expect(tester.getTopRight(ear(isRight: true)), const Offset(844, 0));
    expect(tester.getTopLeft(find.byType(PlaceTile).first).dx, 59);
    expect(tester.getTopRight(find.byType(PlaceTile).last).dx, 844 - 59);
  });

  testShell('says why a corner button cannot be used', (tester) async {
    await start(tester);
    const step = '/wateringPlans/southTerrace/setup/name';
    runtime.shell.navigate(step);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), '');
    await tester.pumpAndSettle();
    expect(find.text('Enter a name first.'), findsNothing);
    await tap(tester, ear(isRight: true));
    expect(find.text('Enter a name first.'), findsOneWidget);
    expect(uri(), endsWith('/setup/name'));
  });

  testShell('cancels a child workflow with the escape key', (tester) async {
    await start(tester);
    const step = '/wateringPlans/southTerrace/setup/waterValves';
    runtime.shell.navigate('$step/addValve/number');
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(uri(), endsWith('/setup/water-valves'));
  });

  testShell('handles the escape key once while a text field has the focus', (
    tester,
  ) async {
    await start(tester);
    const step = '/wateringPlans/southTerrace/setup/waterValves';
    runtime.shell.navigate('$step/addValve/name');
    await tester.pumpAndSettle();
    await tap(tester, find.byType(EditableText));

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(uri(), endsWith('/setup/water-valves'));
  });

  testShell('closes the reason of a button before it leaves the place', (
    tester,
  ) async {
    await start(tester);
    const step = '/wateringPlans/southTerrace/setup/waterValves';
    runtime.shell.navigate('$step/addValve/name');
    await tester.pumpAndSettle();
    await tap(tester, ear(isRight: true));
    expect(find.text('Enter a name first.'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Enter a name first.'), findsNothing);
    expect(uri(), endsWith('/add-valve/name'));

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(uri(), endsWith('/setup/water-valves'));
  });

  testShell('points at a button with the arrow of its hint', (tester) async {
    await start(tester);
    runtime.shell.navigate(
      '/wateringPlans/southTerrace/setup/waterValves/addValve/name',
    );
    await tester.pumpAndSettle();
    await tap(tester, ear(isRight: true));

    const reason = 'Enter a name first.';
    final button = tester.getRect(ear(isRight: true));
    final arrow = tester.getRect(find.byKey(ShellHintLayer.arrowKey));
    final text = tester.getRect(find.text(reason));

    // The tip is at the middle of the visible part of the ear, right below
    // it, and the bubble stays on the screen
    expect(arrow.center.dx, closeTo(button.right - 28, 1));
    expect(arrow.top, closeTo(button.bottom - 16, 1));
    expect(text.top, greaterThan(arrow.top));
    expect(text.right, lessThan(844 - 8));

    // It is written as large as everything else
    final style = tester.widget<Text>(find.text(reason)).style!;
    expect(style.fontSize, ShellTexts.row.fontSize);

    // A tap anywhere takes it away
    await tester.tapAt(const Offset(300, 300));
    await tester.pumpAndSettle();
    expect(find.text(reason), findsNothing);
  });

  testShell('lets a button take its own hint away again', (tester) async {
    await start(tester);
    runtime.shell.navigate(
      '/plantings/editor?planting=vegetables/cherry-tomatoes&area=manage',
    );
    await tester.pumpAndSettle();
    const reason = 'The planting is the last one already.';

    await tap(tester, find.text('Move down'));
    expect(find.text(reason), findsOneWidget);
    await tap(tester, find.text('Move down'));
    expect(find.text(reason), findsNothing);
  });

  testShell('says why a button on a page cannot be used', (tester) async {
    await start(tester);
    runtime.shell.navigate(
      '/plantings/editor?planting=vegetables/pumpkins&area=manage',
    );
    await tester.pumpAndSettle();
    const reason = 'The planting is the first one already.';
    expect(find.text(reason), findsNothing);

    await tap(tester, find.text('Move up'));
    expect(find.text(reason), findsOneWidget);
    expect(runtime.shell.canUndo, isFalse);
  });

  testShell('keeps the text field of a step above the keyboard', (
    tester,
  ) async {
    await start(tester);
    runtime.shell.navigate('/wateringPlans/southTerrace/setup/name');
    await tester.pumpAndSettle();

    tester.view.viewInsets = const FakeViewPadding(bottom: 200);
    await tap(tester, find.byType(EditableText));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byType(EditableText)).bottom, lessThan(190));
  });

  testShell('shows a text in the search field that comes from outside', (
    tester,
  ) async {
    await start(tester);
    runtime.shell
      ..navigate('/plantings')
      ..run('search');
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'rose');
    await tester.pumpAndSettle();

    runtime.query.value = 'fruit';
    await tester.pumpAndSettle();
    final field = tester.widget<EditableText>(find.byType(EditableText));
    expect(field.controller.text, 'fruit');
    expect(find.text('Fruit Trees'), findsOneWidget);
    expect(find.text('Rose Bed'), findsNothing);
  });

  testShell('makes a step of its own of what is typed for another node', (
    tester,
  ) async {
    await start(tester);
    const editor = '/plantings/editor/planting/vegetables';
    runtime.shell.navigate(
      '/plantings/editor?planting=vegetables/pumpkins&area=display',
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'AAA');
    await tester.pumpAndSettle();

    // The field keeps the focus while another planting is chosen
    runtime.shell.navigate('$editor/herbs');
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'BBB');
    await tester.pumpAndSettle();

    String? collectionOf(String key) => runtime.tree
        .childByPath('$editor/$key')
        .getOrNull<String>('./#values/collection');

    runtime.shell.undo();
    expect(collectionOf('herbs'), isNull);
    expect(collectionOf('pumpkins'), 'AAA');
    expect(runtime.shell.canUndo, isTrue);
  });

  testShell('tells a screen reader which option is chosen', (tester) async {
    final semantics = tester.ensureSemantics();
    await start(tester);
    runtime.shell.navigate(
      '/wateringPlans/southTerrace/setup/waterValves/dripLine',
    );
    await tester.pumpAndSettle();

    expect(
      tester.getSemantics(find.text('16')),
      isSemantics(isButton: true, isInMutuallyExclusiveGroup: true),
    );
    expect(
      tester.getSemantics(find.text('House tap')),
      isSemantics(isButton: true, isSelected: true),
    );
    semantics.dispose();
  });

  testShell('does not read out what a question covers', (tester) async {
    final semantics = tester.ensureSemantics();
    await start(tester);
    runtime.shell.navigate(
      '/plantings/editor?planting=vegetables/pumpkins&area=manage',
    );
    await tester.pumpAndSettle();
    expect(find.semantics.byLabel(RegExp('Move down')), findsOne);

    await tap(tester, find.text('Remove the planting'));
    expect(find.textContaining('Remove this planting'), findsOneWidget);
    expect(find.semantics.byLabel(RegExp('Move down')), findsNothing);

    // A tap on the question itself is no answer
    await tap(tester, find.textContaining('Remove this planting'));
    expect(runtime.shell.prompt, isNotNull);
    semantics.dispose();
  });

  testShell('does not read out what an overlay covers', (tester) async {
    final semantics = tester.ensureSemantics();
    await start(tester);
    expect(find.semantics.byLabel(RegExp('Plant Library')), findsOne);
    runtime.shell.run('openSettings');
    await tester.pumpAndSettle();
    expect(find.semantics.byLabel(RegExp('Plant Library')), findsNothing);
    expect(find.semantics.byLabel(RegExp('Languages')), findsOne);
    semantics.dispose();
  });

  testShell('goes through a workflow with the corner buttons', (tester) async {
    await start(tester);
    runtime.shell.navigate('/wateringPlans/southTerrace/setup/takeOver');
    await tester.pumpAndSettle();
    for (var i = 0; i < 5; i++) {
      await tap(tester, ear(isRight: true));
    }
    expect(uri(), endsWith('/setup/days'));
    await tap(tester, ear(isRight: false));
    expect(uri(), endsWith('/setup/water-valves'));
  });

  testShell('shows the help of what is tapped or hovered', (tester) async {
    await start(tester);
    runtime.shell.navigate(
      '/plantings/editor?planting=vegetables&area=water-supply',
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Where the water comes from'), findsOneWidget);

    await tap(tester, find.text('Rain barrel'));
    expect(
      find.textContaining('whose water reaches this planting'),
      findsOneWidget,
    );

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(find.text('Valve number')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Only this valve opens'), findsOneWidget);

    await mouse.moveTo(Offset.zero);
    await tester.pumpAndSettle();
    expect(
      find.textContaining('whose water reaches this planting'),
      findsOneWidget,
    );
    await mouse.removePointer();
  });

  testShell('finds texts in all languages of the user', (tester) async {
    await start(tester);
    for (final word in ['Ventilnummer', 'valve number']) {
      runtime.shell.navigate('/');
      runtime.shell.run('search');
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText), word);
      await tester.pumpAndSettle();
      await tap(tester, find.text('Valve number').first);
      expect(uri(), contains('area=water-supply'));
      expect(find.textContaining('Only this valve opens'), findsOneWidget);
    }
  });

  testShell('shows another language at once', (tester) async {
    await start(tester);
    runtime.shell.navigate('/settings/language');
    await tester.pumpAndSettle();
    await tap(tester, find.text('Français').first);
    expect(find.text('Langues'), findsWidgets);
    expect(find.text('Première langue'), findsOneWidget);
  });

  testShell('rents a corner button to a running view', (tester) async {
    await start(tester);
    runtime.shell.navigate('/wateringPlans/southTerrace/testRun');
    await tester.pumpAndSettle();
    await tap(tester, find.text('Start a test run'));
    expect(find.text('The water is running …'), findsOneWidget);
    await tap(tester, ear(isRight: true));
    expect(find.text('The water is running …'), findsNothing);
    await tap(tester, ear(isRight: true));
    expect(uri(), contains('hands-on=hose'));
  });

  testShell('runs an app on its own', (tester) async {
    await start(tester, module: const HostModule(PlantingsModule()));
    expect(find.text('Plant Library'), findsOneWidget);
    await tap(tester, find.text('Fruit Trees'));
    expect(uri(), '/plantings/editor?planting=fruit-trees&area=overview');
  });

  group('control from outside', () {
    /// Commands need frames to come to rest
    Future<T> pumpUntilDone<T>(WidgetTester tester, Future<T> future) async {
      T? result;
      Object? error;
      var isDone = false;
      unawaited(
        future
            .then<void>((value) => result = value)
            .catchError((Object e) {
              error = e;
            })
            .whenComplete(() => isDone = true),
      );
      for (var i = 0; i < 2000 && !isDone; i++) {
        await tester.pump(const Duration(milliseconds: 40));
      }
      if (error != null) {
        fail('$error');
      }
      expect(isDone, isTrue, reason: 'The command never came to rest');
      return result as T;
    }

    testShell('creates a watering plan without touching a widget', (
      tester,
    ) async {
      // The screen shows German, the outside reads English
      await start(tester, module: const GardenModule());
      final remote = ShellRemote(runtime.scope);
      final valves = await pumpUntilDone(tester, WateringScript(remote).run());

      expect(valves, ['Flower Pots']);
      expect(uri(), '/watering-plans/plan1');
      expect(find.text('Plan einrichten'), findsOneWidget);
      expect(find.text('Made by a script'), findsOneWidget);
      remote.dispose();
    });

    testShell('reads the state after a transition', (tester) async {
      await start(tester);
      final remote = ShellRemote(runtime.scope);
      final answer = remote.navigate('/plantings');
      await tester.pump();
      await tester.pump();
      expect(tester.hasRunningAnimations, isTrue);
      await pumpUntilDone(
        tester,
        answer.then((_) => remote.waitUntilSettled()),
      );
      expect(tester.hasRunningAnimations, isFalse);
      remote.dispose();
    });

    testShell('is refused when it is not allowed', (tester) async {
      await start(tester);
      final remote = ShellRemote(runtime.scope);
      runtime.shell.access = const ShellAccess(isReadOnly: true);
      final answer = await pumpUntilDone(tester, remote.navigate('/plantings'));
      expect(answer['isOk'], isFalse);
      expect(answer['reason'], contains('not allowed'));
      expect(uri(), '/');

      runtime.shell.access = const ShellAccess(allowedActions: {'undo'});
      final other = await pumpUntilDone(tester, remote.run('openSettings'));
      expect(other['isOk'], isFalse);
      remote.dispose();
    });

    testShell('reorders and removes, and answers the question', (tester) async {
      await start(tester);
      final remote = ShellRemote(runtime.scope);
      Future<Json> run(Future<Json> command) => pumpUntilDone(tester, command);
      List<String> plantings() => [
        for (final e
            in runtime.tree
                .childByPath('/plantings/editor/planting/vegetables')
                .children)
          e.key,
      ];

      await run(
        remote.navigate('/plantings/editor/planting/vegetables/cherryTomatoes'),
      );
      await run(remote.navigate('/plantings/editor/area/manage'));
      const place = '/plantings/editor/area/manage';
      await run(remote.run('plantings:moveUp', place: place));
      expect(plantings(), ['pumpkins', 'cherryTomatoes', 'herbs']);

      final asked = await run(
        remote.run('plantings:removePlanting', place: place),
      );
      expect(asked['isOk'], isFalse);
      final prompt = remote.screen['prompt'] as Json;
      expect(prompt['question'], contains('Remove this planting'));
      expect(plantings(), hasLength(3));

      await run(remote.run('prompt.yes'));
      expect(plantings(), ['pumpkins', 'herbs']);
      remote.dispose();
    });

    testShell('is visible to the user for a moment', (tester) async {
      await start(tester);
      double opacity() => tester
          .widget<AnimatedOpacity>(
            find.ancestor(
              of: find.byWidgetPredicate(
                (e) => e is ShellIcon && e.name == 'bot',
              ),
              matching: find.byType(AnimatedOpacity),
            ),
          )
          .opacity;
      expect(opacity(), 0);
      final remote = ShellRemote(runtime.scope);
      await pumpUntilDone(tester, remote.navigate('/plantings'));
      await tester.pump();
      expect(opacity(), 1);
      await tester.pump(const Duration(seconds: 3));
      expect(opacity(), 0);
      remote.dispose();
    });

    testShell('answers each command, in the order they were given', (
      tester,
    ) async {
      await start(tester);
      final remote = ShellRemote(runtime.scope);
      final answers = await pumpUntilDone(
        tester,
        Future.wait([
          remote.navigate('/nowhere'),
          remote.navigate('/plantings'),
          remote.setValue('/unknown', 1),
        ]),
      );
      expect([for (final Json a in answers) a['isOk']], [false, true, false]);
      expect(uri(), '/plantings');

      // The log has them in the order they were carried out
      expect(
        [
          for (final entry in runtime.supply.log.product)
            entry['target'] ?? entry['element'],
        ],
        ['/nowhere', '/plantings', '/unknown'],
      );
      remote.dispose();
    });
  });

  group('supply chain', () {
    testShell('takes values from the tree and writes them back', (
      tester,
    ) async {
      await start(tester);
      final app = runtime.apps.firstWhere((e) => e.module.key == 'plantings');
      final herbs = app.node.childByPath('editor/planting/vegetables/herbs');
      final output = app.scope.node<String>('basilOutput')!;

      // Tree -> supply chain, inherited from the herb bed
      herbs.set('./#values/supply/valve', 12);
      await tester.pump();
      expect(output.product, 'Basil → valve 12');

      // Supply chain -> tree
      app.scope.node<Object?>('weatherStation')!.product = 33;
      await tester.pump();
      expect(herbs.parent!.get<int>('./#values/watering/amount'), 33);
    });
  });
}
