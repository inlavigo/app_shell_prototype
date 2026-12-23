# Navigation

Where the user is. There is not one position but several at once.

Goal of all requirements here:
[app shell architecture](../goals/app-shell-architecture.md).

## req-nav-001: Several independent navigation hierarchies

- Status: accepted
- Priority: must
- Statement: Any number of navigation hierarchies exist side by side, and
  the user moves in each of them without changing the others
- Why: stated by Gabriel on 2026-12-23 — a tree of things, the area they are
  edited in and the settings are hierarchies of their own
- Acceptance:
  - selecting another planting keeps the open editor area, and the other
    way round
  - a third hierarchy (settings) opens and closes without touching both

## req-nav-002: Views see all hierarchies

- Status: accepted
- Priority: must
- Statement: A view can read the position of every hierarchy and shows
  itself by their combination
- Why: stated by Gabriel on 2026-12-23
- Acceptance: the editor area "Water Supply" shows the data of the planting
  that is selected in the tree

## req-nav-003: The whole navigation state is in the URL

- Status: accepted
- Priority: must
- Statement: The URL holds the position of all active hierarchies, and
  opening the URL restores exactly that state
- Why: stated by Gabriel on 2026-12-23
- Acceptance:
  - copy the URL of a state with three hierarchies, reload, same state
  - browser back and forward walk through the visited states

## req-nav-004: Animated transitions by kind of navigation

- Status: accepted
- Priority: must
- Statement: A transition is animated by its kind: steps of a flow slide
  horizontally in the direction of travel, overlays and child workflows slide
  vertically over what is below
- Why: stated by Gabriel on 2026-12-23; rules of the click dummy
- Acceptance:
  - forward slides in from the right, back from the left
  - settings slide in from the top and cover the content
  - a child workflow slides over the content behind it when it starts and
    back when it ends, from the bottom or the top; the steps inside it
    slide horizontally

## req-nav-005: Overlays keep the route below

- Status: accepted
- Priority: must
- Statement: An overlay hierarchy covers the content while the position of
  the hierarchies below stays as it is
- Why: click dummy: "the global settings are a layer of their own"
- Acceptance: close the settings on a deep page and be where you were

## req-nav-006: Navigation is built on gg_router

- Status: accepted
- Priority: must
- Statement: Routing, URL handling and deep links use `gg_router`; what it
  lacks is named as a gap instead of being built around it silently
- Why: stated by Gabriel on 2026-12-23
- Acceptance: the architecture guideline lists each gap with a proposal

## req-nav-007: The navigation state survives a restart

- Status: accepted
- Priority: could
- Statement: After a restart without a deep link the app opens where the
  user left it
- Why: proposed by Claude from the click dummy, which reopens the last
  dialog; confirmed by Gabriel on 2026-12-23
- Acceptance: quit on a deep page, start again, same page
