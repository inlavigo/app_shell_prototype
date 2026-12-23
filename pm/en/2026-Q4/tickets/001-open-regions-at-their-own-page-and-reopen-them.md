# 001: Open regions at their own page and reopen them where they were left, so that an overlay behaves like any other place

## Task

An overlay, such as the settings of the garden planner, is a region that lies
over the content. Two things that work on the main path do not work there:

1. **Own page** — an overlay cannot show a page of its own. It counts as
   closed until one of its children is open
2. **Reopen** — an overlay that was closed forgets which child was open. It
   cannot be reopened where the user left it

Both are added to `gg_router`. The gg ticket is `region_own_page_and_reopen`.

## Status

| Field | Value |
| ---: | --- |
| Status: | In progress |
| Lead: | Gabriel |
| Estimate: | open |
| Source: | Gabriel, 2026-12-23 |

## What 4.0.0 does

Tried with a probe on 2026-12-23. `settings` is a region, a layer and has a
page; its children are `language/german` and `about`.

| Step                                    | `root.uri`                  | Layers |
| --------------------------------------- | --------------------------- | ------ |
| navigate to `settings` itself           | `/`                         | none   |
| `navigateToUri('/?settings=')`          | `/`                         | none   |
| open `language/german`                  | `/?settings=language/german` | one   |
| `close()`                               | `/`                         | none   |
| `navigateTo('_LAST_')`                  | `/`                         | none   |
| `navigateTo('language/_LAST_')`         | `/?settings=language/german` | one   |

The saved state (`json`) has the same gap: it only names staged children, so
neither an overlay at its own page nor the place a closed one was left at
would survive a restart.

## Design

### Own page

- A region that is a layer is **open** when one of its routes is staged, or
  when it is staged itself and `isPage` is true for it
- A new getter `isOpen` answers this in one place. `layers`,
  `activeRegions` and the check whether a region is shown use it
- The URI names such a region with an empty value: `/?settings=`
- `GgRouteOutlet` and `GgRouterDelegate` read `layers` and `activeRegions`,
  so they are expected to need no change; tests prove it

### Reopen

- `close()` writes the key of the open child as `last` into the route data
  of the region, next to `staged` and `active`. For a region that was at its
  own page it writes `.`
- `_LAST_` on a closed region goes to `last` and from there down, as today.
  Without `last`, or when that child is gone, it goes to the default child,
  else to the region itself
- Opening the region removes `last`. Closing a closed region keeps it: a URI
  that does not name the region calls `close()` again and again
- `last` follows when the key of the child changes
- `active` is not kept instead, because everything else reads it as "this
  child is staged"

### Saved state

- `json` gets two keys for regions: `__isOpen` for a region open at its own
  page and `__lastChild` for a closed one
- States saved by older versions are read as before

## Decisions

Made by Gabriel on 2026-12-23, when he confirmed the plan:

- A closed region remembers its place across a restart, as routes of the main
  path do
- A layer region with a page falls back to it when its open child is removed,
  as routes do

## What changes for existing users

Nothing that worked breaks, so the version increment is **minor** (4.1.0).
Two things look different for a layer region whose `isPage` is true, which
is the default of `GgRouteScheme`:

- navigating to the region itself, or `/?settings=`, opens it. Before,
  nothing was shown
- when its open child is removed from the tree, it falls back to its own
  page, as a route does. Before, it was closed

An app that does not want a page there returns false from `isPage`.

## Acceptance criteria

Each is proven by a test in `gg_router` written before the change.

- [x] `navigateToTree(region)`, `region.navigateTo('.')` and
      `navigateToUri('/?settings=')` open the region at its own page
- [x] It then has one layer, is in `activeRegions`, and `root.uri` is
      `/?settings=`
- [x] `GgRouteOutlet` shows the page, slides to a child and back, and slides
      the layer out on `close()`
- [x] A URI that does not name the region closes it
- [x] Opening and closing it adds an entry to the browser history, unless
      `addsHistoryEntry` says no
- [x] `isPage: false` still leads to the first or default child
- [x] `_LAST_` on a closed region opens the page it was closed at: a deep
      one, and its own
- [x] That also holds when a URI closed it, when `close()` was called twice,
      and when the child was renamed
- [x] When the child was removed, `_LAST_` opens the default child, else the
      own page
- [x] Both survive `json` and back; a state of 4.0.0 is still read
- [x] The existing tests stay green without being rewritten

## Not yet

- Not yet the same for regions that are no layers: one that shows its own
  page is still not named by the URI
- Not yet used by the shell of this repo

## Work steps

- [x] Write the tests and see them fail
- [x] Add the own page
- [x] Add the reopening
- [x] Extend the saved state
- [x] Describe it in the README section on regions and in `CHANGELOG.md`,
      check `index.jsonc`
- [ ] Commit, push and review with gg; Gabriel publishes

## Affected repos

| Repo                  | Change                                          |
| --------------------- | ----------------------------------------------- |
| `gg_router`           | the two additions; minor, 4.1.0                 |
| `app_shell_prototype` | this plan only                                  |

## Contributes to

- Requirements
  - The URL holds the position of all active hierarchies:
    [req-nav-003](../requirements/navigation.md)
  - An overlay keeps the route below:
    [req-nav-005](../requirements/navigation.md)
  - What `gg_router` lacks is named and built there:
    [req-nav-006](../requirements/navigation.md)
- Goals
  - [App shell architecture](../goals/app-shell-architecture.md)
- Epics
  - No epic
