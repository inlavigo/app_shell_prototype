# Workflow

Guided sequences of steps, flows started on top of them, and undo.

Goal of all requirements here:
[app shell architecture](../goals/app-shell-architecture.md).

## req-flow-001: Workflows of steps

- Status: accepted
- Priority: must
- Statement: A workflow is an ordered sequence of steps with one widget per
  step, and inside a workflow the corner buttons go one step back and one
  step forward
- Why: stated by Gabriel on 2026-12-23
- Acceptance: walk a workflow of at least five steps forward and back with
  the corner buttons only

## req-flow-002: Progress bar with step states

- Status: accepted
- Priority: must
- Statement: The subtitle of a workflow shows one dot per step: white for
  the current step, green for done, red for a step with problems, dark grey
  for not done yet
- Why: stated by Gabriel on 2026-12-23
- Acceptance:
  - all four states are visible at once in the prototype
  - a child workflow with several steps shows a progress bar of its own
    instead of the one of the workflow below
  - a tap on the dot of a done or problem step opens that step
  - a step whose condition does not hold is skipped and has no dot

## req-flow-003: Child workflows on top of a workflow

- Status: accepted
- Priority: must
- Statement: A step can start another workflow on top of the running one;
  it has cancel (X) on its first step, confirm (check) on its last step and
  the normal arrows in between, and both ends return to the step it was
  started from
- Why: stated by Gabriel on 2026-12-23
- Acceptance:
  - a child workflow of three steps shows X, arrows and check in the right
    places
  - a child workflow with a single page shows X and check at once
  - a child workflow can start a child workflow of its own

## req-flow-004: Independent undo and redo

- Status: accepted
- Priority: must
- Statement: Undo and redo exist per widget or per navigation hierarchy,
  each with a history of its own
- Why: stated by Gabriel on 2026-12-23
- Acceptance: two places with a history each; undo in one leaves the other
  untouched, and each keeps its history while the other is open

## req-flow-005: Cancel discards the changes of a child workflow

- Status: accepted
- Priority: should
- Statement: Leaving a child workflow with cancel restores the state from
  before it was opened; confirm keeps the changes as one undo step of the
  flow below
- Why: proposed by Claude from the click dummy rule "X = cancel, discard
  the changes"; confirmed by Gabriel on 2026-12-23
- Acceptance: change three values in the valve settings, cancel, all three
  are back; change them again, confirm, one undo reverts all three

## req-flow-006: A step can block going on

- Status: accepted
- Priority: should
- Statement: A step can disable the forward button until its input is
  complete, and says why when the user taps it anyway
- Why: proposed by Claude from the click dummy, which dims the right button
  until e.g. a name is given; confirmed by Gabriel on 2026-12-23
- Acceptance: the name step dims forward while the name is empty, and a tap
  on it names the missing input
