// @license
// Copyright (c) inlavigo
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:gg_json/gg_json.dart';
import 'package:gg_router/gg_router.dart';
import 'package:gg_tree/gg_tree.dart';

import '../ui_tree/ui_node.dart';

// #############################################################################
/// Rents slots with values only a running view knows.
///
/// The rent is written to the place the widget belongs to. It ends when the
/// widget is removed. Then what the UI tree says is shown again.
class LiveRent extends StatefulWidget {
  /// Constructor
  /// - [rents] What is rented, see the function `rent`. Null rents nothing.
  const LiveRent({super.key, required this.rents, required this.child});

  /// What is rented
  final Json? rents;

  /// The view
  final Widget child;

  @override
  State<LiveRent> createState() => _LiveRentState();
}

// #############################################################################
class _LiveRentState extends State<LiveRent> {
  Tree<Json>? _place;

  // ...........................................................................
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _place ??= GgRouter.of(context).node.tree;
    _write(widget.rents);
  }

  // ...........................................................................
  @override
  void didUpdateWidget(LiveRent oldWidget) {
    super.didUpdateWidget(oldWidget);
    _write(widget.rents);
  }

  // ...........................................................................
  @override
  void dispose() {
    _write(null);
    super.dispose();
  }

  // ...........................................................................
  /// Writes what this widget rents and leaves alone what others rent at the
  /// same place. The tree must not be changed while widgets are being built.
  void _write(Json? rents) {
    final place = _place!;
    scheduleMicrotask(() {
      final node = UiNode(place);
      final all = <String, dynamic>{...?(node.live['rents'] as Json?)}
        ..removeWhere((slot, _) => _slots.contains(slot))
        ..addAll(rents ?? const {});

      _slots = {...?rents?.keys};
      node.setLive('rents', all.isEmpty ? null : all);
    });
  }

  /// The slots this widget rents right now
  Set<String> _slots = {};

  // ...........................................................................
  @override
  Widget build(BuildContext context) => widget.child;
}
