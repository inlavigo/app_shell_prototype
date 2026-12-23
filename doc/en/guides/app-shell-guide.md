<!--
@license
Copyright (c) inlavigo

Use of this source code is governed by terms that can be
found in the LICENSE file in the root of this package.
-->

# App Shell Guide

How to build an app on the app shell, which rules it has to keep, and which
packages the shell consists of. The demo in this repo follows every rule given
here. The reasons are in the
[architecture](../../../pm/en/2026-Q4/architecture/architecture.md).

## Know the model

One tree describes the whole surface. Three libraries work on it:

```mermaid
flowchart LR
  U[(URI)] <--> R[gg_router<br/>moves the user]
  R -- position --> T[UI tree in a gg_tree<br/>places, texts, position, app data]
  T -- changes --> S[supply_chain<br/>derives, processes]
  S -- results --> T
  S -- slots --> C[shell<br/>corners, header, toolbar, footer]
  T -- values --> V[views and controls]
  O[outside: script, MCP server] <--> S
```

- A **place** is a node the user can be at. A **region** is a node whose
  children have a position of their own. An **element** is a node for one
  control
- A place **rents** the slots of the shell: `navLeft`, `navRight`, `icon`,
  `title`, `subtitle`, `toolbar`, `toolbarGlobal`, `search`, `help`
- The shell asks all active places, the most specific first. The first one
  that has something for a slot gets it as a whole

## Decide where something belongs

| You have                                      | It belongs in                       |
| --------------------------------------------- | ----------------------------------- |
| a page, a step, a dialog, a text, a help text | UI tree, description                |
| which page is open, which planting is chosen  | UI tree, key `route`                |
| a setting the user makes                      | UI tree, key `values`               |
| a tree of things, e.g. plants in a bed        | UI tree, as nodes with `values`     |
| a slot value only a running view knows        | UI tree, key `live`                 |
| something computed from settings              | supply chain node                   |
| a chain of processing, realtime events        | supply chain nodes                  |
| a level, a position, an event                 | supply chain, never the tree        |
| what a button does                            | an action, registered under an id   |
| the state of a scroll view or a text cursor   | the widget                          |

## Build an app

**Add the packages** `gg_shell`, `gg_shell_core` and a look, e.g.
`gg_shell_shadcn`.

**Create a module.** It is a class extending `AppModule` with a key and a
`buildUiTree()`. `water_taps_module.dart` is the smallest example.

**Describe the places** with the functions of `Ui`. Say only what differs
from others of the kind; the rest comes from the rules in `ui_rules.dart`:

```dart
Ui.workflow(
  'setup',
  label: text('Set up the plan', de: 'Plan einrichten'),
  steps: [
    Ui.step(
      'name',
      label: text('Name'),
      question: text('What is it called?', de: 'Wie heißt es?'),
      help: text('Without a name you cannot go on.', de: '…'),
      status: 'stepReports',
      children: [
        Ui.textField('name', label: text('Name'), value: '#setup/name'),
      ],
    ),
  ],
);
```

**Leave out the view** if a list of controls is enough. `ElementPage` builds
it from the elements. Write a view only for what lists cannot show, and put
`ElementControl` or `ElementList` into it.

**Give a view its texts** with `texts` of its place, and read them with
`UiNode(place).textNamed('name')`. A view has no text of its own: what is
not in the tree is neither translated in one place nor read by the outside.

**Register** views, actions and searches in the getters of the module, under
short ids. Mounting makes them unique: `pause` becomes `plantings:pause`.

**Bring your icons** with the getter `icons`. Their ids hold for the whole app
and get no prefix on mounting, so put the name of the app in front, e.g.
`waterTaps.droplet`. An id of the look can be replaced that way.

**Bring kinds of controls** the look does not have with the getter `controls`:
a check that says which values are allowed, and a builder that draws it.

**Offer an action** by renting it for a slot or by a `Ui.trigger` on a page.
The shell runs an action only where it is offered, and gives it the place
that offers it.

**Process in `onMount`.** Add supply chain nodes there, and only for what
is processed.

**Mount it** in its host with `Mount(module, at: 'place', inputs: {…})`, and
give it an entry point of its own with `HostModule`.

**Check it** with `UiCheck` in a test. It finds missing English texts,
unknown actions, values nobody owns, and regions with the same name.
`missingInLook` finds icons and controls the look cannot draw.

**Run it** with `ShellApp(runtime: ShellRuntime(module), look: …)`.

## Change how it looks

- Give `ShadcnLook` a `ShadcnShellTheme` for other colors and another type.
  Name only what differs. The theme can change while the app runs
- Extend `ShadcnLook` and override `buildFrame` for a frame of your own. The
  controls stay
- Extend `ShellLook` for a look that shares nothing with it
- Read colors and type in a view from `context.shellTheme`

## Put a shell into another app

- Use `ShellView` instead of `ShellApp`. It owns neither the address of the
  platform nor the back button nor the window, and reports its position with
  `onUriChange`
- Give each shell a `ShellRuntime` of its own. With a common `parentScope`
  give each another `scopeKey`, and with a common storage each another `name`
- The escape key goes to the shell with the focus

## Show what is behind a place

- Give a dialog or a child workflow `showsBehind: true`. What is behind it
  shows through and can be touched; places below it do not inherit that
- Mind that only free areas let a touch through. Cards, buttons and lists
  take it, and so does a view of your own that fills the page

## Add a language

- Give a text in any language: `text('Watering', de: 'Bewässerung', more:
  {'zh': '浇水'})`
- Give the shell its own words with `texts: ShellTexts({…})` of the
  `ShellRuntime`. What is missing is shown in the next language of the user,
  English at last

## Keep the rules

### In the UI tree

- Store JSON only. Refer to icons, actions and views by id
- Give every text at least in English. Give a name the user has typed as a
  plain string
- Rent a slot as a whole, and empty it with `false`
- Never write `route`; navigate instead. Never write `live` from an app,
  except with `LiveRent` and `setLive` on places of your own
- Change nodes in place. A node that is replaced loses its position and its
  history
- Change app data with `shell.edit(…)` only, otherwise it cannot be undone

### In views

- Take every text from the tree with `context.text(…)`
- Keep no state that somebody else could want to read or change
- Navigate with `shell.navigate(path)`, never with a `Navigator`
- Put a `HelpTarget` around everything that has a help text of its own
- Offer a value or an action for every gesture

### In apps

- Never rent `toolbarGlobal`, and never offer a way out of the app. That is
  up to the host
- Name what you need from outside as an input. Never use the path of
  another app
- Import nothing from another app but its module, and that only to mount it
- Import the packages of the shell by their public API only

`test/architecture_test.dart` fails when the import rules, the texts or the
state rule are broken.

## Say where a value lives

An element names its value as `owner#path`:

| Reference                | The value belongs to                            |
| ------------------------ | ----------------------------------------------- |
| `#setup/name`            | the next place above that has `values`          |
| `@planting#supply/valve` | what is chosen in the region `planting`         |
| `>taps#…`                | what the host has connected to the input `taps` |

A value the owner does not have is inherited from the nodes above it. The
control shows where it comes from, writing overrides it, removing it brings
it back. No code is needed for that.

- While nothing is chosen in a region, a value of that region belongs to
  nobody and cannot be set
- Let a choice offer the nodes of an input with `optionsFrom: '>taps'`
  instead of importing the options from another app

## Use regions

- Add a region when two things are chosen independently. Do not add one for
  pages that replace each other
- Give a region a name that no other region open at the same time has. It
  becomes the query parameter:
  `/plantings/editor?planting=vegetables&area=watering`
- Set `keepsHistory: false` where the user selects rather than opens, so
  that going back in the browser does not walk through every selection
- Set `priority` when two regions of a place rent the same slot
- Use `isOverlay: true` for what lies over everything, like the settings

## Use workflows

- Start a child workflow by navigating to a `Ui.workflow(…, isChild: true)`
  or a `Ui.dialog(…)` below the step
- Report whether a step is complete with a node of the type
  `Map<String, StepReport>`, by the path of the step. Give `blockedBy` as
  long as the user must not go on; the shell dims the button and shows the
  reason
- Skip a step with `onlyIf`
- Keep what is entered in a child workflow as a draft, and use `onConfirm`
  to make something of it. Cancel takes back everything, confirm makes it
  one step of the history below
- Create the draft with `onStart`, not in the action of the button that
  opens the workflow. A link or a search hit opens it as well
- A workflow can be confirmed when none of its steps reports `blockedBy`,
  wherever the user is
- A value can hide the step the user is at. The router then looks again and
  leads on to a step that is there

## Use undo

- Give a place `undo: true` and it keeps a history. `undo` and `redo` in its
  toolbar use it
- A change goes into the history of the next such place above the changed
  data, not to where the user is. Data without such a place above them
  cannot be undone
- Change app data with `shell.setValue` or inside `shell.edit`. Whatever
  fails in an edit is taken back as a whole

## Connect the supply chain

- Create nodes with `addTo(scope)`. It sets the priority `realtime`. A node
  with the default priority waits for a tick, and the shell has none
- Read app data with `UiSupplyChain.addValue`, write to it with
  `UiSupplyChain.addSink`, and hold changes back with
  `TreeSupplyChain.addFilter`
- Never create a node per node of the tree. The garden planner of the prototype has
  113 nodes in the tree and 44 in the supply chain, 32 of which are the
  interface of the shell
- Never write to a node or to the tree while a node produces. Schedule a
  microtask

## Control it from outside

Everything goes through the scope `shell`. `ShellRemote` shows how, and
`WateringScript` of the demo operates the app with nothing but it:

| An MCP server offers | It uses                                             |
| -------------------- | --------------------------------------------------- |
| resource `screen`    | `shell/screen`: slots, places, elements with values |
| resource `ui-tree`   | `shell/uiTree`                                      |
| tool `navigate`      | `shell/navigation/request`                          |
| tool `run`           | `shell/actions/run`                                 |
| tool `set-value`     | `shell/values/set`                                  |
| the answer to a tool | `shell/log`, by the id of the command               |
| waiting after a tool | `shell/settled`                                     |

- Only what the screen offers can be run: the actions in the slots and the
  buttons of the pages in `screen`. While a question waits, only
  `prompt.yes` and `prompt.no`
- Send one command and wait for its answer before the next one, as
  `ShellRemote` does. The shell carries out one command per turn, so each
  one meets what the one before has changed
- Limit it with `shell.access`: read only, or a list of actions. The list
  holds for running actions; opening places and setting values stay
  possible unless it is read only
- Give an action that destroys something a `confirmation`. It then answers
  with a question, which is answered by `prompt.yes` or `prompt.no`
- Mind that the outside can answer the question itself. Leave `prompt.yes`
  out of the allowed actions when a person has to do it

## Know the packages

```mermaid
flowchart BT
  U[gg_tree_undo] --> C[gg_shell_core]
  T[gg_tree_supply_chain] --> C
  C --> S[gg_shell]
  S --> H[gg_shell_shadcn]
  H --> A[your app]
```

| Package                | Holds                                                            | Flutter |
| ---------------------- | ---------------------------------------------------------------- | ------- |
| `gg_tree_undo`         | undo and redo of changes of a tree                               | no      |
| `gg_tree_supply_chain` | the bridge between a tree and the supply chain                   | no      |
| `gg_shell_core`        | schema of the UI tree, slots, actions, workflows, search, control from outside | no |
| `gg_shell`             | modules and mounting, navigation, `ShellApp`, `ShellView`, the interface of a look | yes |
| `gg_shell_shadcn`      | the look: frame, controls, tiles, theme, icon helpers            | yes     |

- Add code to the lowest package that can hold it. What needs no Flutter goes
  to `gg_shell_core`, what draws goes to the look
- Each package keeps the rules between its folders in its own
  `test/architecture_test.dart`
- An MCP server, a package `gg_shell_mcp` on `gg_shell_core` with the table
  above and a channel to the app, is not built yet

## Know what is open

The shell leaves these open on purpose:

- **Saving app data.** Position and parameters are saved, `values` are not.
  The plantings need one file per outermost planting, without `route` and `live`
- **Large trees.** Resolving the slots takes 0.15 ms here. The search walks
  the whole tree and needs an index for many thousand nodes
- **A single writer.** Nothing stops an app from writing into the part of
  another one. Checking the owner in `shell.edit` would
- **Unmounting.** An app that is mounted while the host runs is never taken
  out again: undoing "new watering plan" leaves its app for the taps and
  its scope behind. Mounting has to follow the tree in both directions
- **The language of the outside.** `outsideLanguage` is one node. Two
  remotes that read different languages change it for each other
- **An input that is not connected.** It resolves to an input of the same
  name further out, if there is one, instead of failing
- **Android.** The back button is not connected. It should do what
  `shell.escape()` does, then go up
- **`Navigator`.** There is none, so `showDialog` does not work. Popovers of
  `shadcn_ui` do

## Know the traps

- Name an icon of a font where you register it, as `fontIcon(LucideIcons.x)`.
  Flutter leaves out icons that are not named in the code
- Call `usePathUrlStrategy()` before the binding is initialized, and keep
  one instance of the route parser. Otherwise a deep link gets lost at the
  start
- The server of `flutter run -d web-server` does not start the app at a
  deep link. Use `flutter build web` and `dart run tool/serve.dart`
- Streams stay in the zone they are created in. In widget tests create the
  runtime inside the test, not in `setUp`
- Dispose the scopes of the apps before the ones of the shell, users before
  suppliers
- Compare products of supply chain nodes by content. A closure never equals
  the next one, so slots hold ids
