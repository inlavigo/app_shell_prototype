// @license
// Copyright (c) inlavigo
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:flutter/widgets.dart';
import 'package:gg_json/gg_json.dart';
import 'package:gg_tree/gg_tree.dart';

import '../../ui_tree/ui.dart';
import '../../ui_tree/ui_node.dart';
import '../../ui_tree/ui_text.dart';
import '../../widgets/controls.dart';
import '../../widgets/filtered_tiles.dart';
import '../../widgets/live_rent.dart';
import '../../widgets/place_page.dart';
import '../../widgets/shell_scope.dart';
import '../../widgets/shell_theme.dart';
import 'watering_plan.dart';

// #############################################################################
/// All watering plans
class WateringPlansView extends StatelessWidget {
  /// Constructor
  const WateringPlansView(this.place, {super.key});

  /// The place
  final Tree<Json> place;

  // ...........................................................................
  @override
  Widget build(BuildContext context) => FilteredTiles(
    title: UiNode(place).textNamed('list'),
    places: () => UiNode(place).childrenOf(UiKind.page),
    summaryOf: (plan) => fillText(
      context.text(UiNode(place).textNamed('visited')),
      (_) => '${WateringPlan.doneStepsOf(plan)}',
    ),
  );
}

// #############################################################################
/// The two parts of the work on a watering plan
class WateringPlanView extends StatelessWidget {
  /// Constructor
  const WateringPlanView(this.place, {super.key});

  /// The place
  final Tree<Json> place;

  // ...........................................................................
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 14),
    child: TileGrid(
      tiles: [for (final part in place.children) PlaceTile(part)],
    ),
  );
}

// #############################################################################
/// The valves. Each one opens its settings.
class ValvesView extends StatelessWidget {
  /// Constructor
  const ValvesView(this.place, {super.key});

  /// The place
  final Tree<Json> place;

  // ...........................................................................
  @override
  Widget build(BuildContext context) {
    final plan = place.parent!.parent!;
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: TreeBuilder<String>(
            read: () =>
                WateringPlan.valvesOf(plan)
                    .map((e) => '${e.key}${UiNode(e).values}')
                    .join(),
            builder: (context, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  context.text(place.data['question']),
                  style: ShellTexts.question,
                ),
                const SizedBox(height: 12),
                ShellCard(
                  children: [
                    for (final valve in WateringPlan.valvesOf(plan))
                      PlaceTile(
                        valve,
                        key: ValueKey(valve),
                        isRow: true,
                        summary: _summaryOf(context, valve),
                      ),
                    for (final element in UiNode(
                      place,
                    ).childrenOf(UiKind.element))
                      ElementControl(element, key: ValueKey(element)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ...........................................................................
  String _summaryOf(BuildContext context, Tree<Json> valve) {
    final values = UiNode(valve).values;
    final isOn = values['isEnabled'] == true;
    return fillText(
      context.text(UiNode(place).textNamed(isOn ? 'on' : 'off')),
      (_) => '${(values['valve'] as Json)['number']}',
    );
  }
}

// #############################################################################
/// Tries a watering plan. While the water runs, the view rents the right
/// button to stop it.
class TestRunView extends StatelessWidget {
  /// Constructor
  const TestRunView(this.place, {super.key});

  /// The place
  final Tree<Json> place;

  // ...........................................................................
  @override
  Widget build(BuildContext context) {
    final stop = context.runtime.appOf(place).id('stopTest');

    return TreeBuilder<bool>(
      read: () => UiNode(place).live['isRunning'] == true,
      builder: (context, isRunning) => LiveRent(
        rents: isRunning ? rent(navRight: stop) : null,
        child: ElementPage(
          place,
          below: [
            if (isRunning)
              Text(
                context.text(UiNode(place).textNamed('running')),
                textAlign: TextAlign.center,
                style: ShellTexts.row.copyWith(color: ShellColors.danger),
              ),
          ],
        ),
      ),
    );
  }
}
