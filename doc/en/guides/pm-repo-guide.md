<!--
@license
Copyright (c) inlavigo

Use of this source code is governed by terms that can be
found in the LICENSE file in the root of this package.
-->

# Project management repo guide

## Know what a PM repo is

- A project management (PM) repo holds the goals, requirements, concepts,
  plans, schedule, meetings, decisions and blog posts of a project — no code
- Every ticket belongs to exactly one PM repo. Add it to the ticket before
  any code repo (see the `gg` development guide)
- A ticket that is only planned ends with the PM repo alone
- Requirements come before tickets: engineer them with the user first, see
  [Engineer the requirements first](#engineer-the-requirements-first)
- Keep every file in each language of the repo, see
  [Keep the languages](#keep-the-languages)

## Structure the repo like this

```text
root
|-doc
| |-en
| | |-guides
| | |-templates
| |-de
| | |-...
|-pm
| |-en
| | |-2026-Q3
| | | |-architecture
| | | | |-architecture.md
| | | | |-img
| | | |    |-diagram.mmd
| | | |-blog
| | | | |-2026-09-10-blogpost-1.md
| | | |-bugs
| | | |-charts
| | | | |-schedule.md
| | | |-decisions
| | | | |-000-index.md
| | | |-goals
| | | | |-results-without-desktop-software.md
| | | |-meetings
| | | | |-2026-09-08-kick-off.md
| | | |-prompts
| | | |-reports
| | | | |-anna.md
| | | |-requirements
| | | | |-results.md
| | | |-epics
| | | | |-000-index.md
| | | | |-007-anna-sees-the-results.md
| | | |-team
| | | | |-people.md
| | | | |-roles.md
| | | |-tickets
| | | | |-2026-09-10-cdm-1317-infrastructure-discovery-server.md
| | | |-topics
| | | |-ux
| | | |-labels.md
| | |-2026-Q4
| | | |-...
| |-de
| | |-2026-Q3
| | | |-...
|-README.md
|-README.de.md
```

- `pm` holds everything the project plans and writes, `doc` the
  documentation that belongs to no quarter. Both have one folder per
  language, see [Keep the languages](#keep-the-languages)
- In `pm/<lang>`, everything lives in a quarter folder `<yyyy>-Q<n>`,
  called `pm/<lang>/<quarter>` below. Nothing of it lives next to the
  quarter folders, so the repo does not grow fatter and harder to read
  over the years: the newest quarter folder holds all that is still
  valid, the older ones are history
- The newest quarter folder is the current quarter. Read and write only
  there; never change an older quarter
- What still holds at the end of a quarter is copied into the next one,
  see [Start a quarter](#start-a-quarter)
- `doc/<lang>/guides` and `doc/<lang>/templates` come from the DNA layers;
  never edit them
- `README.md` names the project and links to the current quarter, its
  active goals and its requirements
- `architecture` — the target picture of the system: `architecture.md`
  plus diagrams in `img` as mermaid `.mmd` files
- `blog` — one post per finished ticket; exists only if the repo has
  `doc/en/guides/blog-guide.md` from the `dna_blog` layer, see below
- `bugs` — one file per bug; a bug turns into a ticket once it is planned
- `charts` — the time plan `schedule.md` and every other chart of the
  quarter, see [Draw charts](#draw-charts)
- `decisions` — one file per decision, `000-index.md` lists them, see
  [Write topics, decisions and ux](#write-topics-decisions-and-ux)
- `goals` — what the project wants to achieve and for whom; one file per
  goal, see below
- `meetings` — one file per meeting, see
  [Keep the meetings](#keep-the-meetings)
- `prompts` — prompts worth keeping, e.g. the prompt that started a
  ticket; one file per prompt, `<yyyy>-<mm>-<dd>-<title>.md`
- `reports` — one report per person with the points to tell them, see
  [Report to the people](#report-to-the-people)
- `requirements` — what the product must do or be; one file per area,
  see below
- `epics` — one file per epic, `000-index.md` lists them; an
  epic links its tickets and takes its estimate and status from them,
  see [Keep each epic in step with its tickets](#keep-each-epic-in-step-with-its-tickets)
- `team` — who works on the project and in which roles, see
  [Know the team](#know-the-team)
- `tickets` — one plan file per ticket
- `topics` — one file per product topic: the problem space, see below
- `ux` — the accepted statements about the product's surface and flows,
  see below
- `labels.md` — the labels the tickets are grouped by, one section per
  label, see [Group tickets by labels](#group-tickets-by-labels)
- Planning files that span the quarter, such as `plan.md`,
  `next-steps.md` or `milestones.md`, lie at the top of the quarter folder
  and are copied into the next quarter while they hold

## Tell goals and requirements apart

- A goal says **why** and **for whom**: an outcome the project wants, e.g.
  "clubs evaluate their races without desktop software". It leaves open how
  it is reached and is done when the outcome is there
- A requirement says **what** the product must do or be: a testable
  statement about the system, e.g. "the result list is ready two seconds
  after the last finisher". It says nothing about how it is built and holds
  until it is changed or dropped
- A ticket says **how** and **when**: one step that fulfils requirements in
  service of a goal
- Topics hold the problem space — evidence and user needs. Requirements are
  the commitments derived from them; do not write requirements into topics
- Goals and requirements outlive quarters: a goal may take several quarters,
  a requirement holds for as long as the product does. That is why the
  open ones are copied into each new quarter, see
  [Start a quarter](#start-a-quarter)

## Write the goals

- Create `pm/<lang>/<quarter>/goals/<title>.md`, title in English kebab case
- Use these sections, in this order:

```markdown
# <Title>

## Status

## Outcome

## Measure

## Requirements
```

- `Status` — `proposed`, `active`, `reached` or `dropped`, plus the
  quarters the goal was worked on, e.g. `active since 2026-Q3`. A goal is
  `proposed` until the team confirms it
- `Outcome` — one paragraph: what changes, for whom, and why it matters
- `Measure` — how we know the goal is reached
- `Requirements` — links to the requirements derived from the goal
- Never delete a goal; set it to `reached` or `dropped` and say why

## Write the requirements

- Group requirements by area of the product, one file per area:
  `pm/<lang>/<quarter>/requirements/<area>.md`, area in English kebab case
- Give each requirement an ID `req-<area>-<nnn>`, e.g. `req-results-001`;
  the prefix keeps it apart from decision IDs. Never reuse or renumber an
  ID. A new ID follows the highest one of the area in all quarters, since
  finished requirements stay behind in older quarters
- Write each requirement as its own section:

```markdown
## req-results-001: Result list right after the race

- Status: accepted
- Priority: must
- Statement: The result list is ready two seconds after the last finisher
- Why: [results without desktop software](../goals/results-without-desktop-software.md),
  topic `timing`
- Acceptance: a race with 500 finishers shows the list within two seconds
```

- `Status` — `proposed`, `accepted`, `done` or `dropped`
- `Priority` — `must`, `should` or `could`; what is not wanted at all is
  `dropped`
- `Statement` — one sentence on what the product must do or be, never how
- `Why` — the goal it serves and the topic it comes from
- `Acceptance` — the checks that prove it; one bullet per check if needed
- Change a requirement in place and say what changed and when; a requirement
  that is replaced is set to `dropped` and links its successor
- A broken `done` requirement is a bug, not a new requirement

## Engineer the requirements first

- Find the goals and requirements together with the user, one question at
  a time and with proposals: the
  [requirements guide](requirements-guide.md) says how, `/gg-plan-requirements`
  runs it
- Do it before the first ticket, whenever `pm/<lang>/<quarter>/requirements` is
  empty, and
  whenever the work of a ticket is not covered by an accepted requirement
- Plan and create tickets only after that. Bug tickets are the exception:
  they name their bug file instead
- `/gg-plan-intro` lists the planning skills and says which one comes next

## Know the team

- Write down who works on the project in `pm/<lang>/<quarter>/team/people.md`,
  one section per person:

```markdown
# People

- Sprint length: 2 weeks
- Hours per day: 8

## Anna

- Areas: result list, import of race data, the `timing_app` repo
- Days per week: 4
- Jira: anna
```

- The section title is the first name; the file names of the person use
  it in lower case kebab case: `anna`
- `Areas` — what the person takes care of: features, topics, repos. Tickets
  are matched to people by them
- `Days per week` — how much of the week the person works on the project
- `Jira` — the name Jira knows the person by: the user name on Jira Data
  Center or Server, e.g. `anna`, the Atlassian account ID on Jira Cloud;
  optional
- `Sprint length` — once, at the top; default two weeks
- `Hours per day` — once, at the top: the working hours of one day, used
  to turn estimates in days into hours; default 8
- Write down the roles in `pm/<lang>/<quarter>/team/roles.md`, one section per
  role. Start
  with Developer, Product Owner, Management, Sales and Customer, and add
  the ones the project needs:

```markdown
# Roles

## Product Owner

- Responsible for: goals, requirements and their priority
- People: Anna
- Hears about: goals, requirements, decisions, schedule shifts
```

- `People` — the first names of `people.md` who have the role.
  This is the only place that says who has which role; `people.md` does
  not repeat it
- `Hears about` decides what lands in the reports of the people in that
  role. Customers and sales hear about outcomes and dates, never about
  internals such as code, open decisions or estimates
- One person may have several roles, so may be listed under several of
  them; their report covers all of them
- Ask the user for the team before the first report; never
  guess people or roles
- Keep only first names, areas and roles in `team`, besides the Jira
  account and the git user names; no contact data
- Never ask for e-mail addresses and never write one into the PM repo,
  neither in `team` nor anywhere else. When the user offers one, ask
  for the git user name or the Jira account instead

## Write topics, decisions and ux

- They lie directly in the quarter folder, next to `architecture`,
  `blog` and `bugs`; there is no `concepts` folder
- `topics` — one file per product topic: evidence, use cases, user needs,
  what was tried and what holds; the place for problem-space knowledge
- `decisions` — one file per decision, `<area>-<nnn>.md`, e.g.
  `design-001.md`; `000-index.md` lists all decisions with ID, status,
  date, one line and open work
- `ux` — accepted statements about the product's surface and flows: which
  objects, places and words the user meets, and why
- Write a decision file with: title, status (proposed / accepted /
  superseded), date, canonical source, open work, the decision in one
  paragraph
- Never rewrite a decision; supersede it with a new one and link both ways

## Write blog posts

- Write a post only if `doc/en/guides/blog-guide.md` exists; it comes from the
  `dna_blog` layer. Without it, write no post and skip the rest of this
  section
- Follow the blog guide for content and template
- Put the post into `pm/<lang>/<quarter>/blog` of the PM repo, the quarter of
  the day the ticket is finished
- Name it `<yyyy>-<mm>-<dd>-<title>.md`, title in English kebab case
- One post may cover all repos of the ticket that belong to the
  organization of the PM repo
- Write only knowledge of the organization of the PM repo
- Leave out repos of other organizations in the ocean, even when they took
  part in the ticket. Name them only as updated dependencies: public package
  name, version and what the update means for this organization's repos;
  never their tickets, plans or internals

## Name the files

- Name a ticket `<nnn>-<title>.md`, see
  [Write the ticket file](#write-the-ticket-file), e.g.
  `014-show-the-results-list.md`
- Prefix bug files with the date: `<yyyy>-<mm>-<dd>-`, then the ID in
  lower case and the title in English kebab case:
  `2026-09-10-cdm-1317-infrastructure-discovery-server.md`. Older ticket
  files are named the same way and keep their name
- Name goals, requirement areas, topics, ux files, architecture files and diagrams by their
  topic, in English kebab case
- Name reports `<name>.md`, `<name>` being the first name in lower case kebab case
- Keep the English file names in every language

## Keep the meetings

- Write one file per meeting into `pm/<lang>/<quarter>/meetings`, named
  `<yyyy>-<mm>-<dd>-<topic>.md`, topic in English kebab case
- Use these sections, in this order:

```markdown
# <Topic> — <yyyy>-<mm>-<dd>

## Participants

## Topics

## Decisions

## Tasks
```

- `Participants` — the first names of `team/people.md`, plus guests by
  role; never contact data
- `Decisions` — one line per decision; a decision that shapes the product
  also gets its own file in `decisions`
- `Tasks` — one checkbox per task with the first name of the person who
  does it
- Turn tasks that change the product into tickets; link the ticket from
  the task

## Draw charts

- Put every chart of the quarter into `pm/<lang>/<quarter>/charts`, one
  markdown file per chart with the chart as mermaid, e.g. the time plan
  `schedule.md`, a burn-down or the distribution of the tickets
- Name a chart by its topic, in English kebab case
- Say in one paragraph above the chart what it shows and from which files
  it is drawn, so it can be redrawn
- Redraw a chart when its sources change; never edit a chart of an older
  quarter

## Keep the languages

- This repo keeps its files in these languages, the leading one first:
  `en`. Change them in the `vars` of `dna/_dna.json`, under
  the key `dna` + `Languages` written as one word, e.g. `"en,de"`
- Every file of `pm` and `doc` exists once per language, under
  `pm/<lang>` and `doc/<lang>` with the same path and file name, `<lang>`
  being the two-letter code of the language
- `README.md` is English, every other language has `README.<lang>.md`
- Write the file of the leading language first, even when the user talks
  another one, then the other languages; change all of them in the same
  commit
- Translate headings and prose. Keep IDs, file names, links, the status
  and priority values and the field names of requirements as they are, so
  every copy stays readable for tools
- Keep all copies equal in content and structure; a ticked point in a
  report is ticked in all of them
- The guides and templates come from the DNA layers in every language;
  never translate or edit them

## Report to the people

- Keep one report per person and quarter in
  `pm/<lang>/<quarter>/reports/<name>.md`: the points the person needs to
  hear, each with a checkbox to tick once it is communicated
- The [report guide](report-guide.md) says how, `/gg-plan-report` runs it: it
  collects what changed for the roles and areas of the person, appends it
  and starts the file of a new quarter with the open points carried over

## Know who writes epics and tickets

- The developers create and change the tickets
- The project management creates the epics and changes their text: the
  Product Owner or the project lead, see `team/roles.md`. Nobody else
  does
- A developer may bring an epic in step with its tickets, its estimate,
  its status and the rows of its section `Tickets`, and nothing else,
  see
  [Keep each epic in step with its tickets](#keep-each-epic-in-step-with-its-tickets)
- A developer who wants to group tickets gives them a label instead of
  creating an epic, see
  [Group tickets by labels](#group-tickets-by-labels)
- This is a rule the team keeps; no tool enforces it. The AI keeps it
  for the person it works for: `team/roles.md` says who the project
  management is; ask when the user is not named there

## Derive the epics from the tickets

The project management writes the epics; the AI proposes them from the
tickets, see
[Know who writes epics and tickets](#know-who-writes-epics-and-tickets).
`/gg-epic` offers it whenever tickets have no epic yet:

- Find the open tickets of the current quarter that no epic links in
  its section `Tickets` and that name no epic under `Contributes to`.
  Leave out finished tickets and tickets that say `No epic`: they serve
  a technical goal
- Group them by what a stakeholder gets in the end: the same goal, the
  same requirements, the same milestone, the same person who uses it
- Propose one epic per group: a title that describes the result from
  the stakeholder's view, the epic text, measurable acceptance criteria
  taken from the tickets, what is not in it yet, the tickets with their
  lead and the estimate, see
  [Keep each epic in step with its tickets](#keep-each-epic-in-step-with-its-tickets)
- An epic groups several tickets and should fit into one sprint where
  possible. If its estimate exceeds what the team
  does in one sprint, see `team/people.md`, propose to split it into
  epics that each still bring value on their own; ask when no such
  split is found
- Show the proposals to the project management one at a time; they
  accept, change or reject each one. Write only what they accepted
- For a developer, write no epic: show the proposals as a list to take
  to the project management, and propose a label for each group in the
  meantime, see [Group tickets by labels](#group-tickets-by-labels)
- Write an accepted epic in every language with a preliminary number,
  the next free one in `epics`, add it to `000-index.md`, and name it
  under `Contributes to` of each of its tickets
- Leave out a heading of the epic under which nothing stands, instead
  of writing a placeholder such as `None assigned yet`; add it once it
  has content

## Keep each epic in step with its tickets

An epic is not estimated and not moved by hand: its estimate and its
status follow its tickets, the ones it links in its section `Tickets`
and the ones that name it under `Contributes to`. `/gg-epic` brings
every epic of the current quarter in step on every run:

- **Estimate** — the sum of the estimates of its tickets, in person
  days. A ticket gives its estimate in the field `Estimate` of its
  status; old tickets without one, their expected duration in
  `charts/schedule.md`. Tickets not estimated yet follow by name, e.g.
  `5 person days, tickets 014 and 016 still open`; with no ticket
  estimated, `open`
- **Status** — stays as it is while no ticket has started; before that,
  the definition of ready decides, if the repo keeps one. Once a ticket
  has started:
  - every ticket is done: the epic is done
  - every ticket is in review or done: the epic is in review
  - otherwise: the epic is in progress
- A ticket that is reopened moves its epic back. A row of `Tickets`
  without a ticket file counts as a ticket that has not started
- Read a ticket's status from the field `Status` of its status table, or
  from `done` in `charts/schedule.md`. Use the status values the repo
  already uses for epics and tickets, e.g. `in progress`, `review`,
  `done`; they stay the same in every language
- Write the result into every language copy, the numbers and words in
  the language of the copy
- Show what changed, epic by epic
- The rows of the section `Tickets` follow the tickets too: add the row
  of a ticket that names the epic under `Contributes to`, and update a
  row when its ticket changes its title or its lead
- Everyone may run this, developers too: the estimate, the status and
  the rows of `Tickets` are the only parts of an epic a developer
  changes

## Group tickets by labels

- A label groups tickets across the epics, e.g. all bugs or everything
  of the running sprint. Developers group their tickets by labels,
  without creating an epic
- `pm/<lang>/<quarter>/labels.md` is the catalogue of the labels: one
  section per label with one line that says when it is used. Every PM
  repo starts with these labels; add the ones the project needs:

```markdown
# Labels

## bug

The ticket fixes something that is broken.

## kritisch

The ticket cannot wait: it blocks users or other work.

## nice-to-have

The ticket is wanted, but the product works without it.

## devops

The ticket changes build, pipeline, deployment or infrastructure.

## next-sprint

The ticket is planned for the sprint after the running one.

## current-sprint

The ticket is worked on in the running sprint.
```

- Name a label in lower case, its words joined by hyphens, without
  spaces, e.g. `nice-to-have`. The name is the same in every language;
  only its line is translated
- A ticket names its labels in the row `Labels` of its status table,
  separated by commas, e.g. `bug, kritisch`; an epic does the same.
  Without a label the value stays empty
- Use only labels of the catalogue: a new label goes into `labels.md`
  first
- `current-sprint` and `next-sprint` are set and removed by hand:
  nothing moves them when a sprint starts or ends
- Whenever a ticket is created, propose its labels: one or more labels
  of the catalogue that fit the ticket
- If none fits, propose a new label and suggest its name. If the
  catalogue holds a label similar to that name, propose that one
  instead of a new one
- The user confirms, changes or rejects the proposal. Write the
  confirmed labels into the row `Labels` of every language copy, and a
  new label with its line into `labels.md` of every language

## Keep the plan in the repo

- Epics and tickets live in the repo only; it is the source of
  truth for both, no tool outside it holds a copy

## Use the design layers

- Plan with the seven layers of product design; the `dna_design_layers`
  layer ships the [layers guide](layers-guide.md), one guide per layer and
  the `/layers-*` skills
- Run `/layers-orient` before planning a ticket that changes the product;
  it names the layer that needs attention first
- Write the residue of each layer into the PM repo:

| Layer                                     | Lands in                      |
| ----------------------------------------- | ----------------------------- |
| Observed behaviour, domain, user needs    | `topics`                      |
| Product strategy                          | `goals`                       |
| What the needs and the strategy commit to | `requirements`                |
| Conceptual model, interaction flow        | `ux`, `architecture`          |
| Surface                                   | `ux`                          |
| Every decision made on the way            | `decisions`                   |

- Do not plan a ticket on a layer whose foundations are weak; plan the
  foundation first, or say plainly that the ticket is a bet

## Plan a ticket

The developers create and change the tickets; the project management
creates the epics, see
[Know who writes epics and tickets](#know-who-writes-epics-and-tickets).
A ticket says how a goal is reached, a technical goal included. It need
not build a deliverable increment, and its developer may sign it off.

Set the task: a few sentences on what is achieved and for whom.

List the requirements the ticket fulfils by ID. If no accepted requirement
covers the work, stop and engineer the requirements with the user first,
see [Engineer the requirements first](#engineer-the-requirements-first).

Write measurable acceptance criteria. Plan the tests that prove each one;
where no automated test is possible, propose a manual test routine.

List what is left out on purpose under `Not yet`, and the work steps in
order, each with who works on it.

Name the affected repos and what changes in each one, if the ticket
changes code.

Collect the open questions; decide them with the user before implementing.

Link the goals, requirements, milestones, decisions and topics the plan
rests on.

Propose an estimate in person days and let the user confirm or change
it. Nobody has to estimate: the estimate may stay `open`.

Propose the labels of the ticket and let the user confirm them, see
[Group tickets by labels](#group-tickets-by-labels).

After creating the ticket, show the current epics and let the user
choose the one the ticket contributes to, or `No epic`. Write the choice
under `Contributes to` and add the ticket to the section `Tickets` of the
chosen epic. That row brings the epic in step with its tickets; change
nothing else of the epic.

Let the user review the plan and revise it until they confirm it.

## Write the ticket file

- Create `pm/<lang>/<quarter>/tickets/<nnn>-<title>.md`: the next free
  three-digit number of the folder, the title in English kebab case,
  without a prefix. Epics and tickets are numbered apart
- Use these sections, in this order:

```markdown
# <nnn>: <What to do, in the imperative>, so that <purpose>

## Task

<Who needs what, and what for; plain text, not a quote>

## Status

| Field | Value |
| ---: | --- |
| Status: | Todo |
| Sprint: | <sprint> |
| Lead: | <lead> |
| Support: | <who works or spars on a step, not the lead> |
| Sign-off: | <who signs the ticket off> |
| Estimate: | <person days, or open> |
| Labels: | <label>, <label> |
| Source: | <who asked for it, date> |

## DoR

- ⬜ The ticket was discussed with colleagues
- ⬜ All important parts are there: task, lead, acceptance criteria, work
  steps, contributes to
- ⬜ The ticket is assigned to an epic, or `No epic` is chosen

## Acceptance criteria

- [ ] <Measurable criterion>

## Not yet

- Not yet <feature>, see ticket <nnn>

## Work steps

- [ ] <Step in the imperative> (Work: <name>, Sparring: <name>)

## Affected repos

## Contributes to

- Requirements
  - <One sentence that sums up the requirement>: [<ID>](<link>)
- Goals
  - <Goal>
- Milestones
  - <Milestone>
- Epics
  - [<number>](../epics/<file>.md): <title of the epic>

## Questions

- <Question>
```

- The template lists every possible section. Leave out a heading under
  which nothing stands, a group of `Contributes to` included, instead
  of writing a placeholder such as `None assigned yet` or `-`; add it
  once it has content
- **Status** — not started, in progress, in review or done, e.g. `Todo`,
  `In progress`, `Review`, `Done`; the values the repo picks stay the
  same in every language. The developers set it; the AI sets it only to
  finish a ticket, see [Finish a ticket](#finish-a-ticket). The status
  and the estimate of the epic follow it, see
  [Keep each epic in step with its tickets](#keep-each-epic-in-step-with-its-tickets)
- **Estimate** — in person days, `open` while there is none. Nobody has
  to estimate: when the ticket is created, the AI proposes an estimate,
  and the user confirms it, changes it or leaves it `open`
- **Labels** — the labels of the ticket, separated by commas, see
  [Group tickets by labels](#group-tickets-by-labels)
- **DoR** — the definition of ready lists only the open points: remove a
  point once it is met. Under the second point, name each missing part as
  a point of its own, e.g. `- ⬜ Acceptance criteria are missing`. Without
  open points the section goes away: a ticket without `DoR` is ready for
  implementation. Write `⬜`, not checkboxes, which Markdown previews
  strike through
- **Acceptance criteria** — real checkboxes, measurable, in the third
  person; the tests of the ticket prove them
- **Not yet** — each point says "not yet"; name the ticket that does it
- **Work steps** — a checkbox list in the imperative; a step has no
  ticket of its own
- **Affected repos** — only when the ticket changes code repos
- **Epics** — the epic the ticket contributes to, or `No epic` for a
  ticket that serves a technical goal
- **Questions** — only when there are any
- Keep the plan short; write more only for complex tickets
- Wrap lines at 80 characters
- Embed mermaid diagrams when a picture says more than text
- Tickets written before this structure keep theirs and their name

## Keep the plan alive

- Update the plan when the implementation deviates from it
- Move answered questions from `Questions` into the plan or into a
  decision file
- Tick the work steps and acceptance criteria that are done, and set the
  status as the work goes on
- Set the requirements the ticket fulfilled to `done` when it is finished
- Mark the ticket `done` in `pm/<lang>/<quarter>/charts/schedule.md`, if the project
  has one
- Reference the plan from the blog post that closes the ticket
- Keep the file: the plan documents why things are the way they are

## After a ticket is pushed

- Once the branch that holds a new or changed epic or ticket is pushed,
  nothing more is to do for the plan: it lives in the repo and reaches
  the main branch with its branch
- A layer that connects a tool outside the repo replaces this section
  and says what follows the push

## Finish a ticket

- A ticket with code is finished when its work is published with
  `gg do publish`, not earlier
- After the publish, ask the user which ticket file the published work
  implements, and propose the best match: by what was published, its
  repos and the tickets in progress or in review. If it implements
  none, change nothing
- Set the status of that file to the done value of the repo, e.g.
  `Done`, in every language copy
- Then bring its epic in step, see
  [Keep each epic in step with its tickets](#keep-each-epic-in-step-with-its-tickets):
  an epic is finished when all its tickets are
- A ticket without code is finished by hand: its developer sets the
  status to done
- Do for every finished ticket what
  [Keep the plan alive](#keep-the-plan-alive) says about its
  requirements and the schedule
- Commit the change the way the repo commits. If this guide names a
  tool outside the repo that follows the plan, update it as that
  section says

## Plan the time

- A time plan is optional; make one when the user wants it or names a
  target date for the project
- The [schedule guide](schedule-guide.md) says how, `/gg-plan-schedule` runs
  it: it asks for the target date and the capacity, cuts the accepted
  requirements into tickets, estimates each one and draws the plan as a
  Gantt chart in `pm/<lang>/<quarter>/charts/schedule.md`
- Plan the time only on accepted requirements

## Start a quarter

Start the folder of a new quarter before the first file of that quarter
is written, e.g. `pm/en/2027-Q1` on the first ticket in January. Tell the
user, show what is carried over and commit it on its own as
`Start <yyyy>-Q<n>`.

Copy what still holds from the previous quarter:

| What                 | Copied into the new quarter                     |
| -------------------- | ----------------------------------------------- |
| `goals`              | the `proposed` and `active` goals               |
| `requirements`       | per area, the requirements not `done`/`dropped` |
| `team`               | everything                                      |
| `labels.md`          | everything                                      |
| `architecture`       | everything                                      |
| `ux`                 | everything                                      |
| `decisions`          | `000-index.md` without the superseded decisions |
| `charts/schedule.md` | the tickets not `done`, a fresh `History`       |
| `reports`            | the open points, by `/gg-plan-report`           |

Move the open tickets and bugs with `git mv` into `tickets` and `bugs`
of the new quarter: a ticket is open while it is not `done` in the
schedule and not all its requirements are `done`; ask the user when in
doubt. This is the only change to an older quarter.

Leave the rest where it was written: topics, decision files, finished
tickets, blog posts, meetings, prompts and the charts other than
the schedule. The new quarter starts without
them and links to them in the older quarter, e.g.
`../../2026-Q4/decisions/design-001.md`.

- Fix the links of the copied and moved files: links inside the quarter
  stay as they are, links to what stayed behind point into the older
  quarter
- Leave out an area of requirements whose requirements are all `done` or
  `dropped`; their IDs stay taken
- Add the new quarter to the `Status` of the goals carried over, e.g.
  `active since 2026-Q3`
- Point `README.md` to the new quarter
- Do the same in every language of the repo

## Plan a quarter

Start the quarter folder first, see [Start a quarter](#start-a-quarter).

Choose the goals the quarter works on: add new ones to `goals`, set the
goals carried over to `reached` or `dropped` when they are.

Derive the requirements from the goals and the topics together with the
user; add new ones and change the ones the goals change.

Update `architecture/architecture.md` when a goal changes the target
picture.

Derive tickets from the requirements; each ticket names the goal it serves
and the requirements it fulfils.

Update `charts/schedule.md`, if the project has one, and check the forecast
against the target date.

Check `team` and start the reports of the quarter with `/gg-plan-report`;
it carries the open points of the last quarter over.
