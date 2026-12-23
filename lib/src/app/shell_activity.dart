// @license
// Copyright (c) inlavigo
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:flutter/scheduler.dart' hide Priority;
import 'package:gg_json/gg_json.dart';
import 'package:gg_tree/gg_tree.dart';

import '../supply/shell_supply.dart';

// #############################################################################
/// Finds out when everything has come to rest: the state, the widgets and all
/// transitions. Who controls the shell from outside waits for it.
class ShellActivity {
  /// Constructor
  ShellActivity(this._supply);

  // ...........................................................................
  /// Tells that the transitions of a region have started or ended
  void setMoving(Object region, bool isMoving) {
    isMoving ? _moving.add(region) : _moving.remove(region);
    _touch();
  }

  // ...........................................................................
  /// Is called on every change of the UI tree
  void onTreeChange(TreeChange<Json> _) => _touch();

  // ######################
  // Private
  // ######################

  final ShellSupply _supply;
  final Set<Object> _moving = {};
  bool _isWaiting = false;

  // ...........................................................................
  void _touch() {
    if (_supply.scope.isDisposed) {
      return;
    }
    // An app in the background gets no frames. Nobody sees its transitions,
    // so there is nothing to wait for.
    if (!SchedulerBinding.instance.framesEnabled) {
      _supply.settled.product = true;
      return;
    }

    if (_supply.settled.product) {
      _supply.settled.product = false;
    }
    if (!_isWaiting) {
      _isWaiting = true;
      _waitForFrames(2);
    }
  }

  // ...........................................................................
  /// A change needs one frame to be shown. A transition it leads to starts
  /// with the next one.
  void _waitForFrames(int count) {
    SchedulerBinding.instance
      ..addPostFrameCallback((_) {
        if (count > 1) {
          _waitForFrames(count - 1);
        } else {
          _isWaiting = false;
          _settle();
        }
      })
      ..scheduleFrame();
  }

  // ...........................................................................
  void _settle() {
    if (_moving.isEmpty && !_supply.scope.isDisposed) {
      _supply.settled.product = true;
    }
  }
}
