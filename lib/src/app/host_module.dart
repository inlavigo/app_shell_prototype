// @license
// Copyright (c) inlavigo
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:gg_json/gg_json.dart';
import 'package:gg_tree/gg_tree.dart';

import 'app_module.dart';
import '../ui_tree/ui.dart';

// #############################################################################
/// A small host for an app that runs alone. It rents what an app must not
/// rent itself, because it is global.
class HostModule extends AppModule {
  /// Constructor
  /// - [app] The app that runs alone
  const HostModule(this.app);

  /// The app that runs alone
  final AppModule app;

  // ...........................................................................
  @override
  String get key => 'host';

  // ...........................................................................
  @override
  Tree<Json> buildUiTree() => Ui.app(
    key,
    label: 'App Shell',
    rents: rent(icon: 'sparkles', toolbarGlobal: ['search']),
  );

  // ...........................................................................
  @override
  List<Mount> get mounts => [
    Mount(
      app,
      inputs: {for (final name in createInputs().keys) name: '>$name'},
    ),
  ];

  // ...........................................................................
  /// Nobody else provides what the app needs from outside
  @override
  Map<String, Tree<Json>> createInputs() => app.createInputs();
}
