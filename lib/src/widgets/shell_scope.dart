// @license
// Copyright (c) inlavigo
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:flutter/scheduler.dart' hide Priority;
import 'package:flutter/widgets.dart';
import 'package:gg_json/gg_json.dart';
import 'package:gg_tree/gg_tree.dart';
import 'package:supply_chain/supply_chain.dart';
import 'package:supply_chain_flutter/supply_chain_flutter.dart' as sc;

import '../app/shell_runtime.dart';
import 'shell_hint.dart';

// #############################################################################
/// Gives the widgets below access to the running shell.
///
/// Everything using it is built again when the languages of the user change.
class ShellScope extends InheritedWidget {
  /// Constructor
  const ShellScope({
    super.key,
    required this.runtime,
    required this.languages,
    required this.hints,
    required super.child,
  });

  /// The running shell
  final ShellRuntime runtime;

  /// What lies over the screen for a moment
  final ShellHints hints;

  /// The languages of the user
  final List<String> languages;

  // ...........................................................................
  /// Returns the running shell
  static ShellRuntime of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ShellScope>()!.runtime;

  @override
  bool updateShouldNotify(ShellScope oldWidget) =>
      runtime != oldWidget.runtime || languages != oldWidget.languages;
}

// #############################################################################
/// Shortcuts for places and controls
extension ShellContext on BuildContext {
  /// The running shell
  ShellRuntime get runtime => ShellScope.of(this);

  /// Returns a text in the language of the user
  String text(Object? value) => runtime.shell.textOf(value);

  /// What lies over the screen for a moment
  ShellHints get hints =>
      dependOnInheritedWidgetOfExactType<ShellScope>()!.hints;
}

// #############################################################################
/// Builds a part of the shell from a node of the scope `shell`.
///
/// The leaf node has the priority `realtime`. So the shell follows a change
/// without anybody ticking the supply chain.
class ShellNodeBuilder<T> extends StatefulWidget {
  /// Constructor
  /// - [path] The path of the node within the scope `shell`
  const ShellNodeBuilder({
    super.key,
    required this.path,
    required this.builder,
  });

  /// The path of the node, e.g. `slots/title`
  final String path;

  /// Builds the widget for the product of the node
  final Widget Function(BuildContext context, T product) builder;

  @override
  State<ShellNodeBuilder<T>> createState() => _ShellNodeBuilderState<T>();
}

// #############################################################################
class _ShellNodeBuilderState<T> extends State<ShellNodeBuilder<T>> {
  sc.NodeNotifier<T>? _notifier;

  // ...........................................................................
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scope = context.runtime.supply.scope;
    if (_notifier?.node.scope == scope) {
      return;
    }

    _notifier?.dispose();
    _notifier = sc.NodeNotifier<T>(
      scope: scope,
      suppliers: [widget.path],
      combine: (components) => components.first as T,
      initialValue: scope.findNode<dynamic>(widget.path)!.product as T,
    )..node.ownPriority = Priority.realtime;
  }

  // ...........................................................................
  @override
  void dispose() {
    _notifier?.dispose();
    super.dispose();
  }

  // ...........................................................................
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<T>(
    valueListenable: _notifier!,
    builder: (context, product, _) => widget.builder(context, product),
  );
}

// #############################################################################
/// Builds a widget from values of the UI tree, without the supply chain.
///
/// [read] is called on every change of the tree. The widget is built again
/// only when it returns something else.
class TreeBuilder<T> extends StatefulWidget {
  /// Constructor
  const TreeBuilder({super.key, required this.read, required this.builder});

  /// Reads what the widget depends on. It should return a record or another
  /// value that can be compared.
  final T Function() read;

  /// Builds the widget
  final Widget Function(BuildContext context, T value) builder;

  @override
  State<TreeBuilder<T>> createState() => _TreeBuilderState<T>();
}

// #############################################################################
class _TreeBuilderState<T> extends State<TreeBuilder<T>> {
  Tree<Json>? _tree;
  late T _value;

  // ...........................................................................
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _tree?.removeListener(_onChange);
    _tree = context.runtime.tree..addListener(_onChange);
  }

  // ...........................................................................
  @override
  void dispose() {
    _tree?.removeListener(_onChange);
    super.dispose();
  }

  // ...........................................................................
  void _onChange(TreeChange<Json> change) {
    if (!mounted || widget.read() == _value) {
      return;
    }

    // The tree may be changed while widgets are being built
    final phase = SchedulerBinding.instance.schedulerPhase;
    if (phase == SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) => _rebuild());
    } else {
      _rebuild();
    }
  }

  // ...........................................................................
  void _rebuild() {
    if (mounted) {
      setState(() {});
    }
  }

  // ...........................................................................
  @override
  Widget build(BuildContext context) {
    _value = widget.read();
    return widget.builder(context, _value);
  }
}
