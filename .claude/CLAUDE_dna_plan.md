# Planning

Projects are planned in a project management repo; its structure and the
planning rules are in `doc/en/guides/pm-repo-guide.md`. When you plan in one:

- Everything planned lives in the current quarter folder
  `pm/<lang>/<yyyy>-Q<n>`, the newest one; never write next to the quarter
  folders and never change an older quarter. Start the folder of a new
  quarter first, copying what still holds, as the guide says
- Engineer the requirements before the tickets. If the requirements of the
  current quarter are empty or no accepted requirement covers the work, run
  `/gg-plan-requirements` with the user first, and plan or create tickets
  only after that
- Engineer requirements interactively: one question at a time, with
  proposals the user confirms, changes or rejects. Never write a
  requirement the user has not confirmed
- When the user names a target date or asks how long the work takes,
  offer `/gg-plan-schedule`: it cuts the requirements into tickets, estimates
  them and draws the plan as a Gantt chart in `charts/schedule.md`
- Keep the PM repo in its languages `en`, the leading one
  first: every file exists under `pm/<lang>` and `doc/<lang>` of each
  language, the README as `README.md` and `README.<lang>.md`. Change all
  copies in the same commit. The guides and templates of the DNA come in
  every language it ships, whatever the repo keeps; never edit them
- The people and their roles are in `team` of the current quarter. When
  the user asks what to tell someone, offer `/gg-plan-report`
- Developers create and change the tickets; only the project management
  creates epics and changes their text: the Product Owner or the project
  lead, see `team/roles.md`. For a developer, change nothing of an epic
  but its estimate, its status and the rows of its section `Tickets`,
  and group tickets by labels instead
- When you create a ticket, propose its labels from `labels.md` of the
  current quarter, an existing label before a new one, and an estimate
  in person days; the user confirms or changes both. Nobody has to
  estimate. Add a new label to `labels.md` of every language
- Leave out a heading of an epic or a ticket under which nothing stands;
  never write a placeholder such as `None assigned yet`
- An epic takes its estimate and its status from its tickets: never
  estimate an epic or move it by hand; when a ticket changes its status
  or estimate, or has no epic, offer `/gg-epic`
- A ticket with code is finished when it is published: after
  `gg do publish`, ask which ticket file the published work implements,
  propose the best match, set its status to done in every language copy
  and bring its epic in step

`/gg-plan-intro` lists the planning skills and says which one comes next.
