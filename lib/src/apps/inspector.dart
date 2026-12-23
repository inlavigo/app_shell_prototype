// @license
// Copyright (c) inlavigo
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:flutter/widgets.dart';
import 'package:gg_json/gg_json.dart';
import 'package:gg_shell/gg_shell.dart';
import 'package:gg_shell_core/gg_shell_core.dart';
import 'package:gg_shell_shadcn/gg_shell_shadcn.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:supply_chain/supply_chain.dart' show Node;

import 'watering_script.dart';

// #############################################################################
/// Makes visible what happens inside of the shell: the URI, the positions of
/// all regions, which place rents which slot, and what was done from outside.
///
/// It is a tool for developers and not a part of the shell. Like any code
/// outside, it only uses the nodes of the scope `shell`.
class Inspector extends StatefulWidget {
  /// Constructor
  const Inspector({super.key});

  @override
  State<Inspector> createState() => _InspectorState();
}

// #############################################################################
class _InspectorState extends State<Inspector> {
  bool _isRunning = false;
  String _message = '';

  // ...........................................................................
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          ShadButton.secondary(
            size: ShadButtonSize.sm,
            enabled: !_isRunning,
            onPressed: _runScript,
            child: const Text('Let a script create a watering plan'),
          ),
          if (_weatherStation != null)
            ShadButton.secondary(
              size: ShadButtonSize.sm,
              onPressed: _changeWeather,
              child: const Text('Weather station changes the water'),
            ),
          ShadButton.secondary(
            size: ShadButtonSize.sm,
            onPressed: _toggleAccess,
            child: Text(
              context.runtime.shell.access.isReadOnly
                  ? 'Outside: read only'
                  : 'Outside: may do everything',
            ),
          ),
          if (_message.isNotEmpty)
            Text(_message, style: context.shellTheme.small),
        ],
      ),
      const SizedBox(height: 14),
      ShellNodeBuilder<Object?>(
        path: 'navigation/uri',
        builder: (context, uri) => _Section('URI', {'': '$uri'}),
      ),
      ShellNodeBuilder<Object?>(
        path: 'navigation/positions',
        builder: (context, positions) =>
            _Section('Positions', positions! as Map<String, dynamic>),
      ),
      ShellNodeBuilder<Object?>(
        path: 'origins',
        builder: (context, origins) => _Section('Who rents what', {
          for (final slot in UiSlot.all) slot: (origins! as Json)[slot] ?? '–',
        }),
      ),
      ShellNodeBuilder<List<Json>>(
        path: 'log',
        builder: (context, log) => _Section('Commands from outside', {
          for (final entry in log.reversed.take(6))
            '${entry['id']}': [
              entry['target'] ?? entry['action'] ?? entry['element'],
              if (entry.containsKey('value')) '= ${entry['value']}',
              entry['isOk'] == true ? '✓' : '✗ ${entry['reason']}',
            ].join('  '),
        }),
      ),
    ],
  );

  // ...........................................................................
  Future<void> _runScript() async {
    final remote = ShellRemote(context.runtime.scope);
    setState(() {
      _isRunning = true;
      _message = '';
    });

    try {
      final valves = await WateringScript(
        remote,
        pause: const Duration(milliseconds: 350),
      ).run();
      _message = 'Done. Valves: ${valves.join(', ')}';
    } on StateError catch (error) {
      _message = error.message;
    } finally {
      remote.dispose();
      if (mounted) {
        setState(() => _isRunning = false);
      }
    }
  }

  // ...........................................................................
  /// A node of the app for plantings that stands for a weather station
  Node<Object?>? get _weatherStation => context.runtime.apps
      .where((e) => e.module.key == 'plantings')
      .firstOrNull
      ?.scope
      .node<Object?>('weatherStation');

  // ...........................................................................
  void _changeWeather() {
    final node = _weatherStation!;
    final current = (node.product as int?) ?? 80;
    node.product = (current + 25) % 100;
  }

  // ...........................................................................
  void _toggleAccess() => setState(() {
    final shell = context.runtime.shell;
    shell.access = ShellAccess(isReadOnly: !shell.access.isReadOnly);
  });
}

// #############################################################################
class _Section extends StatelessWidget {
  const _Section(this.title, this.entries);

  final String title;
  final Map<String, dynamic> entries;

  // ...........................................................................
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title.toUpperCase(), style: context.shellTheme.section),
        const SizedBox(height: 4),
        for (final MapEntry(:key, :value) in entries.entries)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (key.isNotEmpty)
                SizedBox(
                  width: 170,
                  child: Text(
                    key,
                    style: _styleOf(context)
                        .copyWith(color: context.shellTheme.colors.muted),
                  ),
                ),
              Expanded(child: Text('$value', style: _styleOf(context))),
            ],
          ),
      ],
    ),
  );

  static TextStyle _styleOf(BuildContext context) => TextStyle(
    fontFamily: 'packages/shadcn_ui/GeistMono',
    fontSize: 12,
    height: 1.5,
    color: context.shellTheme.colors.text,
  );
}
