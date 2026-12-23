# 001: Cut the app shell into packages, so that other apps can run on it

## Task

Developers who build an app on the shell need it as packages, and not as
folders of a prototype. A second app will bring a frame of its own, use the
ready-made controls, and run several shells in one process. The cut has to
allow that.

## Status

| Field | Value |
| ---: | --- |
| Status: | In progress |
| Lead: | Gabriel |
| Estimate: | open |
| Labels: | |
| Source: | Gabriel, 2026-12-23 |

Gabriel has confirmed the plan in a walk-through on 2026-12-23, station by
station.

## DoR

- ✅ The plan is walked through and confirmed
- ✅ The requirements are confirmed
- ✅ Creating the five repos is confirmed
- ✅ No epic

## 1. The packages

```mermaid
flowchart BT
  U[gg_tree_undo] --> C[gg_shell_core]
  T[gg_tree_supply_chain] --> C
  C --> S[gg_shell]
  S --> H[gg_shell_shadcn]
  H --> P[app_shell_prototype<br/>demo and plans]
```

| Package           | Gets                                                                 | Flutter |
| ----------------- | -------------------------------------------------------------------- | ------- |
| `gg_tree_undo`    | `undo`                                                               | no      |
| `gg_tree_supply_chain` | `tree_supply`                                                        | no      |
| `gg_shell_core`   | `ui_tree`, `workflow`, `shell`, `search`, `supply`, `automation`     | no      |
| `gg_shell`        | `navigation`, `app`, and of `widgets` what has no look               | yes     |
| `gg_shell_shadcn` | the look: header, screen, theme, icons, controls, tiles, hint bubble | yes     |

- Decided: this cut, with the look split off now; organization `ggsuite`,
  published on pub.dev
- Decided in the walk-through on 2026-12-23: `gg_tree_undo` and
  `gg_tree_supply_chain` instead of `gg_undo` and `gg_tree_supply`. Both
  names say that they work on a `gg_tree`
- All five names were free on pub.dev and in `ggsuite` on 2026-12-23
- `gg_shell_mcp` stays out of this ticket
- The first version of each package is 1.0.0

## 2. The two small packages

Confirmed on 2026-12-23.

- `gg_tree_undo` moves with its interface unchanged. It uses nothing of the
  shell
- `gg_tree_supply_chain` takes one thing from `ui_tree`, the key `values`.
  `addValue` and `addSink` get it as a parameter
- `gg_shell_core` has a short form that fills in `values`, so that app
  modules need not name it
- The class follows the name of its package: `TreeSupply` becomes
  `TreeSupplyChain`. The short form is `UiSupplyChain`

## 3. The core and its schema

Confirmed on 2026-12-23. The schema of the UI tree becomes public API.

- All keys of the schema become constants in `UiKey` before the cut. Today
  eight are; about 28 more, such as `undo`, `onlyIf` and `onConfirm`, are
  written out
- `text()` keeps `de` and `fr`, and `more` takes every other language:
  `text('Watering', de: 'Bewässerung', more: {'zh': '浇水'})`
- Each text of the shell gets an id, the labels of its actions such as back
  and cancel included. The host gives translations by language and id. They
  belong to one shell and are not global, since several shells run in one
  process
- A check names the texts of the shell a language lacks. On the screen the
  next language of the user is shown then, English at last
- Codes such as `zh-Hant` are known as languages too. Today `UiCheck` takes
  a map for a text only if all its keys have two letters

## 4. The look

`ShellApp` builds `ShadApp.router` and `ShellScreen` itself today, and
`ElementControl` switches on the kind. Both ask a look instead. Confirmed on
2026-12-23; names may still change while it is built:

```dart
abstract class ShellLook {
  /// The app widget around everything, e.g. ShadApp.router
  Widget buildApp(BuildContext context, ShellRouting routing);

  /// The frame. [pages] shows the regions and their overlays
  Widget buildFrame(BuildContext context, Widget pages);

  /// A place without a view of its own
  Widget buildPlace(BuildContext context, Tree<Json> place);

  /// One control per kind: toggle, choice, number, text, trigger, …
  Map<String, ControlBuilder> get controls;

  /// The icons the look brings
  Map<String, ShellIconBuilder> get icons;
}

typedef ControlBuilder =
    Widget Function(BuildContext context, ShellControl control);
```

- `ShellControl` is the binding, and lives in `gg_shell`: label, value,
  where it is inherited from, options, limits, set, reset, and the action of
  a trigger. A control only draws. `HelpTarget` and the listening to the
  tree are put around it by `gg_shell`
- `ShadcnLook` in `gg_shell_shadcn` implements all of it. A second app
  extends it and overrides `buildFrame` only
- An app can add kinds of controls of its own, e.g. a color picker. With the
  kind it names the check that says which values are allowed, so that
  commands from outside are checked as well. The check runs without Flutter
  and is known to `gg_shell_core`
- A kind the look does not know is an error in a test and a visible
  placeholder on the screen
- To `gg_shell` also go the parts of today's screen that are no look: the
  stack of the pages and overlays, the escape key, running an action or
  giving the reason why not, and the state of the hint

## 5. The theme

Confirmed on 2026-12-23.

- The twelve colors and five text styles are constants today. They become
  values of a `ShadcnShellTheme` that `ShadcnLook` takes: colors, and the
  family, sizes and weights of the type
- What an app does not name stays as today, so the prototype looks the same
- The theme of `shadcn_ui` is derived from it. Views read the same values
  from the context
- Sizes and shapes, such as the ears or the height of the header, are not
  part of the theme. They belong to the frame
- The theme can change while the app runs, without losing the position or
  what was entered
- No light theme is shipped. An app can set light colors, and `shadcn_ui`
  is then told the matching brightness

## 6. Icons

Confirmed on 2026-12-23.

- An app module registers icons with a getter `icons`, as it does views. An
  icon is found by its id: first among those of the modules, then in the
  look. So a module can replace an icon of the look
- An id holds for the whole app and gets no prefix on mounting
- Two different modules with the same id are an error at the start. Packages
  put their name in front, e.g. `waterTaps.droplet`. One module mounted
  twice is no error
- An icon is a builder that gets size and color. So a font icon and an SVG
  asset are the same to the shell. `gg_shell_shadcn` offers the helpers
  `fontIcon` and `svgIcon`; `flutter_svg` is there already through
  `shadcn_ui`
- `gg_shell_shadcn` ships only the icons the shell itself needs. The demo
  registers its own
- An icon that is missing is shown as its name, as today, and a check
  reports it in a test

## 7. What is behind a place

Confirmed on 2026-12-23.

- A place says with `showsBehind` that what is behind it shows through and
  can be touched. Both come together, there are no separate switches. It is
  off by default
- Places below do not inherit it
- Only free areas let a touch through. Cards, buttons and lists take it. A
  page that scrolls takes touches everywhere today, so the page made of
  controls has to be changed
- Keyboard and screen reader reach what is behind as well, and the document
  `screen` names it
- The slots still belong to the upper place
- `gg_shell` draws no background then. A translucent tone or a blur is up to
  the look and not part of this ticket
- `gg_router` takes everything below a layer out of use, so a dialog or a
  child workflow could never let a touch through. Its outlet gets an optional
  parameter that says which layers do not. Decided on 2026-12-23; without the
  parameter everything stays as it is

## 8. Several shells, and a shell as a view

Confirmed on 2026-12-23. Tried the same day with a probe, two garden
planners side by side without a `Router` of Flutter: both run, and
navigating in one leaves the other alone.

- `ShellView` is new: a shell as a view inside another app. `ShellApp`
  builds on it and adds the address of the platform and the window only
- A `ShellView` never changes the address of the platform. It reports its
  own to the app around it, which decides what happens with it
- It can save its position, each under a name of its own
- The probe failed for two shells in one parent scope: both create `tree`,
  `shell` and `apps` there. So each shell gets a scope of its own in the
  parent, and the app chooses its key. Paths such as `shell/…` change with
  that for code that reads from the parent
- The escape key works in the shell that has the focus only
- The back button of Android stays open, for `ShellApp` as well

## 9. Rules, tests and checks

Confirmed on 2026-12-23.

- Import rules between packages are kept by the packages. The rules between
  the folders of `gg_shell_core` and of `gg_shell` move along as a test. The
  rules for the demo apps stay in the prototype
- Tests move with their code. Those that need the demo stay in the
  prototype
- The new packages keep all checks of `ggsuite` on. Outside the
  demo 58 lines were not covered on 2026-12-23; they get tests. The
  prototype keeps its checks off
- The code gets the license header of `ggsuite`, and the packages its MIT
  license
- `dna_test` of the prototype is red before any change: the layer
  `gg_easy_widget_test` cannot be resolved. It is repaired here

## Acceptance criteria

- [x] The five packages exist, each with README, `index.jsonc` and CHANGELOG
      in its own terms, and all their checks are green
- [x] `gg_tree_undo`, `gg_tree_supply_chain` and `gg_shell_core` do not depend on
      Flutter, and `gg_shell` does not depend on `shadcn_ui`
- [x] The prototype runs on the packages, keeps only its demo, and its tests
      are green
- [x] A test runs a shell with another frame and the controls of
      `gg_shell_shadcn`
- [x] A test sets other colors and another type
- [x] A test touches what is behind a place that allows it, and fails to
      behind one that does not
- [x] A test runs two shells as views in one process and in one parent scope
- [x] A test shows an SVG icon that a module has registered
- [x] A test shows a text, and an answer of the shell, in a language the
      shell does not ship

## Work steps

- [x] Prepare in the prototype, tests green after each: constants for the
      keys, languages, look, theme, icons, what is behind, `ShellView`
- [x] Let `gg_router` keep in use what lies below a layer
- [x] Create and fill `gg_tree_undo` and `gg_tree_supply_chain`
- [x] Create and fill `gg_shell_core`
- [x] Create and fill `gg_shell` and `gg_shell_shadcn`
- [x] Move the prototype onto the packages
- [x] Update the app shell guide and the architecture
- [x] Set the ticket of the prototype and its requirements to done, except
      `req-shell-007`, `req-auto-006` and `req-int-004`
- [ ] Blog posts, push, review. Publishing is up to Gabriel

## Affected repos

- `app_shell_prototype`: gives its folders away, keeps demo and plans
- `gg_tree_undo`, `gg_tree_supply_chain`, `gg_shell_core`, `gg_shell`,
  `gg_shell_shadcn`: new
- `gg_router`: an optional parameter of `GgRouteOutlet`; minor

## What differs from the plan

- `ShellLook` has two members more: `buildTheme` puts the theme around the
  frame, and `backgroundOf` is the color behind a page that lets nothing show
  through
- The theme has two more colors, for the bubble of a hint and its border, and a
  style of its own for the help text
- A module may draw its own kind of control. A look that has a builder for the
  same kind wins
- `gg_shell_core` got `UiPosition` and `TreeNavigation`. So it can be used and
  tested without a router
- The class `Flow` is called `UiFlow`, since Flutter has a `Flow` as well
- A saved position that is damaged no longer keeps a shell from starting. This
  was found by a test
- `gg_shell_shadcn` ships `sparkles` as well. The host of an app that runs on
  its own uses it
- The DNA test was red since the libraries were listed as layers of the DNA.
  Only `dna_ggsuite` and `dna_plan` are listed now

## Contributes to

- Goals
  - [App shell architecture](../goals/app-shell-architecture.md)
- Requirements
  - [packages](../requirements/packages.md) — `req-pack-001` to `008`

## Not yet

- Not yet an MCP server
- Not yet saving the `values`, unmounting an app, an index for the search,
  or the back button of Android
