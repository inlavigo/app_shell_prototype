// @license
// Copyright (c) inlavigo
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:gg_json/gg_json.dart';
import 'package:gg_tree/gg_tree.dart';

import '../../ui_tree/ui_node.dart';
import '../../ui_tree/ui_value.dart';
import '../../widgets/filtered_tiles.dart';
import '../../widgets/controls.dart';
import '../../widgets/place_page.dart';
import '../../widgets/shell_icons.dart';
import '../../widgets/shell_scope.dart';
import '../../widgets/shell_theme.dart';

// #############################################################################
/// All plantings. The search of the shell filters them.
class PlantingLibraryView extends StatelessWidget {
  /// Constructor
  const PlantingLibraryView(this.place, {super.key});

  /// The place
  final Tree<Json> place;

  // ...........................................................................
  @override
  Widget build(BuildContext context) => FilteredTiles(
    title: UiNode(place).textNamed('list'),
    places: () => place.childByPath('editor/planting').children,
    summaryOf: (planting) =>
        UiNode(planting).values['collection'] as String? ?? '',
  );
}

// #############################################################################
/// The planting tree at the left, the area being edited at the right
class PlantingEditorView extends StatelessWidget {
  /// Constructor
  const PlantingEditorView(this.place, {super.key});

  /// The place
  final Tree<Json> place;

  // ...........................................................................
  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SizedBox(width: 256, child: _PlantingTree(place)),
      Container(
        width: 1,
        margin: const EdgeInsets.symmetric(vertical: 10),
        color: ShellColors.line,
      ),
      const Expanded(child: RegionOutlet('area')),
    ],
  );
}

// #############################################################################
/// The tree of the chosen planting. Choosing another one does not change what is
/// shown at the right, only whose values are shown there.
class _PlantingTree extends StatelessWidget {
  const _PlantingTree(this.place);

  final Tree<Json> place;

  // ...........................................................................
  @override
  Widget build(BuildContext context) => TreeBuilder<int>(
    read: () => Object.hash(activeNodeOf(_region), Object.hashAll(_plantings)),
    builder: (context, _) {
      final active = activeNodeOf(_region);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 8, 8, 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    context.text(UiNode(_region).label).toUpperCase(),
                    style: ShellTexts.section,
                  ),
                ),
                ElementButton(place.childByPath('add')),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(right: 6),
              children: [
                for (final planting in _plantings)
                  _PlantingRow(
                    planting: planting,
                    isActive: identical(planting, active),
                  ),
              ],
            ),
          ),
        ],
      );
    },
  );

  // ...........................................................................
  Tree<Json> get _region => place.childByPath('planting');

  // ...........................................................................
  /// The outermost planting with all plantings below it
  Iterable<Tree<Json>> get _plantings {
    final active = activeNodeOf(_region);
    final outermost = active
        .ancestors(includeSelf: true)
        .where((e) => identical(e.parent, _region))
        .firstOrNull;
    return outermost?.lsNodes() ?? const [];
  }
}

// #############################################################################
class _PlantingRow extends StatelessWidget {
  const _PlantingRow({required this.planting, required this.isActive});

  final Tree<Json> planting;
  final bool isActive;

  // ...........................................................................
  @override
  Widget build(BuildContext context) {
    final tile = planting.data['tile'] as Json;
    final depth = planting
        .ancestors()
        .takeWhile((e) => UiNode(e).kind == UiKind.item)
        .length;

    return Semantics(
      button: true,
      selected: isActive,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => context.runtime.shell.navigate(planting.path),
        child: Container(
          height: 29,
          padding: EdgeInsets.only(left: 10.0 + depth * 16, right: 8),
          decoration: BoxDecoration(
            color: isActive ? ShellColors.raised : null,
            borderRadius: BorderRadius.circular(7),
          ),
          child: Row(
            children: [
              ShellIcon(
                tile['icon'] as String,
                size: 16,
                color: colorOf(tile['color']),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  context.text(UiNode(planting).label),
                  style: ShellTexts.row,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// #############################################################################
/// A tile for each area. The areas are read from the UI tree.
class AreaOverview extends StatelessWidget {
  /// Constructor
  const AreaOverview(this.place, {super.key});

  /// The place
  final Tree<Json> place;

  // ...........................................................................
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 10, 0, 10),
    child: TileGrid(
      tiles: [
        for (final area in place.parent!.children)
          if (!identical(area, place)) PlaceTile(area),
      ],
    ),
  );
}

// #############################################################################
/// How much water the planting gets, with a meter for the moisture.
///
/// The moisture only flows. It is neither in the UI tree nor in the state of the
/// app, it comes and goes with this widget.
class WateringArea extends StatelessWidget {
  /// Constructor
  const WateringArea(this.place, {super.key});

  /// The place
  final Tree<Json> place;

  // ...........................................................................
  @override
  Widget build(BuildContext context) =>
      ElementPage(place, below: const [_MoistureMeter()]);
}

// #############################################################################
class _MoistureMeter extends StatefulWidget {
  const _MoistureMeter();

  @override
  State<_MoistureMeter> createState() => _MoistureMeterState();
}

class _MoistureMeterState extends State<_MoistureMeter> {
  final _moisture = ValueNotifier(0.4);
  late final Timer _sensor;
  int _time = 0;

  // ...........................................................................
  @override
  void initState() {
    super.initState();
    // Stands for a sensor in the ground
    _sensor = Timer.periodic(const Duration(milliseconds: 80), (_) {
      _time++;
      _moisture.value =
          0.35 + 0.5 * ((_time * 37 % 100) / 100) * (_time % 3 + 1) / 3;
    });
  }

  // ...........................................................................
  @override
  void dispose() {
    _sensor.cancel();
    _moisture.dispose();
    super.dispose();
  }

  // ...........................................................................
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(3),
    child: Container(
      height: 6,
      color: ShellColors.raised,
      alignment: Alignment.centerLeft,
      child: ValueListenableBuilder(
        valueListenable: _moisture,
        builder: (context, moisture, _) => FractionallySizedBox(
          widthFactor: moisture,
          heightFactor: 1,
          child: const ColoredBox(color: ShellColors.done),
        ),
      ),
    ),
  );
}
