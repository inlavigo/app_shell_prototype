// @license
// Copyright (c) inlavigo
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:gg_json/gg_json.dart';
import 'package:gg_tree/gg_tree.dart';

import 'ui_node.dart';
import 'ui_text.dart';
import 'ui_value.dart';

// #############################################################################
/// Finds mistakes in a UI tree. Run it in a test of every app.
class UiCheck {
  /// Constructor
  /// - [tree] The UI tree with all apps
  /// - [actions] The ids of all actions
  /// - [languages] The languages the texts should have. By default the ones
  ///   the tree names at its root.
  UiCheck(this.tree, {this.actions = const {}, List<String>? languages})
    : languages =
          languages ??
          (tree.data['languages'] as List?)?.cast<String>() ??
          const [fallbackLanguage];

  /// The UI tree with all apps
  final Tree<Json> tree;

  /// The ids of all actions
  final Set<String> actions;

  /// The languages the texts should have
  final List<String> languages;

  // ...........................................................................
  /// What has to be corrected
  List<String> get errors => [
    for (final node in tree.lsNodes()) ...[
      ..._checkKind(node),
      ..._checkTexts(node),
      ..._checkValue(node),
      ..._checkActions(node),
    ],
    ..._checkRegions(),
  ];

  // ...........................................................................
  /// Texts that are missing in one of the [languages]. The app works without
  /// them, another language is shown.
  List<String> get missingTranslations => [
    for (final node in tree.lsNodes())
      for (final (path, text) in _textsOf(node))
        for (final language in languages)
          if (!text.containsKey(language)) '${node.path}#$path: $language',
  ];

  // ######################
  // Private
  // ######################

  // ...........................................................................
  Iterable<String> _checkKind(Tree<Json> node) sync* {
    if (UiKind.values.asNameMap()[node.data[UiKey.kind]] == null) {
      yield '${node.path}: the kind "${node.data[UiKey.kind]}" is unknown';
    }

    final needsLabel = !const {UiKind.data}.contains(UiNode(node).kind);
    if (needsLabel && UiNode(node).label == null) {
      yield '${node.path}: has no label';
    }
  }

  // ...........................................................................
  Iterable<String> _checkTexts(Tree<Json> node) sync* {
    for (final (path, text) in _textsOf(node)) {
      if (!text.containsKey(fallbackLanguage)) {
        yield '${node.path}#$path: has no English text';
      }
    }
  }

  // ...........................................................................
  Iterable<String> _checkValue(Tree<Json> node) sync* {
    final needsValue = const {
      'toggle',
      'choice',
      'number',
      'text',
    }.contains(node.data['control']);
    if (needsValue && !UiValue(node).canHaveOwner) {
      yield '${node.path}: nobody owns the value "${node.data['value']}"';
    }
  }

  // ...........................................................................
  Iterable<String> _checkActions(Tree<Json> node) sync* {
    final data = node.data;
    final ids = [
      data['action'],
      data['onConfirm'],
      for (final slot in [UiSlot.navLeft, UiSlot.navRight])
        if (data[slot] case {'action': final Object id}) id,
      for (final slot in [UiSlot.toolbar, UiSlot.toolbarGlobal])
        ...(data[slot] as List?) ?? const [],
    ];
    for (final id in ids.nonNulls) {
      if (!actions.contains(id)) {
        yield '${node.path}: there is no action "$id"';
      }
    }
  }

  // ...........................................................................
  /// The name of a region is a part of the URI. So two regions that can be
  /// open at the same time must not have the same one.
  Iterable<String> _checkRegions() sync* {
    final regions = tree
        .lsNodesWhere((e) => UiNode(e).kind == UiKind.region)
        .toList();

    for (final (index, a) in regions.indexed) {
      for (final b in regions.skip(index + 1)) {
        if (a.key == b.key && !_excludeEachOther(a, b)) {
          yield '${a.path} and ${b.path} have the same name';
        }
      }
    }
  }

  // ...........................................................................
  /// Two regions are never open together when their paths part at places that
  /// are alternatives to each other
  static bool _excludeEachOther(Tree<Json> a, Tree<Json> b) {
    final pathA = a.ancestors(includeSelf: true, startAtRoot: true).toList();
    final pathB = b.ancestors(includeSelf: true, startAtRoot: true).toList();

    var level = 0;
    while (level < pathA.length &&
        level < pathB.length &&
        identical(pathA[level], pathB[level])) {
      level++;
    }

    bool isAlternative(List<Tree<Json>> path) =>
        level < path.length && UiNode(path[level]).kind != UiKind.region;
    return isAlternative(pathA) && isAlternative(pathB);
  }

  // ...........................................................................
  /// All texts of a node that have languages, with the paths they are at
  static Iterable<(String, Json)> _textsOf(Tree<Json> node) sync* {
    Iterable<(String, Json)> find(String path, Object? value) sync* {
      if (value is Json) {
        final isText =
            value.isNotEmpty &&
            value.entries.every((e) => e.key.length == 2 && e.value is String);
        if (isText) {
          yield (path, value);
        } else {
          for (final MapEntry(:key, :value) in value.entries) {
            yield* find(path.isEmpty ? key : '$path/$key', value);
          }
        }
      } else if (value is List) {
        for (final (index, item) in value.indexed) {
          yield* find('$path[$index]', item);
        }
      }
    }

    for (final MapEntry(:key, :value) in node.data.entries) {
      final isTextOfTheApp = !const {
        UiKey.values,
        UiKey.live,
        UiKey.route,
        'inputs',
      }.contains(key);
      if (isTextOfTheApp) {
        yield* find(key, value);
      }
    }
  }
}
