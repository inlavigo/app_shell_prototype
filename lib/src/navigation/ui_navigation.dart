// @license
// Copyright (c) inlavigo
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:gg_json/gg_json.dart';
import 'package:gg_router/gg_router.dart';
import 'package:gg_tree/gg_tree.dart';

import '../shell/place.dart';
import '../ui_tree/ui_node.dart';
import '../ui_tree/ui_rules.dart';
import '../workflow/flow.dart';

// .............................................................................
/// Tells the router how to read the UI tree
final uiRouteScheme = GgRouteScheme(
  roleOf: (node) => switch (UiNode(node).kind) {
    UiKind.region => GgRouteRole.region,
    UiKind.element || UiKind.data => GgRouteRole.none,
    UiKind.step => isStepVisible(node) ? GgRouteRole.route : GgRouteRole.none,
    _ => GgRouteRole.route,
  },
  segmentOf: (node) => GgRouteScheme.kebabCase(node.key),
  isPage: hasPage,
  isLayer: (node) => UiNode(node).isModal || UiNode(node).isOverlay,
  addsHistoryEntry: (region) => region.data['keepsHistory'] != false,
);

// .............................................................................
/// Does a place show something itself?
bool hasPage(Tree<Json> node) => switch (UiNode(node).kind) {
  UiKind.app => UiNode(node).view != null,
  UiKind.page || UiKind.step || UiKind.dialog || UiKind.item => true,
  _ => false,
};

// #############################################################################
/// Moves the user within the UI tree with the help of the router
class UiNavigation implements ShellNavigation {
  /// Constructor
  /// - [root] The root node of the router for the UI tree
  UiNavigation(this.root) {
    root.errorHandler = _errors.add;
  }

  /// The root node of the router
  final GgRouteTreeNode root;

  // ...........................................................................
  @override
  List<Place> get places {
    final overlays = <GgRouteTreeNode>[];
    final base = _placesOf(root, overlays);

    // An overlay may contain regions, and even overlays, of its own
    final covering = <Place>[];
    while (overlays.isNotEmpty) {
      covering.insertAll(0, _placesOf(overlays.removeAt(0), overlays));
    }
    return [...covering, ...base];
  }

  // ...........................................................................
  @override
  Map<String, String> get positions => {
    for (final region in root.activeRegions)
      region.isRegion ? region.regionName : 'main': _activeOf(region).tree.path,
  };

  // ...........................................................................
  @override
  Uri get uri => root.uri;

  // ...........................................................................
  @override
  bool openUri(Uri uri) {
    final before = root.uri;
    _errors.clear();
    root.navigateToUri(uri);
    if (_errors.isEmpty) {
      return true;
    }

    // A link that leads nowhere must not take the user half the way
    root.navigateToUri(before);
    _errors.clear();
    return false;
  }

  // ...........................................................................
  @override
  void open(Tree<Json> node) {
    root.navigateToTree(node);

    // Who opens a place wants to see it. So no overlay may cover it.
    final path = UiNode(node).upwards.toList();
    for (final region in root.activeRegions) {
      if (UiNode(region.tree).isOverlay && !path.contains(region.tree)) {
        region.close();
      }
    }
  }

  // ...........................................................................
  @override
  void close(Tree<Json> node) {
    final region = UiNode(node).upwards
        .where((e) => UiNode(e).kind == UiKind.region)
        .firstOrNull;
    for (final active in root.activeRegions) {
      if (identical(active.tree, region)) {
        active.close();
      }
    }
  }

  // ...........................................................................
  @override
  Tree<Json>? above(Tree<Json> node) {
    for (final parent in node.ancestors()) {
      if (hasPage(parent)) {
        return parent;
      }
      if (UiNode(parent).kind == UiKind.region) {
        // The first page of a region is the start of it
        final start = parent.children.where(hasPage).firstOrNull;
        return identical(start, node) ? null : start;
      }
    }
    return null;
  }

  // ######################
  // Private
  // ######################

  final List<GgRouteTreeNodeError> _errors = [];

  // ...........................................................................
  static GgRouteTreeNode _activeOf(GgRouteTreeNode region) =>
      region.stagedDescendants.lastOrNull ?? region;

  // ...........................................................................
  /// The places of a region, from the active one up to its root. The regions
  /// hanging on a place are more specific than the place itself. Overlays
  /// cover everything, so they are handed back separately.
  List<Place> _placesOf(
    GgRouteTreeNode region,
    List<GgRouteTreeNode> overlays,
  ) {
    final active = _activeOf(region).tree;
    final result = <Place>[];

    for (final node in [region, ...region.stagedDescendants].reversed) {
      final open = node.regions.where((e) => e.stagedChild != null).toList();
      overlays.addAll(open.where((e) => UiNode(e.tree).isOverlay));

      final beside = open.where((e) => !UiNode(e.tree).isOverlay).toList();
      for (final region in _byPriority(beside)) {
        result.addAll(_placesOf(region, overlays));
      }

      result.add(
        Place(node: node.tree, active: active, facts: _factsOf(node.tree)),
      );
    }
    return result;
  }

  // ...........................................................................
  /// Sorts regions by priority. Equal ones stay in the order of the tree.
  static List<GgRouteTreeNode> _byPriority(List<GgRouteTreeNode> regions) {
    int priorityOf(GgRouteTreeNode node) => UiNode(node.tree).priority;
    final indexed = regions.indexed.toList()
      ..sort((a, b) {
        final byPriority = priorityOf(b.$2).compareTo(priorityOf(a.$2));
        return byPriority != 0 ? byPriority : a.$1.compareTo(b.$1);
      });
    return [for (final (_, region) in indexed) region];
  }

  // ...........................................................................
  Set<UiFact> _factsOf(Tree<Json> node) {
    final kind = UiNode(node).kind;

    if (kind == UiKind.workflow) {
      final flow = Flow(node);
      return {
        if (flow.isAtFirst) UiFact.isAtFirst,
        if (flow.isAtLast) UiFact.isAtLast,
        if (flow.steps.length > 1) UiFact.hasSteps,
      };
    }

    final parent = node.parent;
    final hasAbove = above(node) != null;
    return {
      if (hasAbove) UiFact.hasAbove,
      if (!hasAbove && parent != null && UiNode(parent).isOverlay)
        UiFact.isOverlayStart,
    };
  }
}
