// @license
// Copyright (c) inlavigo
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:gg_json/gg_json.dart';
import 'package:gg_tree/gg_tree.dart';

// #############################################################################
/// What a node of the UI tree stands for
enum UiKind {
  /// An independent app. It may be a place itself or only contain some.
  app,

  /// A place that shows a page
  page,

  /// A place whose children are steps. It shows none itself.
  workflow,

  /// A step of a workflow
  step,

  /// A child workflow with a single page
  dialog,

  /// A place that is chosen and not opened, e.g. a plant in a tree of plants
  item,

  /// A navigation hierarchy of its own
  region,

  /// A control, a label or something else that is explained and found, but
  /// is no place
  element,

  /// Data of an app that are no part of the navigation
  data,
}

// #############################################################################
/// The keys of the data the UI tree consists of
abstract final class UiKey {
  /// The [UiKind] of the node
  static const kind = 'kind';

  /// The name of a place or element
  static const label = 'label';

  /// The help text of a place or element
  static const help = 'help';

  /// Words the search finds the node by, besides label and help
  static const keywords = 'keywords';

  /// The id of the widget showing the place
  static const view = 'view';

  /// What the app stores at the node. Nothing else is app data.
  static const values = 'values';

  /// What the shell writes while the app runs: live rents, focus, prompts.
  /// It is never saved.
  static const live = 'live';

  /// The position, written by the router only
  static const route = 'route';
}

// #############################################################################
/// The parts of the shell a place can rent
abstract final class UiSlot {
  static const navLeft = 'navLeft';
  static const navRight = 'navRight';
  static const icon = 'icon';
  static const title = 'title';
  static const subtitle = 'subtitle';
  static const toolbar = 'toolbar';
  static const toolbarGlobal = 'toolbarGlobal';
  static const search = 'search';
  static const help = 'help';

  /// All slots
  static const all = [
    navLeft,
    navRight,
    icon,
    title,
    subtitle,
    toolbar,
    toolbarGlobal,
    search,
    help,
  ];
}

// #############################################################################
/// Reads the data of a node of the UI tree
extension type const UiNode(Tree<Json> tree) {
  /// What the node stands for
  UiKind get kind =>
      UiKind.values.asNameMap()[tree.data[UiKey.kind]] ?? UiKind.page;

  /// The name of the node, a map of languages or a plain name
  Object? get label => tree.data[UiKey.label];

  /// The help text of the node
  Object? get help => tree.data[UiKey.help];

  /// The id of the widget showing the place
  String? get view => tree.data[UiKey.view] as String?;

  /// Does the node own a history of changes?
  bool get hasUndo => tree.data['undo'] == true;

  /// Does the place lie over the one it was started from?
  bool get isModal =>
      kind == UiKind.dialog || tree.data['presentation'] == 'modal';

  /// Is it a region that covers everything else?
  bool get isOverlay =>
      kind == UiKind.region && tree.data['presentation'] == 'overlay';

  /// Where a modal place or an overlay slides in from
  bool get comesFromTop => tree.data['transition'] == 'slideDown';

  /// Does the node own the app data its elements refer to?
  bool get ownsValues => tree.data.containsKey(UiKey.values);

  /// The app data of the node
  Json get values => (tree.data[UiKey.values] as Json?) ?? const {};

  /// What the shell keeps at the node while the app runs
  Json get live => (tree.data[UiKey.live] as Json?) ?? const {};

  /// Which of several regions of a place comes first
  int get priority => (tree.data['priority'] as int?) ?? 0;

  /// A text the view of the place shows, by the name the place gives it
  Object? textNamed(String name) => (tree.data['texts'] as Json?)?[name];

  /// Is the node left out right now, because its condition does not hold?
  bool get isHidden {
    final condition = tree.data['onlyIf'] as Json?;
    return condition != null &&
        tree.getOrNull<Object>('#${UiKey.values}/${condition['path']}') !=
            condition['value'];
  }

  /// The nodes from this one up to the root
  Iterable<Tree<Json>> get upwards => tree.ancestors(includeSelf: true);

  /// The children of a certain kind
  Iterable<Tree<Json>> childrenOf(UiKind kind) =>
      tree.children.where((e) => UiNode(e).kind == kind);

  // ...........................................................................
  /// Writes a value the shell keeps while the app runs. Null removes it.
  void setLive(String key, Object? value) {
    final current = live[key];
    if (value == null) {
      if (current != null) {
        tree.remove('./#${UiKey.live}/$key');
      }
      return;
    }
    if (current != null && current.runtimeType != value.runtimeType) {
      tree.remove('./#${UiKey.live}/$key');
    }
    if (current != value) {
      tree.set<Object>('./#${UiKey.live}/$key', value, extend: true);
    }
  }
}
