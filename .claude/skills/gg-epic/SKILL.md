---
name: gg-epic
description: Keeps the epics of the PM repo in step with their tickets - takes the estimate and status of each epic from its tickets and proposes epics for tickets that have none, for the project management to accept, change or reject. Use when the user says "/gg-epic", wants epics derived from the tickets, or a ticket changed its status or estimate.
---

# /gg-epic

Read the sections "Know who writes epics and tickets", "Derive the epics
from the tickets" and "Keep each epic in step with its tickets" of
[pm-repo-guide.md](../../../doc/en/guides/pm-repo-guide.md), and work by
them.

## Important

- Never estimate an epic and never set its status by hand: both follow
  its tickets, every run, without being asked
- Only the project management creates epics and changes their text: the
  Product Owner or the project lead, see `team/roles.md`. Propose epics
  from the tickets, one at a time, and write only what the project
  management accepted
- For a developer, change nothing of an epic but its estimate, its
  status and the rows of its section `Tickets`: write no epic and
  change no other text of one
- Ask whether the user is the project management when `team/roles.md`
  does not say so

## Steps

1. Bring every epic of the current quarter in step with its tickets:
   the estimate is the sum of its tickets, the status follows them once
   one has started. Write it into every language copy and show what
   changed, epic by epic. Add the row of each ticket that names an epic
   but is missing in its section `Tickets`, and update the rows whose
   ticket changed its title or lead
2. List the open tickets no epic links. If there are any, propose
   epics for them; split an epic that does not fit into one sprint
   - With the project management: ask about each proposal: accept,
     change or reject. Write the accepted ones in every language with a
     preliminary number, without headings that hold nothing
   - With a developer: write no epic. Show the proposals as a list to
     take to the project management, and propose a label for each group
     in the meantime
3. Commit the changes the way the repo commits
