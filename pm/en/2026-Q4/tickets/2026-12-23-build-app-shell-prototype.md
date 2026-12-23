# build_app_shell_prototype: Build a prototype for a new app shell

| Field  | Value                                            |
| ------ | ------------------------------------------------ |
| Status | done: published on 2026-12-23                    |

## Goal

A Flutter app in which every architecture principle of the new app shell is
implemented and can be tried, and an architecture guideline for the app
shell that follows and the packages it needs. Serves the goal
[app shell architecture](../goals/app-shell-architecture.md).

The app rebuilds the screens of a click dummy that carry the shell concept.
It is no port of the dummy: the content is a neutral example, the planner of
a garden, and a mock. The shell around it is real.

## Requirements

All requirements of the quarter:

- [shell](../requirements/shell.md) — `req-shell-001` to `008`
- [navigation](../requirements/navigation.md) — `req-nav-001` to `007`
- [workflow](../requirements/workflow.md) — `req-flow-001` to `006`
- [ui-tree](../requirements/ui-tree.md) — `req-tree-001` to `007`
- [integration](../requirements/integration.md) — `req-int-001` to `007`
- [automation](../requirements/automation.md) — `req-auto-001` to `011`

All of them are done, except `req-shell-007`, `req-auto-006` and
`req-int-004`. They stay accepted, see [Review](#review).

The target picture is in
[architecture](../architecture/architecture.md).

## Affected repos

| Repo                  | Change                                                |
| --------------------- | ----------------------------------------------------- |
| `app_shell_prototype` | the plan, the Flutter app, the guideline              |
| `gg_router`           | route tree moves onto `gg_tree`, regions; major 4.0.0 |
| `gg_tree`             | change notification, and what the route tree needs    |
| `gg_tree_expressions` | none planned                                          |
| `supply_chain`        | none; the tick spike has shown that nothing is needed |

`supply_chain_flutter` binds supply chain nodes to widgets. It is a repo of
the ticket, and needs no change either: a leaf node with the priority
`realtime` produces without a tick, so the shell runs without
`ScmTickDriver` and its permanent ticker.

## What the prototype shows

| Screen                                   | Shows                                             |
| ---------------------------------------- | ------------------------------------------------- |
| Home of the garden planner, two tiles    | app of apps, slots of the root                    |
| Plant editor: plantings and area tiles   | two regions side by side, toolbar with sections   |
| An editor area, e.g. water supply        | a view that reads both regions; element help      |
| List of watering plans                   | places generated from data                        |
| Workflow "set up the plan", six steps    | back and next, progress dots in all four states   |
| Valve settings on top of a step          | dialog: cancel and OK, undo and redo              |
| Child workflow of three steps            | own progress bar, X and check at the ends, vertical in and out |
| Global settings                          | overlay region from the top, language switch      |
| Search field in the header               | rented: plantings filter, tree search in all languages |
| Inspector                                | URL, positions, and which place rents which slot  |
| A script that operates the app           | the workflow is completed from outside, the screen follows |

The inspector is a developer overlay. It makes the architecture visible:
for every slot it names the place that defines it.

Entry points: the garden planner, and the watering plans and the plant
library each on their own.

## Steps

Libraries first, in the order of their release chain:

1. `gg_tree` 2.9.0, additive:
   - change notification: which node, which key, old and new value, and
     changes of the structure; a listener at a node hears its subtree
   - a lookup that returns the origin of an inherited value with it
   - fixes for what looked like bugs while reading: `setReadOnly(false,
     recursive: true)` sets the children to read-only, `visit(topDown:
     false)` ignores `where`, `findNode` with an absolute path fails from a
     deep node and at the root. Each is proven with a test first and fixed
     if the test fails
2. `gg_router` 4.0.0:
   - structure and position of the routes are kept in a `gg_tree`;
     `GgRouteTreeNode` becomes a view on a tree node without state
   - the routes can come from a given tree and are known before a widget
     is built; without a tree, one grows from the `GgRouter` widgets as
     before
   - the app says which nodes are routes, regions and overlays, so that
     `gg_router` learns no vocabulary of the shell
   - regions: several active paths in one tree and one URL, a history
     entry or none per region, deep links that only carry a query
   - URL segments can differ from the keys of the tree: `waterValves` is
     `water-valves` in the URL
   - a transition is told which node enters, which leaves, and in which
     direction; a route can lie over the one it was started from; a page
     keeps its widget state while it is animated
3. Spike: supply chain tick in a Flutter app and in widget tests. Done:
   nodes with the priority `realtime` produce within a few microtasks and
   without a tick, and widget tests settle

What must not break in `gg_router`: twelve packages depend on `^3.4.0`, and
the nightly maintenance moves them to a new major version on its own. What
they use is narrow and stays as it is:

- `GgRouteTreeNode.newRoot()`, `navigateTo`, `stagedChildPath`, `child`,
  `children`, `hasChild`, `findOrCreateChild`, `findOrCreateParam`,
  `stagedChild`, `stagedChildDidChange`, `isStaged`, `onChange`,
  `errorHandler`, `semanticLabel` and `json`
- `GgRouter`, `GgRouter.root`, `GgRouter.of` with `routeName`, `routePath`,
  `routeNameOfActiveChild`, `onActiveChildChange` and `node`
- `GgRouterDelegate`, `GgRouteInformationParser`, `GgNavigationPage`,
  `GgNavigationPageRoot`, `GgPopoverRoute`, `GgRouteChangeBuilder` and the
  animation widgets
- the format of the saved state: `json` keeps reading and writing it, so a
  state saved by version 3 still opens

The existing tests of `gg_router` stay green without being rewritten; that
is the proof. The tests of the two heaviest users, 76 and 193 of them,
were run against the new version on 2026-12-23 and pass without a change.

`gg_tree_expressions` and `supply_chain` are used as they are.

Then the prototype:

4. Scaffold the Flutter app (web, macOS, iOS) with `shadcn_ui`, the
   libraries and `supply_chain_flutter`; checks switched off
5. `ui_tree`: schema, texts, validation, rule book for the defaults by kind
6. `shell`: slots, actions, live rents and the resolver, as pure Dart
7. `navigation`: what is left above `gg_router`: deep link to a place
8. `tree_supply`: one generic change node per tree, filters, value nodes
   and sinks between tree and supply chain; `supply`: the shell scope
9. `widgets`: ears, header, toolbar, footer, outlets, transitions
10. `app`: `AppModule`, mounting, bootstrap; the home of the garden planner runs
11. Plant library: region for the plantings, region for the area, element
    help
12. `workflow` and `undo` as recorded changes of a subtree; watering
    plans with workflow, child workflow and dialog
13. Settings overlay with languages; `search`
14. Inspector
15. Control from outside: elements with kind and value, bound controls,
    screen document, commands with answers, "settled"; a script completes
    the workflow without touching a widget
16. Guideline `doc/en/guides/app-shell-guide.md`: how to build an app on the
    shell and the package cut; update the architecture with what the
    prototype has shown
17. README, blog posts; review when Gabriel starts it

## Open questions

None. Gabriel went through the plan with Claude station by station and
confirmed it on 2026-12-23.

## Decisions

Made by Gabriel on 2026-12-23:

- **Library changes are part of this ticket.** What `gg_router`, `gg_tree`
  and `supply_chain` lack is built into them now, not in follow-up tickets
- **The checks are switched off for the prototype** with the configuration
  option `gg` offers for it; the libraries keep theirs
- **Bugs found in `gg_tree` are fixed in this ticket**, not only written
  down
- **`gg_router` moves onto `gg_tree`** and is published as a major
  version. It no longer keeps a tree implementation of its own; the UI tree
  is the tree it navigates on
- **The navigation state lives in the tree**: active child, last visited
  child and parameters are data of the `gg_tree` nodes, under one key that
  only `gg_router` writes. `GgRouteTreeNode` keeps no state of its own

- **How the ticket is worked**: without stopping, with a report at four
  points — after the two libraries, when the shell runs with home and
  plant editor, after workflow and undo, and at the end. A commit after
  each of them; push and review only when Gabriel says so
- **Checks of the prototype**: tests and `pana` off, analysis and
  formatting on. `gg` only knows all or nothing, so
  `can.commit.checks` is `false` in `.gg/gg_rc`, and analysis and
  formatting are run by hand before a commit
- **The example is neutral**: the demo plans a garden. It must not show what
  the shell is built for, because this repo is public
- **Platforms**: web, macOS and iPhone landscape; checked on web
- **The repo gets the DNA layers it needs.** Chosen by Claude:
  `dna_ggsuite` for code, tests and checks, `dna_plan` for the project
  management part
- **Not in this ticket**: the MCP server and its channel to the app, moving
  the new parts into packages of their own, and moving the
  packages that use the libraries to what is new

Made by Claude, say so if it should be different: plan and guideline are
written in English only, like the guides of the other repos. The package
names `gg_shell_core`, `gg_undo` and `gg_shell` are placeholders until the
guideline is written.

## Result

Everything under *What the prototype shows* is built. The shell and the
apps are covered by tests; the inspector, the phone frame and the entry
points are not. Differences to the plan are in the
[architecture](../architecture/architecture.md#what-the-prototype-has-corrected),
the way to the real shell is in the
[app shell guide](../../../../doc/en/guides/app-shell-guide.md).

Checked by hand: web in the browser, iOS in the simulator of an iPad, and
the home page in the simulator of an iPhone. macOS is built, but not looked
at.

## Review

Reviewed on 2026-12-23, before the push, by four reviewers reading
`gg_tree`, `gg_router`, the core of the prototype and its widgets and apps.
What they found was fixed in the same ticket, each fix with a test:

- `gg_tree`: 14 findings, among them seven errors in the reports of
  changes. Fixed but one: `Tree.fromJson` takes no key validator
- `gg_router`: 20 findings in the code for given trees, the history of the
  browser and the outlet. All fixed; its tests grew from 258 to 316
- Prototype: about 50 findings. The main ones are listed in the
  [architecture](../architecture/architecture.md#what-the-review-has-corrected)

Left open on purpose, and listed in the
[app shell guide](../../../../doc/en/guides/app-shell-guide.md#know-what-is-open):
unmounting and one language of the outside per remote.

Not met, although a requirement asks for it:

- `req-shell-007` names four screenshots of the ticket. They show the click
  dummy and are not in this repo
- `req-auto-006`: search hits and a filtered list are shown by widgets and
  are not part of `screen`
- `req-int-004`: macOS was built, never looked at; an iPhone only at its
  home page

## Not yet

- Save the app data, e.g. one file per outermost planting
- Connect the back button of Android
- Build the MCP server and its channel to the app
- Move the folders into packages: done with ticket
  [002](002-cut-the-app-shell-into-packages.md)
