// @license
// Copyright (c) inlavigo
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:flutter/widgets.dart';
import 'package:gg_json/gg_json.dart';
import 'package:gg_router/gg_router.dart';
import 'package:gg_tree/gg_tree.dart';

import '../shell/shell_reader.dart';
import '../ui_tree/ui_node.dart';
import 'controls.dart';
import 'help_target.dart';
import 'shell_icons.dart';
import 'shell_scope.dart';
import 'shell_theme.dart';

// #############################################################################
/// Shows a place: with the widget its app has for it, else with a list of its
/// elements.
class PlacePage extends StatelessWidget {
  /// Constructor
  const PlacePage(this.place, {super.key});

  /// The place
  final Tree<Json> place;

  // ...........................................................................
  @override
  Widget build(BuildContext context) {
    final view = context.runtime.views[UiNode(place).view];
    return ColoredBox(
      color: ShellColors.background,
      child: view?.call(context, place) ?? ElementPage(place),
    );
  }
}

// #############################################################################
/// The question of a place and its elements, in the middle of the page
class ElementPage extends StatelessWidget {
  /// Constructor
  /// - [below] Shown below the elements
  const ElementPage(this.place, {super.key, this.below = const []});

  /// The place
  final Tree<Json> place;

  /// Shown below the elements
  final List<Widget> below;

  // ...........................................................................
  @override
  Widget build(BuildContext context) {
    final question = place.data['question'];
    final hasElements = ShellReader.elementsOf(place).isNotEmpty;

    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: (constraints.maxHeight - 28).clamp(0, double.infinity),
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (question != null) ...[
                    Text(context.text(question), style: ShellTexts.question),
                    const SizedBox(height: 12),
                  ],
                  if (hasElements) ElementList(place: place),
                  for (final widget in below) ...[
                    const SizedBox(height: 10),
                    widget,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// #############################################################################
/// Opens a place. Looks and texts come from the UI tree.
class PlaceTile extends StatelessWidget {
  /// Constructor
  /// - [place] The place that is opened
  /// - [isRow] Is the tile a row on a card?
  /// - [summary] Replaces the summary of the place
  const PlaceTile(this.place, {super.key, this.isRow = false, this.summary});

  /// The place that is opened
  final Tree<Json> place;

  /// Is the tile a row on a card?
  final bool isRow;

  /// Replaces the summary of the place
  final String? summary;

  // ...........................................................................
  @override
  Widget build(BuildContext context) {
    final tile = (place.data['tile'] as Json?) ?? const {};
    final text = summary ?? context.text(tile['summary']);

    return HelpTarget(
      node: place,
      child: Semantics(
        button: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => context.runtime.shell.navigate(place.path),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: isRow
                ? null
                : BoxDecoration(
                    color: ShellColors.card,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: ShellColors.border),
                  ),
            child: Row(
              children: [
                if (tile['icon'] case final String icon) ...[
                  ShellIcon(icon, color: colorOf(tile['color'])),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TreeBuilder<Object?>(
                        read: () => UiNode(place).label,
                        builder: (context, label) => Text(
                          context.text(label),
                          style: ShellTexts.row.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (text.isNotEmpty)
                        Text(
                          text,
                          style: ShellTexts.small,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
                const ShellIcon(
                  'chevronRight',
                  size: 16,
                  color: ShellColors.muted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// #############################################################################
/// Tiles in two columns filling the available space
class TileGrid extends StatelessWidget {
  /// Constructor
  /// - [rows] The number of rows that fit without scrolling
  const TileGrid({super.key, required this.tiles, this.rows = 4});

  /// The tiles
  final List<Widget> tiles;

  /// The number of rows that fit without scrolling
  final int rows;

  // ...........................................................................
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      const gap = 6.0;
      final height = (constraints.maxHeight - gap * (rows - 1)) / rows;
      return GridView.count(
        padding: EdgeInsets.zero,
        crossAxisCount: 2,
        mainAxisSpacing: gap,
        crossAxisSpacing: gap,
        childAspectRatio:
            (constraints.maxWidth - gap) / 2 / height.clamp(52, 120),
        children: tiles,
      );
    },
  );
}

// #############################################################################
/// Shows the pages of a region hanging on the place this widget belongs to
class RegionOutlet extends StatelessWidget {
  /// Constructor
  /// - [region] The key of the region
  const RegionOutlet(this.region, {super.key});

  /// The key of the region
  final String region;

  // ...........................................................................
  @override
  Widget build(BuildContext context) {
    final node = GgRouter.of(context).node.regions
        .firstWhere((e) => e.tree.key == region);
    return ShellOutlet(node: node);
  }
}

// #############################################################################
/// Shows the pages of a region with the transitions of the shell
class ShellOutlet extends StatelessWidget {
  /// Constructor
  const ShellOutlet({super.key, required this.node});

  /// The root node of the region
  final GgRouteTreeNode node;

  // ...........................................................................
  @override
  Widget build(BuildContext context) {
    final activity = context.runtime.activity;
    return GgRouteOutlet(
      node: node,
      builder: (context, node) => PlacePage(node.tree),
      layerTransition: _slideLayer,
      onMovingChange: (isMoving) => activity.setMoving(node, isMoving),
    );
  }

  // ...........................................................................
  /// A child workflow or an overlay says itself where it comes from
  static Widget _slideLayer(
    BuildContext context,
    GgRouteTransition transition,
    Widget child,
  ) => UiNode(transition.node.tree).comesFromTop
      ? GgRouteOutlet.slideFromTop(context, transition, child)
      : GgRouteOutlet.slideFromBottom(context, transition, child);
}
