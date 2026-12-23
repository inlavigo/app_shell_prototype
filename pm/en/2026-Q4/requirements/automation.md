# Automation

Controlling the app from outside without touching the screen, so that an
MCP server can be built on it and an agent such as Claude can operate the
whole app.

Goal of all requirements here:
[app shell architecture](../goals/app-shell-architecture.md).

`req-auto-002` to `011` were derived by Claude from `req-auto-001` and
confirmed by Gabriel on 2026-12-23.

## req-auto-001: The whole app can be controlled from outside

- Status: accepted
- Priority: must
- Statement: Everything a user can see and do in the app can be read and
  done through one interface, without the screen, so that an MCP server
  can be built on it
- Why: stated by Gabriel on 2026-12-23
- Acceptance: a script completes the workflow "set up the plan" including
  a child workflow through the interface only; the app on screen follows

## req-auto-002: Nothing exists only in a widget

- Status: accepted
- Priority: must
- Statement: Every state and every text the user sees is in the UI tree or
  in a supply chain node; a view keeps none of its own
- Why: derived by Claude from `req-auto-001` — what only a widget knows,
  the outside cannot read or change
- Acceptance: a check finds no text literal and no state field in the views
  of the prototype

## req-auto-003: Every control is an element with a type and a value

- Status: accepted
- Priority: must
- Statement: Every control is an element of the UI tree that says what kind
  of control it is, which values it accepts and where its value lives
- Why: derived by Claude from `req-auto-001` — an agent needs to know that
  "Valve number" is a choice of 1 to 16, not a set of sixteen buttons
- Acceptance:
  - toggle, choice, text, number and trigger exist as kinds
  - setting a value from outside changes the control on screen, and a
    value that is not allowed is refused with the reason

## req-auto-004: Every gesture has an equivalent

- Status: accepted
- Priority: must
- Statement: What a user does by dragging, swiping or pressing long can
  also be done by setting a value or running an action
- Why: derived by Claude from `req-auto-001` — the click dummy sorts lists
  by dragging and deletes by swiping
- Acceptance: a list of the prototype is reordered from outside

## req-auto-005: Passing messages are part of the model

- Status: accepted
- Priority: must
- Statement: Confirmations, popovers, menus and messages can be read and
  answered from outside like any other place
- Why: derived by Claude from `req-auto-001` and the click dummy rule that
  every delete asks for a confirmation
- Acceptance: a delete started from outside reports the open confirmation,
  and the answer to it is given from outside

## req-auto-006: The screen can be read as one document

- Status: accepted
- Priority: must
- Statement: One JSON document describes what is shown right now: the
  position of every region, the slots, and the elements of the active
  places with label, help, value, and whether and why they cannot be used
- Why: derived by Claude from `req-auto-001` — this is what an agent reads
  before it acts, in place of a screenshot
- Acceptance: the document of each prototype screen names every control
  that is visible on it, and nothing that is not

## req-auto-007: Three commands, each with an answer

- Status: accepted
- Priority: must
- Statement: The outside navigates to a place, runs an action or sets a
  value, and each command answers with success or with the reason it was
  refused
- Why: derived by Claude from `req-auto-001` and `req-int-002`
- Acceptance: running a blocked "next" from outside answers with the same
  reason the user is shown

## req-auto-008: The outside knows when the app has settled

- Status: accepted
- Priority: must
- Statement: After a command the outside can wait until state and
  transitions have settled, and is told what has changed
- Why: derived by Claude from `req-auto-001` — an agent that reads too
  early acts on a state that is already gone
- Acceptance: a command followed by "wait" always reads the state after
  the transition, never one in between

## req-auto-009: Addresses do not change

- Status: accepted
- Priority: must
- Statement: Places, elements, actions and the items of lists have paths
  that depend neither on the language nor on the layout
- Why: derived by Claude from `req-auto-001`
- Acceptance: a script written with German as the display language runs
  unchanged with English

## req-auto-010: The outside reads in its own language

- Status: accepted
- Priority: should
- Statement: The outside can read all texts in a language it chooses,
  whatever language the screen shows
- Why: derived by Claude — an agent reads English best, the user may see
  German
- Acceptance: the screen document is read in English while the screen
  shows German

## req-auto-011: Outside control is limited, visible and logged

- Status: accepted
- Priority: should
- Statement: Actions that destroy something are marked as such; outside
  control can be limited to reading or to a list of actions, is visible to
  the user while it happens, and is logged
- Why: derived by Claude — an agent that controls everything can also
  delete everything
- Acceptance:
  - in read-only mode every command is refused
  - an action marked as destroying is refused until it is confirmed
