// @license
// Copyright (c) inlavigo
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:flutter/widgets.dart';
import 'package:gg_json/gg_json.dart';
import 'package:gg_tree/gg_tree.dart';

import '../search/tree_search.dart';
import '../shell/shell_texts.dart';
import '../ui_tree/ui_node.dart';
import 'controls.dart';
import 'shell_icons.dart';
import 'shell_scope.dart';
import 'shell_theme.dart';

// #############################################################################
/// The places and elements of the UI tree matching a text, in all languages of
/// the user. A ready-made tenant for the search.
class TreeSearchResults extends StatelessWidget {
  /// Constructor
  /// - [below] The part of the UI tree that is searched
  const TreeSearchResults({
    super.key,
    required this.below,
    required this.query,
  });

  /// The part of the UI tree that is searched
  final Tree<Json> below;

  /// The text to be found
  final String query;

  // ...........................................................................
  @override
  Widget build(BuildContext context) {
    final shell = context.runtime.shell;
    final hits = searchTree(below, query, shell.languages);

    if (hits.isEmpty) {
      return Center(
        child: Text(
          context.text(ShellText.nothingFound),
          style: ShellTexts.small,
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 12),
      child: ShellCard(
        children: [for (final hit in hits.take(30)) _buildHit(context, hit)],
      ),
    );
  }

  // ...........................................................................
  Widget _buildHit(BuildContext context, SearchHit hit) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: () => _open(context, hit),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.text(UiNode(hit.node).label),
                  style: ShellTexts.row,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  _pathOf(context, hit),
                  style: ShellTexts.small,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (_isForeign(context, hit))
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Text(
                '${hit.language}: ${hit.text}',
                style: ShellTexts.small.copyWith(color: ShellColors.accent),
              ),
            ),
          const ShellIcon('chevronRight', size: 14, color: ShellColors.muted),
        ],
      ),
    ),
  );

  // ...........................................................................
  /// Was it found in another language than the one that is shown?
  static bool _isForeign(BuildContext context, SearchHit hit) =>
      hit.language != null &&
      hit.rank < 2 &&
      hit.language != context.runtime.shell.languages.first;

  // ...........................................................................
  /// The places leading to what was found. Data are found at the place
  /// that shows them.
  static String _pathOf(BuildContext context, SearchHit hit) => [
    for (final place in [
      ...(hit.shownAt ?? hit.node).ancestors(startAtRoot: true),
      ?hit.shownAt,
    ])
      if (UiNode(place).label != null) context.text(UiNode(place).label),
  ].join(' › ');

  // ...........................................................................
  /// Opens the place. An element is shown with its help.
  static void _open(BuildContext context, SearchHit hit) {
    final shell = context.runtime.shell;
    shell
      ..isSearching = false
      ..navigate(hit.target.path);
    if (UiNode(hit.node).kind == UiKind.element) {
      shell.focus(hit.node);
    }
  }
}
