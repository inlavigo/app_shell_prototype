// @license
// Copyright (c) inlavigo
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:app_shell_prototype/src/app/app_module.dart';
import 'package:app_shell_prototype/src/app/shell_runtime.dart';
import 'package:app_shell_prototype/src/apps/watering_plans/watering_plans_module.dart';
import 'package:app_shell_prototype/src/app/host_module.dart';
import 'package:app_shell_prototype/src/apps/garden/garden_module.dart';
import 'package:app_shell_prototype/src/shell/shell.dart';
import 'package:app_shell_prototype/src/shell/shell_action.dart';
import 'package:app_shell_prototype/src/shell/shell_reader.dart';
import 'package:app_shell_prototype/src/ui_tree/ui.dart';
import 'package:app_shell_prototype/src/ui_tree/ui_node.dart';
import 'package:app_shell_prototype/src/ui_tree/ui_value.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gg_json/gg_json.dart';
import 'package:gg_tree/gg_tree.dart';

/// A page with a child workflow that starts a child workflow of its own
class _NestedModule extends AppModule {
  const _NestedModule();

  @override
  String get key => 'nested';

  @override
  Tree<Json> buildUiTree() => Ui.app(
    key,
    label: 'Nested',
    children: [
      Ui.page(
        'page',
        label: 'Page',
        undo: true,
        values: {'x': 1},
        children: [
          Ui.workflow(
            'outer',
            label: 'Outer',
            isChild: true,
            steps: [
              Ui.step(
                'one',
                label: 'One',
                help: 'The only step',
                // A step may rent a corner button of its own
                rents: rent(navRight: 'special'),
                children: [
                  _x,
                  Ui.workflow(
                    'inner',
                    label: 'Inner',
                    isChild: true,
                    steps: [
                      Ui.step(
                        'a',
                        label: 'A',
                        help: 'The only step',
                        children: [_x],
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );

  static Tree<Json> get _x =>
      Ui.number('x', label: 'X', value: '#x', min: 0, max: 9);

  @override
  Map<String, ShellAction> get actions => {
    'special': ShellAction(icon: 'check', label: 'Special', run: (_) {}),
  };
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ShellRuntime runtime;
  late Shell shell;

  setUp(() {
    runtime = ShellRuntime(
      const GardenModule(languages: ['en']),
      languages: const ['en'],
    );
    shell = runtime.shell;
    shell.navigate('/');
  });

  tearDown(() => runtime.dispose());

  Tree<Json> at(String path) => runtime.tree.childByPath(path);
  Json slots() => ShellReader(shell).slots;
  Json origins() => ShellReader(shell).origins;
  String? action(String slot) => (slots()[slot] as Json?)?['action'] as String?;
  String uri() => '${shell.navigation.uri}';
  List<String> toolbar(String slot) => [
    for (final e in (slots()[slot] as List).cast<Json>()) e['action'] as String,
  ];
  List<String> steps() => [
    for (final e
        in ((slots()['subtitle'] as Json)['steps'] as List).cast<Json>())
      e['status'] as String,
  ];

  const setup = '/wateringPlans/southTerrace/setup';

  group('slots', () {
    test('are rented by the outermost app at the start', () {
      expect(uri(), '/');
      expect(slots()['title'], 'Garden Planner');
      expect(
        (slots()['subtitle'] as Json)['text'],
        'What do you want to open?',
      );
      expect(action('navLeft'), isNull);
      expect(action('navRight'), 'openHandsOn');
      expect(toolbar('toolbar'), isEmpty);
      expect(toolbar('toolbarGlobal'), ['search', 'openSettings']);
      expect((slots()['help'] as Json)['label'], 'Garden Planner');
    });

    test('come from several regions at once', () {
      shell.navigate(
        '/plantings/editor?planting=vegetables/herbs&area=water-supply',
      );
      expect(
        uri(),
        '/plantings/editor?planting=vegetables/herbs&area=water-supply',
      );
      expect(slots()['title'], 'Herb Bed');
      expect((slots()['subtitle'] as Json)['text'], 'Kitchen Garden');
      expect((slots()['help'] as Json)['label'], 'Water Supply');
      expect(toolbar('toolbar'), [
        'plantings:pause',
        'plantings:half',
        'undo',
        'redo',
      ]);
      expect(toolbar('toolbarGlobal'), ['openSettings']);
      expect(origins()['title'], '/plantings/editor/planting (data)');
      expect(origins()['navLeft'], '/plantings/editor/area/waterSupply (rule)');
      expect(origins()['navRight'], '/ (data)');
    });

    test('belong to an overlay while it is open', () {
      shell.navigate('/plantings/editor');
      shell.run('openSettings');
      expect(uri(), contains('settings=menu'));
      expect(slots()['title'], 'Settings');
      expect(action('navLeft'), 'nav.close');
      expect(action('navRight'), isNull);

      shell.navigate('/settings/language');
      expect(action('navLeft'), 'nav.up');
      shell
        ..run('nav.up')
        ..run('nav.close');
      expect(uri(), startsWith('/plantings/editor?'));
      expect(uri(), isNot(contains('settings')));
    });

    test('are free again when a place below an overlay is opened', () {
      shell
        ..navigate('/settings/language')
        ..navigate('/plantings/editor/area/watering');
      expect(uri(), isNot(contains('settings')));
      expect(slots()['title'], 'Vegetable Garden');
    });

    test('of a child workflow change with its steps', () {
      shell.navigate('$setup/waterValves');
      expect(action('navLeft'), 'workflow.back');
      expect(action('navRight'), 'workflow.next');
      expect(steps(), hasLength(6));

      shell.run('wateringPlans:startValve', place: at('$setup/waterValves'));
      expect(slots()['title'], 'South Terrace · Valves · Tap');
      expect((slots()['subtitle'] as Json)['text'], 'Add a valve');
      expect(steps(), ['current', 'pending', 'pending']);
      expect(action('navLeft'), 'flow.cancel');
      expect(action('navRight'), 'workflow.next');

      shell.run('workflow.next');
      expect(action('navLeft'), 'workflow.back');
      expect(action('navRight'), 'workflow.next');

      shell.run('workflow.next');
      expect(action('navRight'), 'flow.confirm');
    });
  });

  group('regions', () {
    test('move without changing the others', () {
      shell.navigate(
        '/plantings/editor?planting=vegetables/herbs&area=watering',
      );
      shell.navigate('/plantings/editor/planting/vegetables/cherryTomatoes');
      expect(
        uri(),
        '/plantings/editor?planting=vegetables/cherry-tomatoes&area=watering',
      );
    });

    test('go up from an area to the overview, then out of the editor', () {
      shell.navigate('/plantings/editor?planting=vegetables&area=watering');
      shell.run('nav.up');
      expect(uri(), endsWith('area=overview'));
      shell.run('nav.up');
      expect(uri(), '/plantings');
      shell.run('nav.up');
      expect(uri(), '/');
    });
  });

  group('values', () {
    UiValue valve() => UiValue(at('/plantings/editor/area/waterSupply/valve'));

    test('are inherited, overridden and inherited again', () {
      shell.navigate('/plantings/editor/planting/vegetables/herbs/basil');
      expect(valve().value, 3);
      expect(valve().inheritedFrom?.key, 'herbs');

      shell.setValue(valve().element, 7);
      expect(valve().value, 7);
      expect(valve().isOwn, isTrue);

      shell.setValue(valve().element, null);
      expect(valve().value, 3);
    });

    test('that are not allowed are refused', () {
      shell.navigate('/plantings/editor/planting/vegetables');
      final result = shell.setValue(valve().element, 17);
      expect(result.isOk, isFalse);
      expect(shell.textOf(result.reason), 'This value is not allowed here.');
    });

    test('cannot be set where there is none', () {
      const valve = '$setup/waterValves/dripLine';
      shell.navigate(valve);

      // A button has no value, and a place is no element
      expect(shell.setValue(at('$valve/remove'), null).isOk, isFalse);
      expect(
        shell.setValue(at('/wateringPlans/frontYard'), null).isOk,
        isFalse,
      );
      expect(UiNode(at(valve)).values, isNotEmpty);
      expect(UiNode(at('/wateringPlans/frontYard')).values, isNotEmpty);
    });

    test('need somebody they belong to', () {
      // Nothing is chosen among the plantings yet
      final shift = at('/plantings/editor/area/watering/shift');
      final result = shell.setValue(shift, 20);
      expect(shell.textOf(result.reason), contains('Nothing is chosen'));
      expect(UiNode(at('/plantings/editor/planting')).values, isEmpty);
    });

    test('are stored the way their element gives them', () {
      final interval = at('$setup/days/interval');
      expect(shell.setValue(interval, 2.5).isOk, isFalse);
      expect(shell.setValue(interval, 4.0).isOk, isTrue);
      expect(UiValue(interval).value, isA<int>());

      final number = at('$setup/waterValves/dripLine/number');
      expect(shell.setValue(number, 5.0).isOk, isTrue);
      expect(UiValue(number).value, isA<int>());
    });

    test('of an input are shared by an app that is mounted twice', () {
      final inSettings = ShellReader.elementsOf(at('/settings/waterTaps'));
      final inDialog = ShellReader.elementsOf(
        at('$setup/waterValves/waterTaps'),
      );
      expect(inSettings, inDialog);
      expect(inSettings, hasLength(3));
    });
  });

  group('workflow', () {
    test('skips a step whose condition does not hold', () {
      shell.navigate('$setup/source');
      shell.setValue(at('$setup/source/source'), 'byHand');
      expect(steps(), hasLength(5));
      shell.run('workflow.next');
      expect(uri(), endsWith('/days'));
      expect(action('navRight'), 'flow.confirm');
    });

    test('leads on when the step the user is at is skipped', () {
      shell
        ..navigate('$setup/waterValves')
        ..setValue(at('$setup/source/source'), 'byHand');

      expect(uri(), isNot(endsWith('/water-valves')));
      expect(uri(), startsWith('/watering-plans/south-terrace/setup/'));
      expect(steps(), hasLength(5));
      expect(steps(), contains('current'));
    });

    test('blocks going on and says why', () {
      shell.navigate('$setup/name');
      shell.setValue(at('$setup/name/name'), '');
      return Future<void>.delayed(Duration.zero, () {
        final result = shell.run('workflow.next');
        expect(shell.textOf(result.reason), 'Enter a name first.');
        expect((slots()['navRight'] as Json)['isEnabled'], isFalse);
      });
    });

    test('shows done, problem, current and pending steps', () async {
      shell.navigate('$setup/name');
      shell.setValue(at('$setup/name/name'), '');
      shell.navigate('$setup/takeOver');
      shell.navigate('$setup/plantKind');
      await Future<void>.delayed(Duration.zero);
      expect(steps(), [
        'done',
        'current',
        'problem',
        'pending',
        'pending',
        'pending',
      ]);
    });

    test('cannot be finished while one of its steps is not complete', () async {
      shell
        ..navigate('$setup/name')
        ..setValue(at('$setup/name/name'), '');
      await Future<void>.delayed(Duration.zero);

      // Going on is refused, so the user jumps to the last step
      shell.navigate('$setup/days');
      final result = shell.run('flow.confirm');
      expect(shell.textOf(result.reason), 'Enter a name first.');
      expect(uri(), endsWith('/setup/days'));
    });

    test('leads back to the page it was started from', () {
      shell.navigate('$setup/takeOver');
      shell.run('workflow.leave');
      expect(uri(), '/watering-plans/south-terrace');
      shell.navigate('$setup/days');
      shell.run('flow.confirm');
      expect(uri(), '/watering-plans/south-terrace');
    });
  });

  group('child workflow', () {
    const step = '$setup/waterValves';
    int valves() => UiNode(at(step)).childrenOf(UiKind.dialog).length;

    void fillIn() {
      shell
        ..navigate(step)
        ..run('wateringPlans:startValve', place: at(step))
        ..setValue(at('$step/addValve/tap/tap'), 'wellPump')
        ..run('workflow.next')
        ..setValue(at('$step/addValve/number/number'), 10)
        ..run('workflow.next')
        ..setValue(at('$step/addValve/name/name'), 'Lawn');
    }

    test('adds what was entered when it is confirmed', () async {
      final before = valves();
      fillIn();
      await Future<void>.delayed(Duration.zero);
      expect(shell.run('flow.confirm').isOk, isTrue);
      expect(uri(), endsWith('/setup/water-valves'));
      expect(valves(), before + 1);
      final valve = at('$step/valve2');
      expect(UiNode(valve).label, 'Lawn');
      expect(valve.get<int>('./#values/valve/number'), 10);

      // Everything is one step in the history of the watering plan
      shell.undo();
      expect(valves(), before);
      expect(shell.canUndo, isFalse);
      shell.redo();
      expect(valves(), before + 1);
    });

    test('is prepared however the user gets there', () async {
      // By a link, without the button that starts it
      final before = valves();
      shell.navigate('$step/addValve/name');
      final plan = at('/wateringPlans/southTerrace');
      expect(UiNode(plan).values['draft'], isNotNull);

      shell.setValue(at('$step/addValve/name/name'), 'Lawn');
      await Future<void>.delayed(Duration.zero);
      expect(shell.run('flow.confirm').isOk, isTrue);
      expect(valves(), before + 1);
      expect(at('$step/valve2').get<String>('./#values/valve/tap'), 'houseTap');
    });

    test('offers its confirmation at the last step only', () {
      shell
        ..navigate(step)
        ..run('wateringPlans:startValve', place: at(step));
      final result = shell.run('flow.confirm');
      expect(shell.textOf(result.reason), 'This is not offered here.');
      expect(uri(), endsWith('/add-valve/tap'));
    });

    test('can start a child workflow of its own', () {
      final nested = ShellRuntime(const HostModule(_NestedModule()));
      final shell = nested.shell;
      Tree<Json> x(String place) => nested.tree.childByPath('$place/x');
      const outer = '/nested/page/outer/one';

      shell.navigate(outer);
      expect(
        (ShellReader(shell).slots['navRight'] as Json)['action'],
        'nested:special',
      );

      shell
        ..setValue(x(outer), 7)
        ..navigate('$outer/inner/a')
        ..setValue(x('$outer/inner/a'), 5);
      expect(UiValue(x(outer)).value, 5);

      // Each one takes back what was done in it, the inner one first
      shell.escape();
      expect('${shell.navigation.uri}', endsWith('/outer/one'));
      expect(UiValue(x(outer)).value, 7);

      shell.escape();
      expect('${shell.navigation.uri}', '/nested/page');
      expect(UiValue(x(outer)).value, 1);
      expect(shell.canUndo, isFalse);
      nested.dispose();
    });

    test('leaves nothing behind when it is cancelled', () {
      fillIn();
      shell
        ..run('workflow.back')
        ..run('workflow.back')
        ..run('flow.cancel');
      expect(uri(), endsWith('/setup/water-valves'));
      final plan = at('/wateringPlans/southTerrace');
      expect(UiNode(plan).values['draft'], isNull);
      expect(shell.canUndo, isFalse);
    });

    test('that is left otherwise keeps the changes as one step', () {
      const number = '$step/dripLine/number';
      shell
        ..navigate('$step/dripLine')
        ..setValue(at(number), 4)
        ..setValue(at(number), 5)
        ..navigate('/');
      expect(UiValue(at(number)).value, 5);
      shell
        ..navigate(step)
        ..undo();
      expect(UiValue(at(number)).value, 1);
    });
  });

  group('undo', () {
    test('is independent for each place', () {
      shell
        ..navigate('/plantings/editor?planting=vegetables&area=watering')
        ..setValue(at('/plantings/editor/area/watering/amount'), 10)
        ..navigate('$setup/plantKind')
        ..setValue(at('$setup/plantKind/kind'), 'trees')
        ..undo();
      expect(UiValue(at('$setup/plantKind/kind')).value, 'vegetables');
      expect(shell.canUndo, isFalse);

      shell.navigate('/plantings/editor');
      expect(shell.canUndo, isTrue);
      shell.undo();
      expect(
        at('/plantings/editor/planting/vegetables')
            .get<int>('#values/watering/amount'),
        80,
      );
    });

    test('belongs to the place the data are at', () {
      shell
        ..navigate('/plantings/editor?planting=vegetables&area=watering')
        ..run('openSettings')
        ..navigate('/settings/waterTaps');
      final pump = ShellReader.elementsOf(at('/settings/waterTaps')).last;
      expect(shell.setValue(pump, true).isOk, isTrue);

      // The taps keep no history, and the editor below is not concerned
      shell.escape();
      expect(uri(), startsWith('/plantings/editor?'));
      expect(shell.canUndo, isFalse);
      expect(UiValue(pump).value, isTrue);
    });

    test('takes back an edit that fails half way', () {
      shell.navigate('/plantings/editor?planting=vegetables&area=watering');
      final vegetables = at('/plantings/editor/planting/vegetables');

      expect(
        () => shell.edit(() {
          vegetables.set('./#values/watering/amount', 11);
          throw StateError('failed');
        }),
        throwsStateError,
      );
      expect(vegetables.get<int>('#values/watering/amount'), 80);
      expect(shell.canUndo, isFalse);
    });

    test('takes a gesture back as a whole', () {
      shell.navigate('/plantings/editor?planting=vegetables&area=watering');
      final amount = at('/plantings/editor/area/watering/amount');
      final gesture = Object();
      for (final value in [70, 60, 50]) {
        shell.setValue(amount, value, gesture: gesture);
      }
      shell.undo();
      expect(UiValue(amount).value, 80);
    });
  });

  group('escape()', () {
    test('leaves what lies on top, one after the other', () {
      const step = '$setup/waterValves';
      shell
        ..navigate(step)
        ..run('wateringPlans:startValve', place: at(step))
        ..run('workflow.next')
        ..run('openSettings')
        ..run('search');
      expect(shell.isSearching, isTrue);

      shell.escape();
      expect(shell.isSearching, isFalse);
      expect(uri(), contains('settings=menu'));

      shell.escape();
      expect(uri(), endsWith('/water-valves/add-valve/number'));

      // From any step, and without keeping what was entered
      shell.escape();
      expect(uri(), endsWith('/setup/water-valves'));
      expect(shell.canUndo, isFalse);

      shell.escape();
      expect(uri(), endsWith('/setup/water-valves'));
    });
  });

  group('order of plantings', () {
    test('is changed by actions, which say when they are not possible', () {
      final vegetables = at('/plantings/editor/planting/vegetables');
      List<String> keys() => [for (final e in vegetables.children) e.key];
      shell
        ..navigate('/plantings/editor/planting/vegetables/herbs')
        ..navigate('/plantings/editor/area/manage');
      final manage = at('/plantings/editor/area/manage');

      shell.run('plantings:moveUp', place: manage);
      expect(keys(), ['herbs', 'pumpkins', 'cherryTomatoes']);
      final result = shell.run('plantings:moveUp', place: manage);
      expect(result.isOk, isFalse);
      shell.undo();
      expect(keys(), ['pumpkins', 'herbs', 'cherryTomatoes']);
    });
  });

  group('prompt', () {
    test('has to be answered before something is destroyed', () {
      const valve = '$setup/waterValves/dripLine';
      shell.navigate(valve);
      final result = shell.run('wateringPlans:removeValve', place: at(valve));
      expect(result.isOk, isFalse);
      expect(ShellReader(shell).prompt?['question'], 'Remove this valve?');

      shell.run('prompt.no');
      expect(shell.prompt, isNull);
      expect(runtime.tree.childByPathOrNull(valve), isNotNull);

      shell
        ..run('wateringPlans:removeValve', place: at(valve))
        ..run('prompt.yes');
      expect(runtime.tree.childByPathOrNull(valve), isNull);
      expect(uri(), endsWith('/setup/water-valves'));
      shell.undo();
      expect(runtime.tree.childByPathOrNull(valve), isNotNull);
    });
  });

  group('actions', () {
    test('only run where they are offered', () {
      shell.navigate('/wateringPlans/southTerrace');
      final result = shell.run('plantings:removePlanting');
      expect(shell.textOf(result.reason), 'This is not offered here.');
      expect(shell.prompt, isNull);

      // A page that is not shown offers nothing either
      final manage = at('/plantings/editor/area/manage');
      expect(shell.run('plantings:moveUp', place: manage).isOk, isFalse);
    });

    test('wait while a question is asked', () {
      const valve = '$setup/waterValves/dripLine';
      shell
        ..navigate(valve)
        ..run('wateringPlans:removeValve', place: at(valve));

      final result = shell.run('flow.cancel');
      expect(shell.textOf(result.reason), startsWith('Waits for an answer'));
      expect(shell.prompt, isNotNull);
    });

    test('lose their question when the user goes somewhere else', () {
      const valve = '$setup/waterValves/dripLine';
      shell
        ..navigate(valve)
        ..run('wateringPlans:removeValve', place: at(valve))
        ..navigate('/');

      expect(shell.prompt, isNull);
      expect(shell.run('prompt.yes').isOk, isFalse);
      expect(runtime.tree.childByPathOrNull(valve), isNotNull);
    });
  });

  group('navigate(target)', () {
    test('moves nobody when the target does not exist', () {
      shell.navigate('/wateringPlans/southTerrace');
      final result = shell.navigate('/plantings/nope');
      expect(shell.textOf(result.reason), 'There is no such place.');
      expect(uri(), '/watering-plans/south-terrace');
    });
  });

  group('search', () {
    test('ends when another place rents it', () {
      shell
        ..navigate('/plantings')
        ..run('search');
      expect(shell.isSearching, isTrue);

      shell.run('nav.up');
      expect(uri(), '/');
      expect(shell.isSearching, isFalse);
    });
  });

  group('help', () {
    test('follows the element that is touched, then the one before', () {
      shell.navigate('/plantings/editor?planting=vegetables&area=water-supply');
      String help() => (slots()['help'] as Json)['label'] as String;
      final valve = at('/plantings/editor/area/waterSupply/valve');
      final tap = at('/plantings/editor/area/waterSupply/tap');

      expect(help(), 'Water Supply');
      shell.focus(tap);
      expect(help(), 'Tap');
      shell.hover(valve);
      expect(help(), 'Valve number');
      shell.hover(null);
      expect(help(), 'Tap');
      shell.run('nav.up');
      expect(help(), 'Overview');
    });
  });

  group('apps', () {
    test('run alone with the same places as in a host', () {
      final alone = ShellRuntime(const HostModule(WateringPlansModule()));
      alone.shell.navigate('$setup/waterValves/waterTaps');
      expect(
        '${alone.shell.navigation.uri}',
        '/watering-plans/south-terrace/setup/water-valves/water-taps',
      );
      expect(
        ShellReader.elementsOf(
          alone.tree.childByPath('$setup/waterValves/waterTaps'),
        ),
        hasLength(3),
      );
      alone.dispose();
    });

    test('that are created later get the apps in it, too', () {
      shell
        ..navigate('/wateringPlans')
        ..run('wateringPlans:addPlan');
      expect(uri(), '/watering-plans/plan1');
      shell.navigate('/wateringPlans/plan1/setup/waterValves/waterTaps');
      expect(slots()['title'], isNotEmpty);
      expect(
        ShellReader.elementsOf(
          at('/wateringPlans/plan1/setup/waterValves/waterTaps'),
        ),
        hasLength(3),
      );
    });
  });
}
