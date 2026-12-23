<!--
@license
Copyright (c) inlavigo

Use of this source code is governed by terms that can be
found in the LICENSE file in the root of this package.
-->

# Cut the app shell into packages

## Motivation

- The prototype has shown that the idea holds: one tree describes the surface,
  and the shell follows it. As folders of a prototype nobody else can use it
- A second app with a frame of its own shall run on the shell, use the ready
  controls, and show several shells at once

## Strategy

- Walk through the cut station by station before any code moves
- Prepare everything inside the prototype first, with its tests green after
  each step. Move the code only then, unchanged
- Give each package tests with a small garden of its own. What needs the whole
  demo stays here as a test of all packages together

## Five packages

- `gg_tree_undo` and `gg_tree_supply_chain` know nothing of a shell and are of
  use without one
- `gg_shell_core` is the shell without Flutter, `gg_shell` adds modules, pages
  and navigation, `gg_shell_shadcn` draws
- The demo is what is left in `lib/src/apps`

```mermaid
flowchart BT
  U[gg_tree_undo] --> C[gg_shell_core]
  T[gg_tree_supply_chain] --> C
  C --> S[gg_shell]
  S --> H[gg_shell_shadcn]
  H --> P[demo]
```

## What had to change before the cut

- The frame and the controls asked for by a look, instead of being built in
- Colors and type became values, icons are registered by the apps
- Each shell got a scope of its own, and a view that owns no address
- Texts can have any language, those of the shell included
- All keys of the schema became constants

## What was found on the way

- The router took everything below a layer out of use. A place that lets
  touches through needed a small addition to `gg_router`
- A saved position that was damaged could keep the shell from starting
- The core could not be used without a router. Reading the position now needs
  the tree only
- Libraries were listed as layers of the DNA, so its test had failed

## Dependency updates

- `gg_router` can let a layer keep in use what lies below it

## Open Points

- Settings are not saved, and the back button of Android is not connected
- There is no server yet that offers the shell to an AI
- The look has no light theme
