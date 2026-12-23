// @license
// Copyright (c) inlavigo
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'src/apps/run_shell.dart';
import 'src/apps/watering_plans/watering_plans_module.dart';
import 'src/app/host_module.dart';

/// The watering plans on their own
void main() => runShell(const HostModule(WateringPlansModule()));
