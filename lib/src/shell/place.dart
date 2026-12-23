// @license
// Copyright (c) inlavigo
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:gg_json/gg_json.dart';
import 'package:gg_tree/gg_tree.dart';

import '../ui_tree/ui_node.dart';
import '../ui_tree/ui_rules.dart';

// #############################################################################
/// A node that takes part in deciding what the shell shows: an active place
/// or one of the nodes above it.
class Place {
  /// Constructor
  const Place({
    required this.node,
    required this.active,
    this.facts = const {},
  });

  /// The node itself
  final Tree<Json> node;

  /// The active place of the region the node belongs to
  final Tree<Json> active;

  /// What the node alone does not know
  final Set<UiFact> facts;

  @override
  String toString() => node.path;
}

// #############################################################################
/// Moves the user within the UI tree. The shell knows no router.
abstract interface class ShellNavigation {
  /// All nodes that decide what the shell shows, the most specific first
  List<Place> get places;

  /// The active place of every region by the name of the region
  Map<String, String> get positions;

  /// The position of all regions as a deep link
  Uri get uri;

  /// Opens a deep link. Returns false if a part of it does not exist.
  bool openUri(Uri uri);

  /// Opens a node of the UI tree
  void open(Tree<Json> node);

  /// Closes the region [node] lies in
  void close(Tree<Json> node);

  /// The page the user gets to when going up from [node]
  Tree<Json>? above(Tree<Json> node);
}

// #############################################################################
/// Reads places from a list of places
extension PlaceList on List<Place> {
  /// The first place of a certain kind
  Place? firstOf(UiKind kind) =>
      where((e) => UiNode(e.node).kind == kind).firstOrNull;

  /// The modal places, the topmost first
  Iterable<Place> get modal => where((e) => UiNode(e.node).isModal);
}
