<!--
@license
Copyright (c) inlavigo

Use of this source code is governed by terms that can be
found in the LICENSE file in the root of this package.
-->

# app_shell_prototype

A prototype for an app shell: rentable header, footer and corner buttons,
parallel navigation regions, workflows, context help and apps inside apps.
The shell itself is in packages, this repo shows what can be built on them.

The example it shows is the planner of a garden. It runs on the web, on
macOS and on iOS. This repo is a hybrid: it holds the
project management of the app shell as well.

## Motivation

In a large app the corner buttons, the title, the toolbar and the help text
depend on where the user is. Decided in one place, that becomes a long chain
of conditions that grows with every screen. Here the whole surface is
described by one tree instead. Each place says what it needs, and the shell
shows it. The same tree carries the navigation, the texts in all languages
and the settings, so an app can be searched, linked and operated from
outside without extra work.

## Installation

```bash
flutter pub get
```

## Usage

Start the garden planner with all apps, or one app on its own:

```bash
flutter run -d chrome
flutter run -d chrome -t lib/main_plantings.dart
flutter run -d chrome -t lib/main_watering_plans.dart
```

Open deep links from the address bar with a build:

```bash
flutter build web
dart run tool/serve.dart
```

Then try, for example:

```text
http://localhost:8080/plantings/editor?planting=vegetables/herbs/basil&area=watering
http://localhost:8080/watering-plans/south-terrace/setup/water-valves
http://localhost:8080/?q=ventil
```

On a large window the inspector below the phone shows the URI, the position
of every region, and which place rents which slot. Its first button lets a
script operate the app from outside.

## Where to look

| To see how … works                          | Open                                               |
| ------------------------------------------- | -------------------------------------------------- |
| an app is described                         | `lib/src/apps/water_taps/`, then `apps/plantings/` |
| a workflow, a child workflow, a dialog      | `lib/src/apps/watering_plans/watering_plan.dart`   |
| an app starts, and saves its position       | `lib/src/apps/run_shell.dart`                      |
| the app is controlled from outside          | `lib/src/apps/watering_script.dart`                |

| The shell itself                                 | Package                |
| ------------------------------------------------ | ---------------------- |
| undo and redo of changes of a tree               | `gg_tree_undo`         |
| the tree is connected with the supply chain      | `gg_tree_supply_chain` |
| UI tree, slots, workflows, search, remote control | `gg_shell_core`       |
| modules, navigation, the shell as app or view    | `gg_shell`             |
| frame, controls, theme                           | `gg_shell_shadcn`      |

## Limitations

- The content of the pages is made up: no valve opens, no water runs
- The position is saved across restarts, settings and plantings are not
- The Android back button is not connected
- The commit checks of `gg` are off for this repo. Run `dart analyze` and
  `flutter test` by hand

## Documentation

- [App shell guide](doc/en/guides/app-shell-guide.md): how to build an app on
  the shell, its rules, and its packages
- [Architecture](pm/en/2026-Q4/architecture/architecture.md)
- [Goal](pm/en/2026-Q4/goals/app-shell-architecture.md) and requirements:
  [shell](pm/en/2026-Q4/requirements/shell.md),
  [navigation](pm/en/2026-Q4/requirements/navigation.md),
  [workflow](pm/en/2026-Q4/requirements/workflow.md),
  [ui-tree](pm/en/2026-Q4/requirements/ui-tree.md),
  [integration](pm/en/2026-Q4/requirements/integration.md),
  [automation](pm/en/2026-Q4/requirements/automation.md),
  [packages](pm/en/2026-Q4/requirements/packages.md)
- Tickets: [build the prototype](pm/en/2026-Q4/tickets/2026-12-23-build-app-shell-prototype.md),
  [cut it into packages](pm/en/2026-Q4/tickets/001-cut-the-app-shell-into-packages.md)

## License

MIT — see [LICENSE](LICENSE).
