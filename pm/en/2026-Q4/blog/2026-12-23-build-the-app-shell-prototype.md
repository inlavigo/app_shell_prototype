<!--
@license
Copyright (c) inlavigo

Use of this source code is governed by terms that can be
found in the LICENSE file in the root of this package.
-->

# Build the app shell prototype

## Motivation

- In the click dummy a growing chain of conditions decides what the corner
  buttons do on each screen. A real app with several independent apps in it
  cannot be built that way
- The prototype shall show how a shell works in which every place says for
  itself what it needs, and lead to a guideline and a cut into packages

## Strategy

- Describe the whole surface in one tree, and derive everything the shell
  shows from it
- Give each library one job: `gg_tree` holds, `gg_router` moves,
  `supply_chain` processes and talks to the outside
- Walk through the plan station by station before writing code. That moved
  routing state and app data into the tree
- Prove the design with screens that need it: two navigations side by side, a
  workflow on a workflow, one app mounted twice
- Plan a garden with them. The example says nothing about the apps the shell
  is meant for, and everybody understands it

## Slots that are rented

- Nine slots, from the corner buttons to the help text. The active places are
  asked one after the other, the most specific first
- Defaults for each kind of place are rules of `gg_tree_expressions`. "A
  dialog has cancel and confirm" is said once
- A running view can rent a slot for a while, e.g. to stop a test run

## Regions, workflows and undo

- The tree of plantings and the area being edited are two regions. The URI holds
  both, and neither knows the other
- A child workflow lies over the step it was started from. Its dots are its
  own, cancel takes back everything, confirm makes it a single undo step
- Undo records the changes of the tree. Each place has a history of its own

## Tree and supply chain

- One node reports the changes of the tree, filters below it let nodes sleep
  that are not concerned. 113 nodes in the tree need 44 in the supply chain
- All nodes have the priority `realtime`, so nothing has to tick

## Apps inside apps

- An app is a module with its part of the tree. What it needs from outside is
  a named input its host connects
- The app for the water taps is mounted twice and shows the same taps

## Control from outside

- One document describes the screen, three commands change it, and each
  command is answered
- A script creates a watering plan that way. It reads English while the
  screen shows German, and it found two bugs no other test had found: a
  button that named the wrong place, and an overlay that covered the page
  just opened
- A command is carried out for what the screen offers only, and one command
  per turn, so each one meets what the one before has changed

## Review before the push

- Four reviewers read the three repos side by side and tried what they
  suspected in throwaway tests. They found about 50 things in the prototype
  that the 79 tests had not: every feature worked, the combinations did not
- An action could be run at any place, a link into a child workflow found no
  draft, a setting changed in an overlay could be undone on the page below
- All of it was fixed with a test each. 120 tests now, and four rules that
  were not written down before: actions are offered, a history belongs to
  the data, a child workflow prepares itself, a view takes its texts from
  the tree

## Dependency updates

- `gg_tree`: listeners for changes, the origin of inherited values,
  `insertChild`
- `gg_router` 4: navigation on a given tree, regions, `GgRouteOutlet`

## Open Points

- App data are not saved yet, and the Android back button is not connected
- The MCP server is not built. The interface it needs is
- The folders are to become packages, see the app shell guide
- Apps mounted while the host runs are never unmounted
