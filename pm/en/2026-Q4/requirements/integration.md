# Integration

How the shell fits into an app: state management, apps inside apps, and
what this ticket delivers.

Goal of all requirements here:
[app shell architecture](../goals/app-shell-architecture.md).

## req-int-001: Navigation is readable through the supply chain

- Status: accepted
- Priority: must
- Statement: The position of every navigation hierarchy and the state of
  the shell are available as `supply_chain` nodes
- Why: stated by Gabriel on 2026-12-23 — the supply chain is the main state
  management of the apps
- Acceptance: a node outside the shell depends on the current position and
  updates on every navigation

## req-int-002: Navigation is controllable through the supply chain

- Status: accepted
- Priority: must
- Statement: Code outside the shell navigates by writing to a
  `supply_chain` node; the navigation itself need not run on the supply
  chain
- Why: stated by Gabriel on 2026-12-23
- Acceptance: a test navigates through the supply chain only, and URL,
  views and slots follow

## req-int-003: Apps inside apps

- Status: accepted
- Priority: must
- Statement: An app is an independent unit, and apps can be put together as
  a tree of apps inside one app
- Why: stated by Gabriel on 2026-12-23 — the parts of a large app are apps of
  their own
- Acceptance:
  - the watering plans run alone and as a part of the garden planner,
    without a change to their code
  - the garden planner contains at least two apps, one of them nested twice

## req-int-004: A runnable prototype

- Status: accepted
- Priority: must
- Statement: A Flutter app implements every architecture principle so that
  it can be tried out
- Why: stated by Gabriel on 2026-12-23
- Acceptance: the app runs on web, macOS and iPhone landscape

## req-int-005: An architecture guideline

- Status: accepted
- Priority: must
- Statement: A guideline says how an app is built on the shell, which
  Flutter packages a following app shell needs, and what belongs into
  `gg_router`, `gg_tree` and `supply_chain`
- Why: stated by Gabriel on 2026-12-23
- Acceptance: the guideline names for each concern its package and the
  reason, and each gap of the three libraries with a proposal

## req-int-006: App data that is a tree lives in the tree

- Status: accepted
- Priority: must
- Statement: Data of an app that has the shape of a tree, such as the
  plantings of a garden, is kept in the `gg_tree` and not in the supply chain
- Why: stated by Gabriel on 2026-12-23 — the supply chain is not good at
  building trees that change their shape
- Acceptance:
  - adding, moving and removing a planting changes the tree only
  - a setting a planting does not have shows the value of the planting
    above, and says where it comes from

## req-int-007: Values pass between tree and supply chain

- Status: accepted
- Priority: must
- Statement: A value of the tree can be used in the supply chain, and a
  result of the supply chain can be written into the tree
- Why: stated by Gabriel on 2026-12-23
- Acceptance:
  - a supply chain node depends on a setting of a planting and updates
    when the setting, or the one it is inherited from, changes
  - a value produced in the supply chain appears in the tree
  - both directions together do not loop
