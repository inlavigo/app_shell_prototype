// @license
// Copyright (c) inlavigo
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:flutter/widgets.dart';
import 'package:gg_json/gg_json.dart';
import 'package:gg_tree/gg_tree.dart';
import 'package:supply_chain/supply_chain.dart';

import '../shell/shell.dart';
import '../shell/shell_action.dart';
import '../ui_tree/ui_node.dart';

// .............................................................................
/// Builds the widget showing a place
typedef PlaceBuilder = Widget Function(BuildContext context, Tree<Json> place);

// #############################################################################
/// What renting the search field means
class SearchTenant {
  /// Constructor
  /// - [results] Shows what was found over the content. Without it the place
  ///   reads the text itself, e.g. to filter a list.
  const SearchTenant({this.results});

  /// Shows what was found
  final Widget Function(BuildContext context, Tree<Json> place, String query)?
  results;
}

// #############################################################################
/// An independent app. It can run alone or as a part of another app.
///
/// It knows nothing above itself. What it needs from outside it names as an
/// input. What is global, such as the way back out of it, is left to the
/// host.
abstract class AppModule {
  /// Constructor
  const AppModule();

  /// The key of the app within its host
  String get key;

  /// Creates its part of the UI tree
  Tree<Json> buildUiTree();

  /// Its widgets by the ids used in the UI tree
  Map<String, PlaceBuilder> get views => const {};

  /// Its actions by the ids used in the UI tree
  Map<String, ShellAction> get actions => const {};

  /// Its searches by the ids used in the UI tree
  Map<String, SearchTenant> get searches => const {};

  /// The apps it contains
  List<Mount> get mounts => const [];

  /// Creates what is needed as input when nobody provides it, i.e. when the
  /// app runs alone. The key is the name of the input.
  Map<String, Tree<Json>> createInputs() => const {};

  /// Is called when the app has become part of a UI tree. Here it adds what
  /// it processes in the supply chain.
  void onMount(MountedApp app) {}
}

// #############################################################################
/// Puts an app into another one
class Mount {
  /// Constructor
  /// - [at] The path of the place in the host it is put into
  /// - [inputs] The paths of the nodes in the host its inputs are connected
  ///   to
  /// - [asDialog] Is the app opened as a dialog?
  const Mount(
    this.module, {
    this.at = '',
    this.inputs = const {},
    this.asDialog = false,
  });

  /// The app
  final AppModule module;

  /// The place in the host
  final String at;

  /// What the inputs are connected to
  final Map<String, String> inputs;

  /// Is the app opened as a dialog?
  final bool asDialog;
}

// #############################################################################
/// An app at its place in the UI tree. The same app may be there twice.
class MountedApp {
  /// Constructor
  MountedApp({required this.module, required this.node, required this.prefix});

  /// The app
  final AppModule module;

  /// The root of its part of the UI tree
  final Tree<Json> node;

  /// What its ids start with, so that they are unique
  final String prefix;

  /// The shell it runs in
  late final Shell shell;

  /// Its scope in the supply chain
  late final Scope scope;

  /// Puts an app into a place of this app while it is running
  late final void Function(Tree<Json> place, Mount mount) runtimeMount;

  // ...........................................................................
  /// Converts an id of the app into the one that is unique in the UI tree
  String id(String local) => prefix.isEmpty ? local : '$prefix:$local';

  // ...........................................................................
  /// Makes all ids in a part of the UI tree unique. Use it for nodes that are
  /// created while the app runs.
  Tree<Json> adopt(Tree<Json> nodes) => nodes..visit((e) => _adopt(e.data));

  // ######################
  // Private
  // ######################

  // ...........................................................................
  void _adopt(Json data) {
    _replace(data, 'view', module.views);
    _replace(data, 'action', module.actions);
    _replace(data, 'onStart', module.actions);
    _replace(data, 'onConfirm', module.actions);

    for (final slot in [UiSlot.navLeft, UiSlot.navRight]) {
      if (data[slot] case final Json button) {
        data[slot] = _replace({...button}, 'action', module.actions);
      }
    }

    for (final slot in [UiSlot.toolbar, UiSlot.toolbarGlobal]) {
      if (data[slot] case final List<dynamic> ids) {
        data[slot] = [
          for (final local in ids.cast<String>())
            module.actions.containsKey(local) ? id(local) : local,
        ];
      }
    }

    if (data[UiSlot.search] case final Json search) {
      data[UiSlot.search] = _replace({...search}, 'tenant', module.searches);
    }
  }

  // ...........................................................................
  /// Ids the app does not define belong to the shell. They stay as they are.
  Json _replace(Json data, String key, Map<String, Object> own) {
    final local = data[key];
    if (local is String && own.containsKey(local)) {
      data[key] = id(local);
    }
    return data;
  }
}
