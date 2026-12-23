# Architecture of the app shell

Status: confirmed by Gabriel on 2026-12-23 after a walk-through, and built
in the prototype of the ticket
[build_app_shell_prototype](../tickets/2026-12-23-build-app-shell-prototype.md).
This file describes what was built. What differs from the confirmed plan is
listed [at the end](#what-the-prototype-has-corrected). How to work with it
is in the [app shell guide](../../../../doc/en/guides/app-shell-guide.md).

## The idea on one page

There is one tree, and three libraries with one job each:

| Library        | Job                                                         |
| -------------- | ----------------------------------------------------------- |
| `gg_tree`      | holds the **UI tree**: what exists, what the shell shows where, where the user is, and the data of the apps that has the shape of a tree |
| `gg_router`    | moves in the tree: navigation, URL, deep links, page switching |
| `supply_chain` | processes: realtime chains, derived values, and the interface to the outside |

`gg_router` keeps no tree of its own. It navigates on the UI tree and
writes the position into it.

The line between tree and supply chain: **what is structured, set or
chosen lives in the tree** — the description, the position, live rents,
focus, the search text, and the data of the apps that is a tree, such as
the plantings of a garden with all their settings. **What flows or is computed lives in
the supply chain** — realtime values, the status of a step, the slots that
are shown. The supply chain is not built for trees that change their
shape; the tree is not built for processing. A
[bridge](#the-bridge-between-tree-and-supply-chain) carries values from the
tree into the supply chain and results back.

The shell owns nothing; it is a function of the tree:

```text
shell slots = resolve(UI tree with position, live rents and focus, languages)
```

```mermaid
flowchart LR
  T[UI tree<br/>gg_tree<br/>description + position]
  R[gg_router<br/>navigate, URL]
  U[(URL)]
  S[shell scope<br/>supply_chain]
  V[Views of the apps]
  C[Shell chrome<br/>shadcn_ui]
  X[Outside code<br/>scripts, remote, tests]

  U <--> R
  R -- writes the position --> T
  T -- bridge: values --> S
  S -- bridge: results --> T
  S -- navigation request --> R
  S -- slots --> C
  S -- positions, state --> V
  V -- navigate, write --> S
  C -- run action --> S
  X <--> S
```

A view never talks to the chrome and the chrome never knows a view. Both
only know the tree, the router and the supply chain. That is what lets apps
be plugged together.

## Vocabulary

- **Place** — a node of the UI tree the user can be at: an app, a page, a
  workflow, a step, a dialog
- **Element** — a node below a place for one control; it says what kind of
  control it is and where in the tree its value lives, carries a label and
  a help text and is found by the search, but is no route
- **Change node / filter / value node / sink** — the parts of the bridge
  between tree and supply chain: one generic node per tree reports its
  changes, filters pass them on, value nodes deliver a value, sinks write
  back
- **Region** — an independent navigation hierarchy: a node whose children
  have an active path of their own. The root is the `main` region
- **Slot** — a part of the chrome that can be rented: `navLeft`,
  `navRight` (the corner buttons), `icon`, `title`, `subtitle`, `toolbar`
  (the part a view fills), `toolbarGlobal` (the part at the far right),
  `search`, `help`
- **Action** — what a button does, registered under an id such as
  `nav.up`; the tree refers to the id, never to code
- **Live rent** — a slot value a mounted view writes at runtime under the
  key `live` of its own node; it is removed when the view leaves
- **App module** — an independent unit that brings a part of the UI tree,
  its views, its actions and its part of the supply chain
- **Workflow / step** — a place whose children are its steps, in order
- **Child workflow** — a workflow started on top of a place; it lies over
  what is behind it and has a progress bar of its own
- **Dialog** — a child workflow with a single page
- **Undo scope** — a place that owns a history of its own

## The UI tree

One `Tree<Json>` for the whole app. The data of a node is JSON only, so the
tree can be stored, compared, searched and tested without Flutter. Icons,
actions and views are referred to by id and found in registries.

```jsonc
// …/wateringPlans/southTerrace/setup — a workflow. The corner buttons and
// the progress bar come from the rules for its kind
{
  "kind": "workflow",
  "label": { "en": "Set up the plan", "de": "Plan einrichten" },
  "toolbar": ["undo", "redo"],
  "crumb": false
}
// …/setup/waterValves — a step
{
  "kind": "step",
  "view": "wateringPlans:valves",
  "label": { "en": "Valves", "de": "Ventile" },
  "question": { "en": "Which valves are opened?" },
  "help": { "en": "Every valve that is switched on opens." },
  "status": "stepReports",
  "onlyIf": { "path": "setup/source", "value": "valves" }
}
// …/waterValves/dripLine — a dialog on top of the step, with app data
{
  "kind": "dialog",
  "label": "Drip Line",
  "subtitle": { "en": "Valve settings", "de": "Ventil-Einstellungen" },
  "undo": true,
  "values": { "isEnabled": true, "valve": { "number": 1 } }
}
// …/dripLine/number — an element
{
  "kind": "element",
  "control": "choice",
  "options": [{ "value": 1 }, { "value": 2 }],
  "value": "#valve/number",
  "label": { "en": "Valve number", "de": "Ventilnummer" },
  "help": { "en": "The number is printed on the valve.", "de": "…" }
}
```

The kinds are `app`, `page`, `workflow`, `step`, `dialog`, `item` (a place
that is chosen and not opened, such as a plant), `region`, `element` and
`data` (app data that are no part of the navigation).

A node carries four kinds of data, kept apart by their keys:

- the **description** shown above, written by the app module that owns the
  node
- the **position** under the key `route`, written by `gg_router` only: the
  active child, which also is the last visited one of a branch that is not
  active, and the parameters of the route
- the **app data** under the key `values`: the settings of a planting,
  the setup of a watering plan. They are what undo records
- the **live data** under the key `live`, which only hold while the app
  runs and are never saved: slot values only the running view knows, e.g.
  "the right button is stop now" during a test run, the focus, the steps
  that were visited, a question waiting for an answer

```jsonc
// …/plantings/editor/planting — a region, with its position
{
  "kind": "region",
  "route": { "active": "vegetables" }
}
```

Rules of the schema:

- **Keys** are camelCase identifiers, as `gg_tree` demands. The URL segment
  of a place is its key in kebab case: `waterValves` → `water-valves`
- **Nobody but `gg_router` writes `route`.** The tree cannot enforce that;
  the router checks what it reads and repairs a position that is not valid
- **Texts** are maps of language code to string; `en` is mandatory. A text
  may hold placeholders: `{label}` is the label of the active place,
  `{self}` the label of the node that defines the text, `{crumbs}` the
  labels from the defining node down to the active place, and any other
  name a value of the active place, e.g. `{collection}`
- **A slot is atomic**: the nearest definition wins as a whole. Nothing is
  merged, so a child never ends up with its own icon and a parent's action.
  `false` empties a slot, because `null` means "not set" in `gg_tree`
- **App data that is a tree is part of the tree.** The garden is the
  subtree below the region `planting`: a planting is a node, its settings are
  the `values` of that node, and a setting a planting does not have is
  inherited from the planting above. It is meant to be saved on its own, one
  outermost planting per file, without `route` and `live`; the prototype does
  not save it yet. The watering plans are such subtrees too
- **A subtree is changed in place, never replaced**, because position and
  live rents live in its nodes
- **One tree, one position.** The same subtree cannot be shown twice with
  two positions; an app that is needed twice is mounted twice
- **Defaults by kind** come from a rule book of `gg_tree_expressions`: "a
  dialog has cancel and OK", "the first step of a child workflow has
  cancel", "the last step has confirm". A place states
  only what deviates. The rule book could carry variants by context as
  well, e.g. a compact toolbar on a phone; the prototype has none
- **Elements are nodes** of the same tree, not a list in the data of their
  place: they inherit, have a path and are found by the search. The router
  skips them by their `kind`
- **The tree is written in Dart.** Each app module builds its subtree with
  small helpers such as `Ui.step(…)` and `Ui.dialog(…)`, which gives type checks
  and renaming by the IDE. What comes out is plain JSON and can be exported

Confirmed by Gabriel on 2026-12-23: atomic slots, elements as nodes,
defaults from the rule book, the tree written in Dart.

## Regions: several hierarchies at once

A region is the answer to "several navigation trees in parallel". The model
is a state chart: the children of a place are alternatives, the regions of a
place are parallel.

```text
garden                                   main region
├─ plantings              app            /plantings
│  └─ editor              place          /plantings/editor
│     ├─ planting         REGION         ?planting=vegetables/herbs/basil
│     │  └─ vegetables ─ herbs ─ basil   (generated from the app data)
│     └─ area             REGION         ?area=water-supply
│        ├─ overview, display, waterSupply, layout, care, …
├─ wateringPlans          app            /watering-plans
│  └─ southTerrace ─ setup ─ waterValves ─ dripLine
├─ settings               REGION overlay ?settings=language
└─ handsOn                REGION overlay ?hands-on=hose
```

- A region is a node of the same tree. Every node stores its active child
  under `route`; the active path of a region is the chain of these children
- A region is **active** while the place it hangs on is active. An inactive
  region keeps its position in its nodes, so returning to the plant editor
  shows the same planting and area
- A region need not switch pages. `planting` only says which planting is
  selected; the tree view shows all of them. `area` switches pages.
  Navigation state and page switching are two things
- An **overlay** region lies above the content; it is closed when its path
  is empty

### The URL

The main region is the path, every other active region one query
parameter named after the region:

```text
/plantings/editor?planting=vegetables/herbs/basil&area=water-supply
/watering-plans/south-terrace/setup/water-valves/drip-line
/plantings/editor?settings=language&planting=vegetables&area=overview
```

A deep link is this URL. A link to *one* place is computed from its path in
the UI tree: the segments up to a region node go to the region above, the
rest to the region — all other regions stay where they are. Only overlays
that would cover the place are closed. That is how the search and outside
code navigate without knowing regions.

Whether moving within a region adds an entry to the history of the browser
is up to the region: opening an area does, choosing a planting does
not.

## Resolving the slots

The active places of all regions are put into one ordered list, most
specific first:

1. overlay regions, the topmost first
2. the places of `main`, from the active one up to the root. Right before
   each of them come the regions that hang on it: by their `priority`, else
   in the order they are declared. So a region is more specific than the
   place it hangs on, and less specific than the pages below that place
3. inside each region the same holds: from its active place up to the
   region node

For each slot the first entry that defines it wins. An entry defines a slot
by its `live` data, else by its own data, else by the rule for its kind.

Whether a button can be used right now belongs to its **action**, not to
the slot: `workflow.next` asks the step whether it is complete. A button
that cannot be used is dimmed, and a tap on it says why.

Two regions of one place therefore share the chrome without knowing each
other: in the plant editor the `planting` region sets title, subtitle, icon and
toolbar, the `area` region sets `navLeft` and the help. Opening the settings
puts their region on top, and X or back belong to them until
they close.

The same list answers three more questions:

- **Help** — the focused element first, if it lies below an active place
- **Undo** — the first entry with `"undo": true` owns the undo and redo
  buttons. A child workflow always has a history, so that it can be
  cancelled
- **Actions** — only what this list offers can be run: an action a place
  rents for a slot, or a button on a page that is shown. While a question
  waits, only its answers are offered
- **Transition** — the entering place says how it comes in

## Workflows, child workflows and undo

- A **workflow** is a place whose children are its steps, in order. Back
  and next walk the siblings
- The **status of a step** — current, done, problem, pending — is a supply
  chain node of the app, since only the app knows whether a step is
  complete. Without it a visited step counts as done
- A step may have a **condition**, e.g. "only with valves". While it does not
  hold, the step is skipped and has no dot
- A tap on the dot of a done or problem step jumps to it; steps not
  visited yet cannot be jumped to
- A **child workflow** is a workflow below the place that starts it, marked
  `"presentation": "modal"`. Its depth in the tree is the stack: a child
  workflow below a step of a child workflow is a flow on a flow, and the
  URL just gets longer
- A **dialog** is a child workflow with a single page

The corner buttons follow the position in the flow:

| Position      | `navLeft`                        | `navRight`      |
| ------------- | -------------------------------- | --------------- |
| first step    | child workflow: X, cancel; else: back, leaves the workflow | arrow, next |
| steps between | arrow, back                      | arrow, next     |
| last step     | arrow, back                      | check, confirm  |
| dialog        | X, cancel                        | check, confirm  |

The progress bar follows the same nesting: a workflow with more than one
step rents the subtitle with its own dots, so a child workflow shows its
own progress and not the one of the workflow below. A dialog has one page
and should bring a subtitle of its own; if it rents none, the subtitle of
the workflow below is shown.

Cancel exists on the first step only. From a later step the user walks
back with the arrow; on a desktop the escape key cancels from any step.

The transition belongs to the node that enters or leaves:

- a child workflow slides **vertically over** what is behind it when it
  starts, from the bottom or from the top as it declares, and back the same
  way when it ends. What is behind stays where it is
- its steps slide **horizontally**, in the direction of travel, like the
  steps of any workflow

Undo:

- **Undo scopes are transactions along the tree.** Entering a place with
  `"undo": true` opens a scope. `flow.cancel` rolls it back, `flow.confirm`
  commits it as one step of the scope below. Leaving a child workflow in
  another way, e.g. by a deep link, commits it as well, so nothing that was
  entered gets lost. A scope lives as long as its
  data, not as long as its view, so each place keeps its history while the
  user is elsewhere
- What is undone are the **recorded changes of a subtree**: the data of a
  place lives in the tree, every change is reported with its old and new
  value, and a history is the list of these changes. `route` and `live`
  are never recorded. Changes of one gesture, such as dragging a slider,
  are one step
- **A change belongs to the place its data are at**, not to where the user
  is: it goes into the history of the next place above the changed node
  that has `"undo": true`. While a child workflow or dialog is open, it
  goes into the history of that one, so that cancelling takes it back.
  Data no place keeps a history for, such as a global setting, cannot be
  undone
- An edit that fails half way is taken back as a whole
- A history lives while the app runs. It is not saved across a restart

Confirmed by Gabriel on 2026-12-23.

## Help and focus

- Every place and every element may have a `help` text. The footer shows
  the label in bold and the text behind it
- The **focus** is the path of the element the user touched last. It lives
  in the tree, under `live` of the root, like every other state of the
  surface. Only the shell writes it
- A `HelpTarget` widget around a control reports pointer down — without
  consuming the tap — and mouse enter to the shell; mouse exit restores the
  element that was tapped last
- Navigating clears the focus, so the help of the new place shows

## Languages and search

- The root lists the languages of the tree; the state holds the ordered
  languages of the user, e.g. `[de, en]`. A text is shown in the first
  language that has it; `en` is the last resort
- A text is read as a whole map and then picked by language. Reading
  `title/de` would climb to an ancestor's German text when the place itself
  has only English
- The **search is a slot** like the buttons. The search icon of the global
  toolbar opens a field in the header in place of the title. The header
  provides the field and the text, nothing else. The text is a parameter of
  the route and stands in the URL as `?q=…`; typing replaces the history
  entry instead of adding one
- **The tenant decides everything else**: what is searched, how the hits
  are shown and what a hit does. The plant library filters its own list
  with the text; an icon picker filters its icons. `false` switches the
  search off
- Nobody rents `search` by default. While no active place rents it, the
  header shows neither the search icon nor a field. A module that rents it
  at its topmost node has it on all its pages
- The **tree search** is a ready-made tenant a place can rent by name. It
  walks the tree and matches label, help and keywords in all languages of
  the user. The place that rents it sets what is searched — the whole tree
  or a part of it — and what a hit does; the defaults are the subtree of
  the tenant, a list of hits over the content, and opening the place of
  the hit with the focus on the element that was found

## Apps inside apps

```dart
abstract class AppModule {
  String get key;
  Tree<Json> buildUiTree();                // places, regions, elements, texts
  Map<String, PlaceBuilder> get views;     // view id → widget
  Map<String, ShellAction> get actions;    // action id → what it does
  Map<String, SearchTenant> get searches;  // search id → what a search does
  List<Mount> get mounts;                  // the apps in it, with their inputs
  Map<String, Tree<Json>> createInputs();  // what it needs when it runs alone
  void onMount(MountedApp app);            // adds its supply chain nodes
}
```

- **Mounting** hangs the subtree of a module below a place of the host,
  prefixes its view, action and search ids with the path it is mounted at,
  and gives it a supply chain scope of its own. The same module can
  therefore be mounted twice; each mount has a position of its own. An app
  can also be mounted while the host is running: every new watering plan
  gets the app for the water taps
- **A module knows nothing above itself.** It never sets what is global —
  the global toolbar, the way back out of the app. That is the host's.
  Mounted, it inherits these slots; started alone, it gets a small default
  host that sets them
- **Apps meet in the tree and in the supply chain only**, never in code.
  What a module needs from outside — the list of water taps, for example —
  it declares as a named input, and the host connects the input to a place
  in the tree when it mounts the module
- The prototype shows the tree `garden → {plantings, wateringPlans →
  {waterTaps}, waterTaps}`. The app for the water taps is there twice, in the
  settings and as a dialog of the watering plans. `wateringPlans` and
  `plantings` start alone from entry points of their own

## The supply chain interface

The position lives in the tree and is written by `gg_router`. A bridge
mirrors it into the supply chain and passes requests from there to the
router.

```text
tree
└─ changes                 source   revision and changes of the cycle
shell
├─ languages               source   [de, en]
├─ outsideLanguage         source   the language the outside reads
├─ navigation
│  ├─ uri                  derived  the full deep link
│  ├─ positions            derived  {main: …, planting: …, area: …}
│  ├─ activePlaces         derived  the ordered list of the resolver
│  └─ request              INPUT    [{id, target}]
├─ slots
│  └─ navLeft, navRight, icon, title, subtitle, toolbar, toolbarGlobal,
│     search, help         derived  what is shown in each slot
├─ origins                 derived  which place rents which slot
├─ workflow, undo, prompt  derived  steps, histories, a waiting question
├─ screen, uiTree          derived  documents, created when they are read
├─ actions/run             INPUT    [{id, action, place}]
├─ values/set              INPUT    [{id, element, value}]
├─ lastResult, log         source   the answers to the commands
└─ settled                 source   nothing is changing any more
apps                                one scope per app
```

- **Out:** every node is a supplier other nodes can depend on. Position
  and slots are read from the tree and cannot be written
- **In:** `navigation/request`, `actions/run` and `values/set` are the only
  inputs, so outside code drives the shell exactly like a user does.
  Each takes a list, so several commands at once do not overwrite each
  other. Each command carries an id, and the answer in `log` names it
- **One command per turn of the event loop.** So every command meets what
  the one before has changed, the supply chain included, and every answer
  can be read before the next one comes. Within an input the order is the
  one of the list. Whoever sends to several inputs waits for an answer
  before sending the next command; `ShellRemote` does that
- A command that cannot be read is answered with the reason and does not
  keep the ones after it from being carried out
- The chrome binds to `slots/*` with `supply_chain_flutter`; each slot is a
  node of its own and only the slot that changed is rebuilt. These are the
  only supply chain nodes of the surface; the controls of the views bind to
  the tree
- The resolver is a pure function wrapped by these nodes, so it is tested
  on its own, without widgets and without the supply chain

## The bridge between tree and supply chain

The tree is the master of structure and settings, the supply chain
processes. Neither library knows the other; the bridge is a part of its
own.

Supply chain nodes are expensive. The bridge therefore creates as few as
it can: never one per node of the tree, and none for the surface.

```mermaid
flowchart LR
  T[UI tree] -- one listener, once per cycle --> C[tree/changes<br/>generic node]
  C --> F1[filter: watering plans]
  C --> F2[filter: route, live]
  C --> V1[value: basil #supply/valve]
  F1 --> R[status of the steps]
  F2 --> S[slots of the shell]
  V1 --> P[processing chain]
  P --> K[sink]
  K -- writes a result --> T
```

- **One generic node per tree** reports what has changed: `tree/changes`,
  a source whose product is the revision of the tree and the changes of
  the cycle — which node, which key. One listener on the tree feeds it,
  once per cycle
- **Filter nodes** below it pass a change on or hold it back: by subtree,
  by key. A filter only produces when a change matches, so everything
  behind it stays asleep otherwise. What it delivers is the revision of
  the last change that matched
- **Value nodes** are filters that deliver a value: the effective value of
  a query at a node, inherited ones included. Whoever needs a value in a
  processing chain creates one, on demand. On a matching change it reads
  the tree again, so changes that were merged or missed never leave an old
  value behind
- **Back into the tree:** a sink is a leaf node that writes the product of
  its supplier into the tree, for results that are to be kept: a detected
  device, a value a weather station has set. Commands from outside come in
  through the one generic input `values/set`
- **The surface does not go through the supply chain.** A control reads
  and writes the tree directly and listens to the changes of its own node
  and key. Only the interface of the shell consists of supply chain nodes:
  32 in the prototype, however large the tree is
- **A processing chain exists where something is processed**, not for
  every node of the tree. The app decides for which plantings, creates
  their filters and value nodes in its scope, and they go with that scope.
  A value node keeps following its node when it is taken out of the tree
- **No loops, no storms.** A value is only written when it differs
- **What only flows stays out of the tree**: meters, positions of something
  that runs, streams of events. The tree holds what is set, not what streams

A control therefore binds to the tree: its element names a query, the
control shows the effective value, writing sets it at the node, removing it
brings the inherited value back. "Inherited from Herb Bed" comes from the
lookup that returns the origin with the value.

The bridge was built as a folder of the prototype first and is the package
`gg_tree_supply_chain` since its interface is proven. Confirmed by Gabriel on
2026-12-23, as are undo by recorded changes and keeping what only flows
out of the tree.

## Control from outside

The app is planned so that an MCP server can be built on it and an agent
operates everything a user can. The rule behind it: **what is neither in
the UI tree nor in a supply chain node does not exist.** A view keeps no
state and no text of its own.

What that adds to the model:

- **Every control is an element** of the tree, not only those with a help
  text. An element says what it is, what it accepts and where its value
  lives. The kinds are `toggle`, `choice`, `text`, `number` and `trigger`
- **A value is named as `owner#path`**: the next place above with app data,
  `@region` for what is chosen in a region, `>input` for what the host has
  connected
- **Controls are built from their element.** A small set of bound widgets
  — switch, choice, text field, number, button — takes label, help, value
  and limits from the element node and binds to the tree directly, without
  a supply chain node of its own. A view places them; it does not describe
  them a second time
- **A gesture is a shortcut, never the only way.** Dragging a slider sets a
  number, and a list is reordered by actions
- **A question is data.** An action that destroys something puts its
  confirmation into the tree. The outside reads it and answers it with the
  actions `prompt.yes` and `prompt.no`
- **Label and help are the description for the agent.** What lets a person
  explore the app tells an agent what a control is for

The interface is the supply chain, with products that are JSON only:

| For            | Node                 | Content                                    |
| -------------- | -------------------- | ------------------------------------------ |
| reading        | `shell/screen`       | one document: positions, slots, the elements of the active places with label, help, value, usable or why not |
| reading        | `shell/uiTree`       | the whole tree: every place and how to get there |
| commanding     | `navigation/request` | go to a place                              |
| commanding     | `actions/run`        | run an action                              |
| commanding     | `values/set`         | set the value of an element; checked against what the element accepts |
| answering      | `shell/log`          | success, or the reason a command was refused |
| waiting        | `shell/settled`      | state and transitions have come to rest    |

An MCP server maps these one to one: the two documents are its resources,
the commands and "wait until settled" are its tools. It reads the texts in
the language it asks for, whatever the screen shows. It runs outside the
app and reaches it over a channel that carries these nodes as JSON; the
channel and the server are not part of the shell.

Limits are part of the interface: an action can be marked as destroying,
outside control can be read-only or restricted to a list of actions, a sign
in the footer shows while it happens, and every command is logged.

## Who does what

What each library is the home for, and what this ticket changes in it.

| Concern                               | Home                   | Change in this ticket                                   |
| ------------------------------------- | ---------------------- | ------------------------------------------------------- |
| Structure of the routes               | `gg_tree`              | `gg_router` drops its own tree and uses a `gg_tree`      |
| Position: active child, parameters    | `gg_tree`, key `route` | moves from `GgRouteTreeNode` into the node data          |
| Change notification                   | `gg_tree`              | new: which node, which key, old and new value            |
| "Which node defines this value?"      | `gg_tree`              | new: a lookup that returns the origin with the value     |
| Lookup of a node by absolute path     | `gg_tree`              | fixed: `findNode` works from every node                  |
| Changing the order of nodes           | `gg_tree`              | new: `insertChild`                                       |
| Navigating, validating a position     | `gg_router`            | works on a given tree; routes are known before a widget is built |
| Several regions in one URL            | `gg_router`            | new: regions, one query parameter per region             |
| Deep link with only a query           | `gg_router`            | fixed: today a start URL without a path is ignored       |
| Save and restore                      | `gg_router`            | the `route` data of the tree, all regions at once        |
| Page switching with transitions       | `gg_router`            | new: `GgRouteOutlet`, takes pages, direction and layers from the tree |
| Overlay above a routed shell          | `gg_router`            | new: a region that is a layer; `GgPopoverRoute` stays for apps without a tree |
| Defaults by kind, variants by context | `gg_tree_expressions`  | none; used as it is                                      |
| Texts in several languages, search    | new, on `gg_tree`      | `gg_shell_core`: `ui_tree`, `search`                     |
| Derived shell state, outside API      | `supply_chain`         | none; used as it is                                      |
| Binding nodes to widgets              | `supply_chain_flutter` | none; `NodeNotifier` is used without the tick driver     |
| Undo as recorded changes of a subtree | new, on `gg_tree`      | `gg_tree_undo`                                           |
| Bridge tree ↔ supply chain            | new, on both           | `gg_tree_supply_chain`                                   |
| Slots, actions, live rents, resolver     | new package            | `gg_shell_core`: `shell`                                 |
| Workflow, dialog, step states         | new package            | `gg_shell_core`: `workflow`                              |
| Chrome widgets                        | new package            | `gg_shell_shadcn`                                        |
| Controls bound to elements            | new package            | `gg_shell` binds, `gg_shell_shadcn` draws                |
| Screen document, commands, answers    | new package            | `gg_shell_core`: `supply`                                |
| MCP server and its channel to the app | a package of its own   | not in this ticket; the interface it needs is            |

`gg_router` 4.0.0 is a major version. Its public API stays as far as it
can: twelve packages use it. `GgRouteTreeNode` is a view on a tree
node without state of its own. An app that hands over no tree
gets one that grows from the `GgRouter` widgets, as before.

What stays outside the tree is what is no data: error callbacks and the
marks that only live while a transition runs.

Not for `gg_router`: what a place shows. It knows paths, not titles.
Not for `gg_tree`: what a position means. It stores and reports; only
`gg_router` decides which position is valid.
Not for `supply_chain`: building trees. Its scopes follow the tree through
the bridge; nobody builds a second tree by hand.

## Packages

Since the ticket
[001](../tickets/001-cut-the-app-shell-into-packages.md) the shell consists of
five packages. The dependencies point one way:

```text
gg_tree_undo          histories of recorded changes      on gg_tree
gg_tree_supply_chain  change node, filters, values, sinks  on gg_tree, supply_chain
gg_shell_core         pure Dart                          on the two above
├─ ui_tree      schema, texts, values, rules, check      on gg_tree
├─ workflow     steps and their status                   on ui_tree
├─ search       search in all languages                  on ui_tree
├─ shell        slots, actions, resolver, commands       on ui_tree, workflow
├─ supply       the scope `shell`                        on shell
└─ automation   remote control                           on supply
gg_shell              the behavior, without a look       on gg_shell_core, gg_router
├─ navigation   the UI tree for the router
├─ app          AppModule, mounting, runtime, control    on navigation
└─ widgets      ShellApp, ShellView, ShellLook, pages    on app
gg_shell_shadcn       the look: frame, controls, theme   on gg_shell, shadcn_ui
app_shell_prototype   the demo: garden, plantings, watering plans, water taps,
                      and what only it needs: inspector, phone frame, script
```

What the packages hold is told in the
[app shell guide](../../../../doc/en/guides/app-shell-guide.md#know-the-packages).

### Behavior and look

`gg_shell` decides, a look draws. `ShellLook` has a method for the app widget,
the frame and a place without a view, and one builder per kind of control. A
control gets a `ShellControl` with label, value, limits and the way to set it,
and knows neither the tree nor the help. So a second app with a frame of its
own overrides one method and keeps all controls.

### What the cut has changed

- **The router lets a layer keep in use what lies below it.** A place says so
  with `showsBehind`; `gg_router` got `coversBelow` for it
- **Each shell has a scope of its own.** Two shells in one parent scope would
  have created the same nodes
- **The position is read from the tree alone**, by `UiPosition` in the core.
  The router adds the way to change it. So the core can be used and tested
  without a router, with `TreeNavigation`

## What the prototype has corrected

- **App data has a key of its own**, `values`. Without it the settings of a
  planting would mix with its description, and undo could not tell them apart
- **No tick is needed.** Nodes with the priority `realtime` produce within a
  few microtasks. The shell runs without `ScmTickDriver`, and widget tests
  settle. The price: *every* node must have this priority. A single one
  waiting for a tick keeps a timer of the supply chain running
- **The router has an outlet of its own.** `GgRouter` needs its routes
  listed and builds a page anew when an animation starts and ends.
  `GgRouteOutlet` takes the routes from the tree and keeps the pages
- **Focus and search text are no nodes.** Both are in the tree already, and
  what they lead to is in `slots/help` and `slots/search`
- **Inputs take lists of commands.** With a single value, the second of two
  commands given at once would have replaced the first
- **Opening a place closes the overlay that covers it.** Found by the
  script: it opened a page and still read the settings on the screen
- **A confirmation is data and no place.** It has no address and must not be
  opened by a deep link

## What the review has corrected

A review of the finished prototype on 2026-12-23 found errors that the tests
of the single features had not shown. What it changed in the design:

- **An action runs only where it is offered.** Before, an id was enough to
  run any action at any place
- **A child workflow prepares itself.** `onStart` runs whenever it opens.
  Before, only the button that started it created the draft, and a link or
  a search hit leading into it failed
- **A workflow is finished only when all its steps are complete**, not only
  the one the user is at
- **A history belongs to the data**, see [above](#resolving-the-slots).
  Before, a change went to the place the user was at, so a setting changed
  in an overlay could be undone on the page below it
- **A value needs somebody it belongs to.** While nothing was chosen in a
  region, a value was written to the region itself, and every node in it
  inherited it
- **Commands are carried out one per turn.** Before, a command could meet a
  status of the supply chain that was older than the command before it
- **A search hit leads to a place that shows it.** Data of an app are found
  at the places that list them, and a step that is skipped is not found
- **The texts of a view are in the tree**, under `texts`, and the texts of
  the shell itself in one file. Before, some views had texts of their own,
  which the outside could not read
- **What only the demo needs lies with the demo.** The inspector, the phone
  frame and the script left the folders that become packages

## Known traps

- `GgRouterDelegate` builds no `Navigator`: `showDialog` and widgets that
  need one fail below it, and the Android back button is not handled
- A supply chain product that holds a closure is never equal to the next
  one. Slots therefore carry action ids
- A root scope of `supply_chain` cannot be disposed. The runtime disposes
  the scopes it has created below it
- The status of a step is computed in the supply chain, some microtasks
  after the data. Code that changes a value and asks in the same breath
  gets the old status; commands from outside do not, see
  [above](#the-supply-chain-interface)
- `gg_tree` keys allow no hyphen and no leading digit. Names from data are
  turned into keys; the label keeps the real name
