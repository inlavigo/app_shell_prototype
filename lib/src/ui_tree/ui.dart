// @license
// Copyright (c) inlavigo
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:gg_json/gg_json.dart';
import 'package:gg_tree/gg_tree.dart';

import 'ui_node.dart';

// #############################################################################
/// Builds the nodes of a UI tree.
///
/// What comes out is plain JSON data. Only what a place does differently from
/// others of its kind has to be given, see the rule book for the defaults.
abstract final class Ui {
  // ...........................................................................
  /// An independent app
  /// - [texts] What its view says besides label and help, by names of its
  ///   own. A view takes every text from the tree.
  static Tree<Json> app(
    String key, {
    required Object label,
    Object? help,
    String? view,
    Json? tile,
    Map<String, Object>? texts,
    Json rents = const {},
    List<Tree<Json>> children = const [],
  }) => _node(
    key,
    UiKind.app,
    label: label,
    help: help,
    children: children,
    data: {'view': ?view, 'tile': ?tile, 'texts': ?texts, ...rents},
  );

  // ...........................................................................
  /// A place that shows a page. Without a [view] its elements are listed.
  static Tree<Json> page(
    String key, {
    required Object label,
    Object? help,
    String? view,
    bool undo = false,
    Json? values,
    Json? tile,
    Map<String, Object>? texts,
    List<String>? elementsFrom,
    Json rents = const {},
    List<Tree<Json>> children = const [],
  }) => _node(
    key,
    UiKind.page,
    label: label,
    help: help,
    children: children,
    data: {
      'view': ?view,
      if (undo) 'undo': true,
      'values': ?values,
      'tile': ?tile,
      'texts': ?texts,
      'elementsFrom': ?elementsFrom,
      ...rents,
    },
  );

  // ...........................................................................
  /// A workflow. Its children are the steps.
  /// - [isChild] Does it lie over the place it is started from?
  /// - [onStart] The id of an action that is run when a child workflow is
  ///   opened, however the user gets there. It prepares what is entered.
  /// - [onConfirm] The id of an action that is run when it is finished
  static Tree<Json> workflow(
    String key, {
    required Object label,
    Object? help,
    bool isChild = false,
    bool fromTop = false,
    String? onStart,
    String? onConfirm,
    Json? tile,
    Json rents = const {},
    required List<Tree<Json>> steps,
  }) => _node(
    key,
    UiKind.workflow,
    label: label,
    help: help,
    children: steps,
    data: {
      if (isChild) 'presentation': 'modal',
      if (fromTop) 'transition': 'slideDown',
      'onStart': ?onStart,
      'onConfirm': ?onConfirm,
      'tile': ?tile,
      ...rents,
    },
  );

  // ...........................................................................
  /// A step of a workflow
  /// - [status] The key of a supply chain node that knows its status
  /// - [onlyIf] The step is skipped while the value at this path does not
  ///   equal the given one
  static Tree<Json> step(
    String key, {
    required Object label,
    required Object help,
    String? view,
    Object? question,
    String? status,
    (String path, Object value)? onlyIf,
    Map<String, Object>? texts,
    Json rents = const {},
    List<Tree<Json>> children = const [],
  }) => _node(
    key,
    UiKind.step,
    label: label,
    help: help,
    children: children,
    data: {
      'view': ?view,
      'question': ?question,
      'status': ?status,
      if (onlyIf != null) 'onlyIf': {'path': onlyIf.$1, 'value': onlyIf.$2},
      'texts': ?texts,
      ...rents,
    },
  );

  // ...........................................................................
  /// A dialog: a child workflow with a single page
  static Tree<Json> dialog(
    String key, {
    required Object label,
    Object? help,
    String? view,
    bool undo = false,
    bool fromTop = false,
    String? onStart,
    String? onConfirm,
    Json? values,
    Json rents = const {},
    List<Tree<Json>> children = const [],
  }) => _node(
    key,
    UiKind.dialog,
    label: label,
    help: help,
    children: children,
    data: {
      'view': ?view,
      if (undo) 'undo': true,
      if (fromTop) 'transition': 'slideDown',
      'onStart': ?onStart,
      'onConfirm': ?onConfirm,
      'values': ?values,
      ...rents,
    },
  );

  // ...........................................................................
  /// A navigation hierarchy of its own
  /// - [isOverlay] Does it cover everything else and may it be closed?
  /// - [keepsHistory] Can the browser go back through it?
  /// - [priority] Which of the regions of a place rents first
  static Tree<Json> region(
    String key, {
    required Object label,
    bool isOverlay = false,
    bool keepsHistory = true,
    int priority = 0,
    Json rents = const {},
    List<Tree<Json>> children = const [],
  }) => _node(
    key,
    UiKind.region,
    label: label,
    children: children,
    data: {
      if (isOverlay) ...{'presentation': 'overlay', 'transition': 'slideDown'},
      if (!keepsHistory) 'keepsHistory': false,
      if (priority != 0) 'priority': priority,
      ...rents,
    },
  );

  // ...........................................................................
  /// A place that is chosen and not opened, with the data of the app
  static Tree<Json> item(
    String key, {
    required Object label,
    Json values = const {},
    Json? tile,
    Json rents = const {},
    List<Tree<Json>> children = const [],
  }) => _node(
    key,
    UiKind.item,
    label: label,
    children: children,
    data: {
      'values': <String, dynamic>{...values},
      'tile': ?tile,
      ...rents,
    },
  );

  // ...........................................................................
  /// Data of an app that are no part of the navigation
  static Tree<Json> data(
    String key, {
    Object? label,
    Json values = const {},
    List<Tree<Json>> children = const [],
  }) => _node(
    key,
    UiKind.data,
    label: label,
    children: children,
    data: {
      'values': <String, dynamic>{...values},
    },
  );

  // ######################
  // Elements
  // ######################

  // ...........................................................................
  /// Something that is explained in the help and found by the search
  static Tree<Json> element(
    String key, {
    required Object label,
    Object? help,
    Object? keywords,
    Json data = const {},
  }) => _node(
    key,
    UiKind.element,
    label: label,
    help: help,
    data: {'keywords': ?keywords, ...data},
  );

  // ...........................................................................
  /// A switch
  static Tree<Json> toggle(
    String key, {
    required Object label,
    Object? help,
    required String value,
    bool initial = false,
  }) => _control(key, 'toggle', label, help, value, initial);

  // ...........................................................................
  /// A choice of one of several [options].
  /// - [optionsFrom] Offers the nodes below the node this reference names
  ///   instead, e.g. `>items` for an input of the app. The key of a node is
  ///   the value, its label the text.
  static Tree<Json> choice(
    String key, {
    required Object label,
    Object? help,
    required String value,
    List<UiOption> options = const [],
    String? optionsFrom,
    Object? initial,
    UiChoiceStyle style = UiChoiceStyle.segments,
  }) => _control(key, 'choice', label, help, value, initial, {
    if (optionsFrom == null)
      'options': [for (final option in options) option.toJson()],
    'optionsFrom': ?optionsFrom,
    'style': style.name,
  });

  // ...........................................................................
  /// A number within limits
  static Tree<Json> number(
    String key, {
    required Object label,
    Object? help,
    required String value,
    required num min,
    required num max,
    num step = 1,
    num? initial,
    String? unit,
  }) => _control(key, 'number', label, help, value, initial, {
    'min': min,
    'max': max,
    'step': step,
    'unit': ?unit,
  });

  // ...........................................................................
  /// A text to be typed
  static Tree<Json> textField(
    String key, {
    required Object label,
    Object? help,
    required String value,
    String? initial,
    int maxLength = 40,
  }) => _control(key, 'text', label, help, value, initial, {
    'maxLength': maxLength,
  });

  // ...........................................................................
  /// A button that runs an action
  static Tree<Json> trigger(
    String key, {
    required Object label,
    Object? help,
    required String action,
  }) => element(
    key,
    label: label,
    help: help,
    data: {'control': 'trigger', 'action': action},
  );

  // ######################
  // Private
  // ######################

  static Tree<Json> _control(
    String key,
    String control,
    Object label,
    Object? help,
    String value,
    Object? initial, [
    Json limits = const {},
  ]) => element(
    key,
    label: label,
    help: help,
    data: {'control': control, 'value': value, 'initial': ?initial, ...limits},
  );

  // ...........................................................................
  static Tree<Json> _node(
    String key,
    UiKind kind, {
    Object? label,
    Object? help,
    required Json data,
    List<Tree<Json>> children = const [],
  }) => Tree<Json>(
    key: key,
    data: {
      UiKey.kind: kind.name,
      UiKey.label: ?label,
      UiKey.help: ?help,
      ...data,
    },
    children: children,
  );
}

// #############################################################################
/// An option of a choice
class UiOption {
  /// Constructor
  const UiOption(this.value, {this.label});

  /// Creates an option for each number of a range
  static List<UiOption> range(int from, int to) => [
    for (var i = from; i <= to; i++) UiOption(i),
  ];

  /// The value that is stored
  final Object value;

  /// The text that is shown. By default the value itself.
  final Object? label;

  /// Converts the option to JSON
  Json toJson() => {'value': value, 'label': ?label};
}

// #############################################################################
/// How a choice is shown
enum UiChoiceStyle {
  /// Next to each other, for a few short options
  segments,

  /// In rows of equal buttons, for many short options
  grid,

  /// Below each other, for longer options
  list,
}

// .............................................................................
/// How a place looks like in a list or as a tile
/// - [icon] The name of a Lucide icon
/// - [color] The color of the icon as a hex value, e.g. `c4a7f7`
/// - [summary] What is shown below the name
Json tile({required String icon, String? color, Object? summary}) => {
  'icon': icon,
  'color': ?color,
  'summary': ?summary,
};

// #############################################################################
/// Collects what a place rents, see [UiSlot].
///
/// - [navLeft] and [navRight] take the id of an action or `false` to hide the
///   button
/// - [title] and [subtitle] may contain `{label}`, `{self}` and `{crumbs}`
/// - [toolbar] and [toolbarGlobal] take ids of actions
/// - [search] takes the id of a search
Json rent({
  Object? navLeft,
  Object? navRight,
  String? icon,
  Object? title,
  Object? subtitle,
  List<String>? toolbar,
  List<String>? toolbarGlobal,
  Object? search,
  Object? searchHint,
  bool crumb = true,
}) => {
  UiSlot.navLeft: ?_action(navLeft),
  UiSlot.navRight: ?_action(navRight),
  UiSlot.icon: ?icon,
  UiSlot.title: ?title,
  UiSlot.subtitle: ?subtitle,
  UiSlot.toolbar: ?toolbar,
  UiSlot.toolbarGlobal: ?toolbarGlobal,
  if (search != null)
    UiSlot.search: search == false
        ? false
        : {'tenant': search, 'hint': ?searchHint},
  if (!crumb) 'crumb': false,
};

Object? _action(Object? value) =>
    value is String ? <String, dynamic>{'action': value} : value;
