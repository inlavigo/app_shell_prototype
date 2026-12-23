# UI tree

One tree that says what the app consists of and what the shell shows where:
slots, help texts and all texts in several languages.

Goal of all requirements here:
[app shell architecture](../goals/app-shell-architecture.md).

## req-tree-001: One tree holds the UI information

- Status: accepted
- Priority: must
- Statement: A `gg_tree` holds all information the shell needs per place:
  what each button does, how it looks and whether it is shown, icon, title,
  subtitle, toolbar and help
- Why: stated by Gabriel on 2026-12-23
- Acceptance: the shell of the prototype reads nothing about a place from
  anywhere else

## req-tree-002: Values are inherited down the tree

- Status: accepted
- Priority: must
- Statement: A place that sets nothing for a slot gets the value of the
  nearest level above, and can override single slots
- Why: stated by Gabriel on 2026-12-23 — `gg_tree` is there "to inherit data
  in trees"
- Acceptance: a workflow sets the corner buttons once for all its steps; one
  step overrides one of them

## req-tree-003: Context help on entering a place

- Status: accepted
- Priority: must
- Statement: Entering a place shows its help text automatically
- Why: stated by Gabriel on 2026-12-23
- Acceptance: every navigation of the prototype changes the footer

## req-tree-004: Help follows the element the user touches

- Status: accepted
- Priority: must
- Statement: Tapping an element, or moving the mouse over it, switches the
  help to that element, so the app can be explored
- Why: stated by Gabriel on 2026-12-23
- Acceptance:
  - on a touch device a tap on a control shows its help and still triggers
    the control
  - with a mouse, hovering shows the help and leaving the element brings
    back the help that was shown before

## req-tree-005: All texts in several languages

- Status: accepted
- Priority: must
- Statement: Every text of the tree is stored in several languages, English
  always among them as the fallback
- Why: stated by Gabriel on 2026-12-23
- Acceptance:
  - switching the language changes every text of shell and tree at once
  - a check fails for a text without English

## req-tree-006: The tree knows its languages

- Status: accepted
- Priority: must
- Statement: The tree says which languages it holds, and the user has an
  ordered list of two or three of them
- Why: stated by Gabriel on 2026-12-23
- Acceptance: the settings list exactly the languages of the tree

## req-tree-007: Search in all languages of the user

- Status: accepted
- Priority: must
- Statement: A search finds places and elements by their texts in the
  user's first, second and third language, and opens the hit
- Why: stated by Gabriel on 2026-12-23
- Acceptance:
  - with German first and English second, "Ventilnummer" and "valve
    number" both find the valve number and open the place it is on
  - the search is offered where a place rents it, see `req-shell-008`
