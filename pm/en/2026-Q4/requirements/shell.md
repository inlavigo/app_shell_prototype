# Shell

The chrome around every view: two corner buttons, header, toolbar and footer.
Each part is a *slot* that the place the user is in can rent.

Goal of all requirements here:
[app shell architecture](../goals/app-shell-architecture.md).

## req-shell-001: Rentable corner buttons

- Status: accepted
- Priority: must
- Statement: The shell has one button top left and one top right; whoever
  rents a button sets its icon, its action and whether it is shown
- Why: stated by Gabriel on 2026-12-23
- Acceptance:
  - both buttons change icon and action between at least four places
  - a place hides a button, and it is back on the next place
  - a rented button can be shown disabled

## req-shell-002: Rentable icon, title and subtitle

- Status: accepted
- Priority: must
- Statement: The header shows an icon, a title and a subtitle, each rentable
  on its own
- Why: stated by Gabriel on 2026-12-23
- Acceptance: a place sets only the title and keeps icon and subtitle of the
  level above

## req-shell-003: Toolbar with a context and a global section

- Status: accepted
- Priority: must
- Statement: The header shows a row of icon actions with a section each view
  fills itself and a section for global actions at the far right
- Why: stated by Gabriel on 2026-12-23
- Acceptance:
  - the context section changes with the place, the global one stays
  - a place can empty the context section

## req-shell-004: Help text in the footer

- Status: accepted
- Priority: must
- Statement: The footer shows a help text that belongs to the current context
- Why: stated by Gabriel on 2026-12-23; click dummy rule "help texts always
  in the footer, not in the content"
- Acceptance: every place of the prototype shows its own help text

## req-shell-005: Slots follow the navigation

- Status: accepted
- Priority: must
- Statement: When the user moves in any navigation hierarchy, all slots
  switch to the new place without the view doing anything
- Why: stated by Gabriel on 2026-12-23
- Acceptance: navigating by click, by URL and from outside (see
  `req-int-002`) all lead to the same slots

## req-shell-006: Rent a slot at runtime

- Status: accepted
- Priority: should
- Statement: A mounted view can rent a slot with values only it knows, and
  the slot falls back to the declared value when the view is gone
- Why: proposed by Claude, confirmed by Gabriel on 2026-12-23 — a button
  that becomes "stop" during a test run cannot be declared up front
- Acceptance: a view rents a corner button while something runs; ending it
  or leaving the view restores the declared button

## req-shell-007: Look of the click dummy with shadcn_ui and Lucide

- Status: accepted
- Priority: must
- Statement: The shell is built with `shadcn_ui` widgets and Lucide icons and
  follows the shell layout of the click dummy: corner "ears", dark theme,
  iPhone landscape as the smallest format
- Why: stated by Gabriel on 2026-12-23
- Acceptance: the four screenshots of the ticket are recognisable in the
  prototype at 844 × 390

## req-shell-008: Rentable search in the header

- Status: accepted
- Priority: must
- Statement: The header has a search that opens a search field in place of
  the title, and the active place rents it: it receives what the user types
  and decides what is searched, how the hits are shown and what a hit does
- Why: stated by Gabriel on 2026-12-23
- Acceptance:
  - on the plant library the field filters the plantings, on another place
    it searches something else, without the header knowing either
  - while no active place rents the search, the header shows neither a
    search icon nor a field
  - a place without a search of its own gets the search of the level above,
    if one is rented there, and can switch it off
