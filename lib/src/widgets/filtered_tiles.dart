// @license
// Copyright (c) inlavigo
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:flutter/widgets.dart';
import 'package:gg_json/gg_json.dart';
import 'package:gg_tree/gg_tree.dart';

import '../ui_tree/ui_node.dart';
import 'place_page.dart';
import 'shell_scope.dart';
import 'shell_theme.dart';

// #############################################################################
/// Tiles filtered by what is typed into the search field of the shell
class FilteredTiles extends StatelessWidget {
  /// Constructor
  const FilteredTiles({
    super.key,
    required this.title,
    required this.places,
    this.summaryOf,
  });

  /// The title above the tiles. It comes from the UI tree.
  final Object? title;

  /// All places there are
  final Iterable<Tree<Json>> Function() places;

  /// What is shown below the name of a place
  final String Function(Tree<Json> place)? summaryOf;

  // ...........................................................................
  @override
  Widget build(BuildContext context) {
    final query = context.runtime.query;
    return StreamBuilder<String>(
      stream: query.stream,
      builder: (context, _) => TreeBuilder<int>(
        read: () => Object.hashAll(places()),
        builder: (context, _) {
          final needle = query.value.trim().toLowerCase();
          final found = places().where(
            (e) => context.text(UiNode(e).label).toLowerCase().contains(needle),
          );

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 14, bottom: 8),
                child: Text(
                  context.text(title).toUpperCase(),
                  style: ShellTexts.section,
                ),
              ),
              Expanded(
                child: TileGrid(
                  tiles: [
                    for (final place in found)
                      PlaceTile(
                        place,
                        key: ValueKey(place),
                        summary: summaryOf?.call(place),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
