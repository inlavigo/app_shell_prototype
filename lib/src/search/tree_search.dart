// @license
// Copyright (c) inlavigo
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:gg_json/gg_json.dart';
import 'package:gg_tree/gg_tree.dart';

import '../ui_tree/ui_node.dart';
import '../ui_tree/ui_text.dart';
import '../ui_tree/ui_value.dart';

// #############################################################################
/// A place or element that was found
class SearchHit {
  /// Constructor
  const SearchHit({
    required this.node,
    required this.text,
    required this.language,
    required this.rank,
    this.shownAt,
  });

  /// The node that was found
  final Tree<Json> node;

  /// The place that shows the node, if it is not a part of that place
  /// itself: data of an app are shown by the places that list them.
  final Tree<Json>? shownAt;

  /// Where the user has to go to see what was found
  Tree<Json> get target => shownAt ?? node;

  /// The text the search has matched
  final String text;

  /// The language of that text. Null for names that have none.
  final String? language;

  /// How well it matches. Smaller is better.
  final int rank;
}

// .............................................................................
/// Finds places and elements by their texts in all [languages] of the user.
///
/// - [below] The part of the UI tree that is searched
/// - A name is better than a keyword, and a keyword is better than a help
///   text. At the beginning is better than in the middle.
List<SearchHit> searchTree(
  Tree<Json> below,
  String query,
  List<String> languages,
) {
  final needle = query.trim().toLowerCase();
  if (needle.isEmpty) {
    return const [];
  }

  final hits = <SearchHit>[];
  below.visit(
    (node) {
      hits.addAll([
        ?_hitOf(node, needle, languages),
        // Data are found at the places that show them
        for (final element in elementsOf(
          node,
        ).where((e) => !identical(e.parent, node)))
          ?_hitOf(element, needle, languages, shownAt: node),
      ]);
    },
    where: (node) => UiNode(node).kind != UiKind.region,
    // Data are no places, and a step that is left out cannot be opened
    stopBefore: (node) =>
        UiNode(node).kind == UiKind.data || UiNode(node).isHidden,
  );

  // The sort must be stable, so that equal hits stay in the order of the tree
  final indexed = hits.indexed.toList()
    ..sort((a, b) {
      final byRank = a.$2.rank.compareTo(b.$2.rank);
      return byRank != 0 ? byRank : a.$1.compareTo(b.$1);
    });
  return [for (final (_, hit) in indexed) hit];
}

// .............................................................................
SearchHit? _hitOf(
  Tree<Json> node,
  String needle,
  List<String> languages, {
  Tree<Json>? shownAt,
}) {
  final fields = [
    (node.data[UiKey.label], 0),
    (node.data[UiKey.keywords], 2),
    (node.data[UiKey.help], 4),
  ];

  SearchHit? best;
  for (final (value, rank) in fields) {
    for (final (language, text) in _textsOf(value, languages)) {
      final position = text.toLowerCase().indexOf(needle);
      final total = position == 0 ? rank : rank + 1;
      if (position >= 0 && (best == null || total < best.rank)) {
        best = SearchHit(
          node: node,
          text: text,
          language: language,
          rank: total,
          shownAt: shownAt,
        );
      }
    }
  }
  return best;
}

// .............................................................................
Iterable<(String?, String)> _textsOf(
  Object? value,
  List<String> languages,
) sync* {
  if (value is String) {
    yield (null, value);
  } else if (value is Map) {
    for (final language in {...languages, fallbackLanguage}) {
      final text = value[language];
      if (text is String) {
        yield (language, text);
      }
    }
  }
}
