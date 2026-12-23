// @license
// Copyright (c) inlavigo
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:gg_json/gg_json.dart';
import 'package:gg_shell_core/gg_shell_core.dart';

// #############################################################################
/// Creates a watering plan with a valve, the way an agent would do it.
///
/// It knows no widget and no path in advance. It reads what the screen offers,
/// looks for names, and acts on the paths it has found.
class WateringScript {
  /// Constructor
  /// - [remote] Controls the shell
  /// - [pause] Time to watch between two steps
  WateringScript(this.remote, {this.pause = Duration.zero});

  /// Controls the shell
  final ShellRemote remote;

  /// Time to watch between two steps
  final Duration pause;

  // ...........................................................................
  /// Runs the script and returns the names of the valves at the end
  Future<List<String>> run() async {
    await _do(remote.navigate('/'));
    await _open('Watering Plans');
    await _press('New watering plan');
    await _open('Set up the plan');

    await _set('Template', 'pots');
    await _next();
    await _set('Kind', 'flowers');
    await _next();

    // Without a name the shell refuses to go on and says why
    await _set('Name', '');
    final refused = await _try(remote.run(_right['action'] as String));
    if (refused['isOk'] == true) {
      throw StateError('The step was left without a name');
    }
    await _set('Name', 'Made by a script');
    await _next();

    await _set('Source', 'valves');
    await _next();

    // A child workflow lies over the step
    await _press('Add a valve');
    await _set('Tap', 'rainBarrel');
    await _next();
    await _set('Valve number', 5);
    await _next();
    await _set('Name', 'Flower Pots');
    await _next();

    final valves = [
      for (final target in _targets)
        if (!_isPartOfTheApp(target)) target['label'] as String,
    ];

    await _next();
    await _set('Every n-th day', 4);
    await _next();
    return valves;
  }

  // ######################
  // Look at the screen
  // ######################

  // ...........................................................................
  List<Json> get _places => (remote.screen['places'] as List).cast<Json>();

  List<Json> get _targets => [
    for (final place in _places) ...(place['leadsTo'] as List).cast<Json>(),
  ];

  List<Json> get _elements => [
    for (final place in _places) ...(place['elements'] as List).cast<Json>(),
  ];

  Json get _slots => remote.screen['slots'] as Json;

  Json get _right => _slots['navRight'] as Json;

  static bool _isPartOfTheApp(Json target) =>
      const {'Add a valve', 'Water taps'}.contains(target['label']);

  // ######################
  // Act
  // ######################

  // ...........................................................................
  Future<void> _open(String label) =>
      _do(remote.navigate(_find(_targets, label)['path'] as String));

  // ...........................................................................
  /// Presses a button of the toolbar or on the page
  Future<void> _press(String label) {
    final buttons = [
      ...(_slots['toolbar'] as List).cast<Json>(),
      ..._elements.where((e) => e.containsKey('action')),
    ];
    final button = _find(buttons, label);
    return _do(
      remote.run(button['action'] as String, place: button['place'] as String),
    );
  }

  // ...........................................................................
  Future<void> _set(String label, Object value) =>
      _do(remote.setValue(_find(_elements, label)['path'] as String, value));

  // ...........................................................................
  /// Goes on with the corner button, whatever it does right now
  Future<void> _next() => _do(remote.run(_right['action'] as String));

  // ...........................................................................
  Future<void> _do(Future<Json> command) async {
    final answer = await _try(command);
    if (answer['isOk'] != true) {
      throw StateError('Refused: $answer');
    }
  }

  // ...........................................................................
  Future<Json> _try(Future<Json> command) async {
    final answer = await command;
    await remote.waitUntilSettled();
    if (pause > Duration.zero) {
      await Future<void>.delayed(pause);
    }
    return answer;
  }

  // ...........................................................................
  static Json _find(List<Json> entries, String label) => entries.firstWhere(
    (e) => e['label'] == label,
    orElse: () => throw StateError(
      'Nothing on the screen is called "$label". There is: '
      '${entries.map((e) => e['label']).join(', ')}',
    ),
  );
}
