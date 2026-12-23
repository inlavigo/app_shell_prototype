<!--
@license
Copyright (c) inlavigo

Use of this source code is governed by terms that can be
found in the LICENSE file in the root of this package.
-->

# Leitfaden Projektmanagement-Repo

## Wissen, was ein PM-Repo ist <a id="know-what-a-pm-repo-is"></a>

- Ein Projektmanagement-Repo (PM-Repo) enthält Ziele, Anforderungen,
  Konzepte, Pläne, Zeitplan, Besprechungen, Entscheidungen und
  Blog-Beiträge eines Projekts — keinen Code
- Jedes Ticket gehört zu genau einem PM-Repo. Füge es dem Ticket vor jedem
  Code-Repo hinzu (siehe den `gg`-Entwicklungsleitfaden)
- Ein Ticket, das nur geplant wird, endet mit dem PM-Repo allein
- Anforderungen kommen vor Tickets: Erhebe sie zuerst mit dem Nutzer, siehe
  [Zuerst die Anforderungen erheben](#engineer-the-requirements-first)
- Halte jede Datei in jeder Sprache des Repos, siehe
  [Die Sprachen pflegen](#keep-the-languages)

## Das Repo so strukturieren <a id="structure-the-repo-like-this"></a>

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

- `pm` enthält alles, was das Projekt plant und schreibt, `doc` die
  Dokumentation, die zu keinem Quartal gehört. Beide haben einen Ordner pro
  Sprache, siehe [Die Sprachen pflegen](#keep-the-languages)
- In `pm/<lang>` liegt alles in einem Quartalsordner `<yyyy>-Q<n>`, unten
  `pm/<lang>/<quarter>` genannt. Nichts davon liegt neben den
  Quartalsordnern, damit das Repo über die Jahre nicht dicker und schwerer
  lesbar wird: Der neueste Quartalsordner enthält alles, was noch gilt, die
  älteren sind Geschichte
- Der neueste Quartalsordner ist das aktuelle Quartal. Lies und schreibe
  nur dort; ändere nie ein älteres Quartal
- Was am Ende eines Quartals noch gilt, wird in das nächste kopiert, siehe
  [Ein Quartal beginnen](#start-a-quarter)
- `doc/<lang>/guides` und `doc/<lang>/templates` kommen aus den
  DNA-Schichten; bearbeite sie nie
- `README.md` nennt das Projekt und verlinkt das aktuelle Quartal, seine
  aktiven Ziele und seine Anforderungen
- `architecture` — das Zielbild des Systems: `architecture.md` plus
  Diagramme in `img` als Mermaid-Dateien `.mmd`
- `blog` — ein Beitrag pro abgeschlossenem Ticket; existiert nur, wenn das
  Repo `doc/en/guides/blog-guide.md` aus der Schicht `dna_blog` hat, siehe
  unten
- `bugs` — eine Datei pro Bug; ein Bug wird zum Ticket, sobald er geplant
  wird
- `charts` — der Zeitplan `schedule.md` und jedes andere Diagramm des
  Quartals, siehe [Diagramme zeichnen](#draw-charts)
- `decisions` — eine Datei pro Entscheidung, `000-index.md` listet sie,
  siehe [Topics, Entscheidungen und UX schreiben](#write-topics-decisions-and-ux)
- `goals` — was das Projekt erreichen will und für wen; eine Datei pro
  Ziel, siehe unten
- `meetings` — eine Datei pro Besprechung, siehe
  [Die Besprechungen festhalten](#keep-the-meetings)
- `prompts` — Prompts, die es wert sind, aufbewahrt zu werden, z. B. der
  Prompt, der ein Ticket gestartet hat; eine Datei pro Prompt,
  `<yyyy>-<mm>-<dd>-<title>.md`
- `reports` — ein Bericht pro Person mit den Punkten, die ihr mitzuteilen
  sind, siehe [Den Menschen berichten](#report-to-the-people)
- `requirements` — was das Produkt tun oder sein muss; eine Datei pro
  Bereich, siehe unten
- `epics` — eine Datei pro Epic, `000-index.md` listet sie
  auf; ein Epic verlinkt seine Tickets und nimmt Schätzung und Status
  von ihnen, siehe
  [Jedes Epic im Takt seiner Tickets halten](#keep-each-epic-in-step-with-its-tickets)
- `team` — wer am Projekt arbeitet und in welchen Rollen, siehe
  [Das Team kennen](#know-the-team)
- `tickets` — eine Plan-Datei pro Ticket
- `topics` — eine Datei pro Produktthema: der Problemraum, siehe unten
- `ux` — die akzeptierten Aussagen über Oberfläche und Abläufe des
  Produkts, siehe unten
- `labels.md` — die Labels, nach denen die Tickets gruppiert werden, ein
  Abschnitt pro Label, siehe
  [Tickets über Labels gruppieren](#group-tickets-by-labels)
- Planungsdateien, die das ganze Quartal betreffen, etwa `plan.md`,
  `next-steps.md` oder `milestones.md`, liegen oben im Quartalsordner und
  werden ins nächste Quartal kopiert, solange sie gelten

## Ziele und Anforderungen unterscheiden <a id="tell-goals-and-requirements-apart"></a>

- Ein Ziel sagt **warum** und **für wen**: ein Ergebnis, das das Projekt
  will, z. B. „Vereine werten ihre Rennen ohne Desktop-Software aus“. Es
  lässt offen, wie es erreicht wird, und ist erledigt, wenn das Ergebnis da
  ist
- Eine Anforderung sagt, **was** das Produkt tun oder sein muss: eine
  prüfbare Aussage über das System, z. B. „die Ergebnisliste steht zwei
  Sekunden nach dem letzten Zieleinlauf bereit“. Sie sagt nichts darüber,
  wie es gebaut wird, und gilt, bis sie geändert oder verworfen wird
- Ein Ticket sagt **wie** und **wann**: ein Schritt, der Anforderungen im
  Dienst eines Ziels erfüllt
- Themen (Topics) enthalten den Problemraum — Belege und
  Nutzerbedürfnisse. Anforderungen sind die daraus abgeleiteten
  Verpflichtungen; schreibe keine Anforderungen in Themen
- Ziele und Anforderungen überdauern Quartale: Ein Ziel kann mehrere
  Quartale brauchen, eine Anforderung gilt so lange wie das Produkt. Darum
  werden die offenen in jedes neue Quartal kopiert, siehe
  [Ein Quartal beginnen](#start-a-quarter)

## Die Ziele schreiben <a id="write-the-goals"></a>

- Lege `pm/<lang>/<quarter>/goals/<title>.md` an, Titel in englischem
  Kebab-Case
- Verwende diese Abschnitte in dieser Reihenfolge:

```markdown
# <Title>

## Status

## Outcome

## Measure

## Requirements
```

- `Status` — `proposed`, `active`, `reached` oder `dropped`, dazu die
  Quartale, in denen am Ziel gearbeitet wurde, z. B.
  `active since 2026-Q3`. Ein Ziel ist `proposed`, bis das Team es
  bestätigt
- `Outcome` — ein Absatz: was sich ändert, für wen und warum es zählt
- `Measure` — woran wir erkennen, dass das Ziel erreicht ist
- `Requirements` — Links auf die aus dem Ziel abgeleiteten Anforderungen
- Lösche nie ein Ziel; setze es auf `reached` oder `dropped` und sage,
  warum

## Die Anforderungen schreiben <a id="write-the-requirements"></a>

- Gruppiere Anforderungen nach Bereich des Produkts, eine Datei pro
  Bereich: `pm/<lang>/<quarter>/requirements/<area>.md`, Bereich in
  englischem Kebab-Case
- Gib jeder Anforderung eine ID `req-<area>-<nnn>`, z. B.
  `req-results-001`; das Präfix hält sie von Entscheidungs-IDs getrennt.
  Verwende eine ID nie wieder und nummeriere nie um. Eine neue ID folgt auf
  die höchste des Bereichs über alle Quartale, da erledigte Anforderungen
  in älteren Quartalen zurückbleiben
- Schreibe jede Anforderung als eigenen Abschnitt:

```markdown
## req-results-001: Result list right after the race

- Status: accepted
- Priority: must
- Statement: The result list is ready two seconds after the last finisher
- Why: [results without desktop software](../goals/results-without-desktop-software.md),
  topic `timing`
- Acceptance: a race with 500 finishers shows the list within two seconds
```

- `Status` — `proposed`, `accepted`, `done` oder `dropped`
- `Priority` — `must`, `should` oder `could`; was gar nicht gewollt ist,
  ist `dropped`
- `Statement` — ein Satz dazu, was das Produkt tun oder sein muss, nie wie
- `Why` — das Ziel, dem sie dient, und das Thema, aus dem sie stammt
- `Acceptance` — die Prüfungen, die sie belegen; bei Bedarf ein
  Aufzählungspunkt pro Prüfung
- Ändere eine Anforderung an Ort und Stelle und sage, was sich wann
  geändert hat; eine ersetzte Anforderung wird auf `dropped` gesetzt und
  verlinkt ihre Nachfolgerin
- Eine kaputte `done`-Anforderung ist ein Bug, keine neue Anforderung

## Zuerst die Anforderungen erheben <a id="engineer-the-requirements-first"></a>

- Finde Ziele und Anforderungen gemeinsam mit dem Nutzer, eine Frage nach
  der anderen und mit Vorschlägen: Der
  [Leitfaden Requirements Engineering](requirements-guide.md) sagt, wie,
  `/gg-plan-requirements` führt es aus
- Tu es vor dem ersten Ticket, immer wenn
  `pm/<lang>/<quarter>/requirements` leer ist, und immer wenn die Arbeit
  eines Tickets von keiner akzeptierten Anforderung abgedeckt ist
- Plane und lege Tickets erst danach an. Bug-Tickets sind die Ausnahme:
  Sie nennen stattdessen ihre Bug-Datei
- `/gg-plan-intro` listet die Planungs-Skills auf und sagt, welcher als
  Nächstes kommt

## Das Team kennen <a id="know-the-team"></a>

- Halte in `pm/<lang>/<quarter>/team/people.md` fest, wer am Projekt
  arbeitet, ein Abschnitt pro Person:

```markdown
# People

- Sprint length: 2 weeks
- Hours per day: 8

## Anna

- Areas: result list, import of race data, the `timing_app` repo
- Days per week: 4
- Jira: anna
```

- Der Abschnittstitel ist der Vorname; die Dateinamen der Person
  verwenden ihn in Kleinbuchstaben und Kebab-Case: `anna`
- `Areas` — worum sich die Person kümmert: Features, Themen, Repos. Darüber
  werden Tickets Personen zugeordnet
- `Days per week` — wie viel der Woche die Person am Projekt arbeitet
- `Jira` — der Name, unter dem Jira die Person kennt: der Benutzername auf
  Jira Data Center oder Server, z. B. `anna`, die Atlassian-Konto-ID auf
  Jira Cloud; optional
- `Sprint length` — einmal, ganz oben; Standard zwei Wochen
- `Hours per day` — einmal, ganz oben: die Arbeitsstunden eines Tages,
  um Schätzungen in Tagen in Stunden umzurechnen; Standard 8
- Halte die Rollen in `pm/<lang>/<quarter>/team/roles.md` fest, ein
  Abschnitt pro Rolle. Beginne mit Developer, Product Owner, Management,
  Sales und Customer und ergänze die, die das Projekt braucht:

```markdown
# Roles

## Product Owner

- Responsible for: goals, requirements and their priority
- People: Anna
- Hears about: goals, requirements, decisions, schedule shifts
```

- `People` — die Vornamen aus `people.md`, die die Rolle haben. Dies ist
  die einzige Stelle, die sagt, wer welche Rolle hat; `people.md`
  wiederholt es nicht
- `Hears about` entscheidet, was in den Berichten der Personen in dieser
  Rolle landet. Kunden und Vertrieb hören von Ergebnissen und Terminen,
  nie von Interna wie Code, offenen Entscheidungen oder Schätzungen
- Eine Person kann mehrere Rollen haben und daher unter mehreren
  aufgeführt sein; ihr Bericht deckt alle ab
- Frage den Nutzer vor dem ersten Bericht nach dem Team; rate
  nie Personen oder Rollen
- Halte in `team` nur Vornamen, Bereiche und Rollen fest, außerdem das
  Jira-Konto und die Git-Benutzernamen; keine Kontaktdaten
- Frage nie nach E-Mail-Adressen und schreibe nie eine ins PM-Repo, weder
  in `team` noch sonst wohin. Bietet der Nutzer eine an, frage stattdessen
  nach dem Git-Benutzernamen oder dem Jira-Konto

## Topics, Entscheidungen und UX schreiben <a id="write-topics-decisions-and-ux"></a>

- Sie liegen direkt im Quartalsordner, neben `architecture`, `blog` und
  `bugs`; einen Ordner `concepts` gibt es nicht
- `topics` — eine Datei pro Produktthema: Belege, Anwendungsfälle,
  Nutzerbedürfnisse, was versucht wurde und was gilt; der Ort für Wissen
  über den Problemraum
- `decisions` — eine Datei pro Entscheidung, `<area>-<nnn>.md`, z. B.
  `design-001.md`; `000-index.md` listet alle Entscheidungen mit ID,
  Status, Datum, einer Zeile und offener Arbeit
- `ux` — akzeptierte Aussagen über Oberfläche und Abläufe des Produkts:
  welchen Objekten, Orten und Worten der Nutzer begegnet, und warum
- Schreibe eine Entscheidungsdatei mit: Titel, Status (proposed /
  accepted / superseded), Datum, maßgeblicher Quelle, offener Arbeit, der
  Entscheidung in einem Absatz
- Schreibe eine Entscheidung nie um; löse sie durch eine neue ab und
  verlinke in beide Richtungen

## Blog-Beiträge schreiben <a id="write-blog-posts"></a>

- Schreibe einen Beitrag nur, wenn `doc/en/guides/blog-guide.md` existiert;
  er kommt aus der Schicht `dna_blog`. Ohne ihn schreibe keinen Beitrag und
  überspringe den Rest dieses Abschnitts
- Folge dem Blog-Leitfaden für Inhalt und Vorlage
- Lege den Beitrag in `pm/<lang>/<quarter>/blog` des PM-Repos ab, im
  Quartal des Tages, an dem das Ticket abgeschlossen wird
- Benenne ihn `<yyyy>-<mm>-<dd>-<title>.md`, Titel in englischem Kebab-Case
- Ein Beitrag kann alle Repos des Tickets abdecken, die zur Organisation
  des PM-Repos gehören
- Schreibe nur Wissen der Organisation des PM-Repos
- Lass Repos anderer Organisationen im Ocean weg, auch wenn sie am Ticket
  beteiligt waren. Nenne sie nur als aktualisierte Abhängigkeiten:
  öffentlicher Paketname, Version und was das Update für die Repos dieser
  Organisation bedeutet; nie ihre Tickets, Pläne oder Interna

## Die Dateien benennen <a id="name-the-files"></a>

- Benenne ein Ticket `<nnn>-<title>.md`, siehe
  [Die Ticket-Datei schreiben](#write-the-ticket-file), z. B.
  `014-show-the-results-list.md`
- Stelle Bug-Dateien das Datum voran: `<yyyy>-<mm>-<dd>-`, dann die ID in
  Kleinbuchstaben und den Titel in englischem Kebab-Case:
  `2026-09-10-cdm-1317-infrastructure-discovery-server.md`. Ältere
  Ticket-Dateien heißen genauso und behalten ihren Namen
- Benenne Ziele, Anforderungsbereiche, Themen, UX-Dateien,
  Architekturdateien und Diagramme nach ihrem Thema, in englischem
  Kebab-Case
- Benenne Berichte `<name>.md`, wobei `<name>` der Vorname in
  Kleinbuchstaben und Kebab-Case ist
- Behalte die englischen Dateinamen in jeder Sprache bei

## Die Besprechungen festhalten <a id="keep-the-meetings"></a>

- Schreibe eine Datei pro Besprechung in `pm/<lang>/<quarter>/meetings`,
  benannt `<yyyy>-<mm>-<dd>-<topic>.md`, Thema in englischem Kebab-Case
- Verwende diese Abschnitte in dieser Reihenfolge:

```markdown
# <Topic> — <yyyy>-<mm>-<dd>

## Participants

## Topics

## Decisions

## Tasks
```

- `Participants` — die Vornamen aus `team/people.md`, dazu Gäste nach
  Rolle; nie Kontaktdaten
- `Decisions` — eine Zeile pro Entscheidung; eine Entscheidung, die das
  Produkt prägt, bekommt zusätzlich eine eigene Datei in
  `decisions`
- `Tasks` — eine Checkbox pro Aufgabe mit dem Vornamen der Person, die sie
  erledigt
- Mache aus Aufgaben, die das Produkt ändern, Tickets; verlinke das Ticket
  aus der Aufgabe

## Diagramme zeichnen <a id="draw-charts"></a>

- Lege jedes Diagramm des Quartals in `pm/<lang>/<quarter>/charts` ab,
  eine Markdown-Datei pro Diagramm mit dem Diagramm als Mermaid, z. B. den
  Zeitplan `schedule.md`, ein Burn-down oder die Verteilung der Tickets
- Benenne ein Diagramm nach seinem Thema, in englischem Kebab-Case
- Sage in einem Absatz über dem Diagramm, was es zeigt und aus welchen
  Dateien es gezeichnet wird, damit es neu gezeichnet werden kann
- Zeichne ein Diagramm neu, wenn sich seine Quellen ändern; bearbeite nie
  ein Diagramm eines älteren Quartals

## Die Sprachen pflegen <a id="keep-the-languages"></a>

- Dieses Repo hält seine Dateien in diesen Sprachen, die führende zuerst:
  `en`. Ändere sie in den `vars` von `dna/_dna.json`, unter dem
  Schlüssel `dna` + `Languages` in einem Wort, z. B. `"en,de"`
- Jede Datei von `pm` und `doc` existiert einmal pro Sprache, unter
  `pm/<lang>` und `doc/<lang>` mit gleichem Pfad und Dateinamen, wobei
  `<lang>` der zweibuchstabige Code der Sprache ist
- `README.md` ist Englisch, jede andere Sprache hat `README.<lang>.md`
- Schreibe die Datei der führenden Sprache zuerst, auch wenn der Nutzer
  eine andere spricht, dann die anderen Sprachen; ändere alle im selben
  Commit
- Übersetze Überschriften und Fließtext. Lass IDs, Dateinamen, Links, die
  Status- und Prioritätswerte und die Feldnamen der Anforderungen, wie sie
  sind, damit jede Kopie für Werkzeuge lesbar bleibt
- Halte alle Kopien inhaltlich und strukturell gleich; ein abgehakter
  Punkt in einem Bericht ist in allen abgehakt
- Die Leitfäden und Vorlagen kommen in jeder Sprache aus den DNA-Schichten;
  übersetze oder bearbeite sie nie

## Den Menschen berichten <a id="report-to-the-people"></a>

- Führe einen Bericht pro Person und Quartal in
  `pm/<lang>/<quarter>/reports/<name>.md`: die Punkte, die die Person
  erfahren muss, jeder mit einer Checkbox, die abgehakt wird, sobald er
  mitgeteilt ist
- Der [Leitfaden Berichte](report-guide.md) sagt, wie, `/gg-plan-report`
  führt es aus: Er sammelt, was sich für die Rollen und Bereiche der Person
  geändert hat, hängt es an und beginnt die Datei eines neuen Quartals mit
  den übernommenen offenen Punkten

## Wissen, wer Epics und Tickets schreibt <a id="know-who-writes-epics-and-tickets"></a>

- Die Entwickler legen die Tickets an und ändern sie
- Das Projektmanagement legt die Epics an und ändert ihren Text: der
  Product Owner oder die Projektleitung, siehe `team/roles.md`. Sonst
  niemand
- Ein Entwickler darf ein Epic in Takt mit seinen Tickets bringen, also
  Schätzung, Status und die Zeilen seines Abschnitts `Tickets`, und
  sonst nichts, siehe
  [Jedes Epic im Takt seiner Tickets halten](#keep-each-epic-in-step-with-its-tickets)
- Ein Entwickler, der Tickets gruppieren will, gibt ihnen ein Label,
  statt ein Epic anzulegen, siehe
  [Tickets über Labels gruppieren](#group-tickets-by-labels)
- Das ist eine Regel, an die sich das Team hält; kein Werkzeug erzwingt
  sie. Die KI hält sie für die Person ein, für die sie arbeitet:
  `team/roles.md` sagt, wer das Projektmanagement ist; frage nach, wenn
  der Nutzer dort nicht genannt ist

## Die Epics aus den Tickets ableiten <a id="derive-the-epics-from-the-tickets"></a>

Die Epics schreibt das Projektmanagement; die KI schlägt sie aus den
Tickets vor, siehe
[Wissen, wer Epics und Tickets schreibt](#know-who-writes-epics-and-tickets).
`/gg-epic` bietet das an, sobald Tickets noch kein Epic haben:

- Die offenen Tickets des aktuellen Quartals finden, die kein Epic in
  seinem Abschnitt `Tickets` verlinkt und die unter `Zahlt ein auf` kein
  Epic nennen. Fertige Tickets und Tickets mit `Kein Epic` auslassen:
  Sie dienen einem technischen Ziel
- Sie danach gruppieren, was ein Stakeholder am Ende bekommt: dasselbe
  Ziel, dieselben Anforderungen, derselbe Meilenstein, dieselbe Person,
  die es benutzt
- Je Gruppe ein Epic vorschlagen: einen Titel, der das Ergebnis aus
  Sicht des Stakeholders beschreibt, den Text des Epics, messbare
  Akzeptanzkriterien aus den Tickets, was noch nicht darin ist, die
  Tickets mit ihrem Lead und die Schätzung, siehe
  [Jedes Epic im Takt seiner Tickets halten](#keep-each-epic-in-step-with-its-tickets)
- Ein Epic bündelt mehrere Tickets und soll möglichst in einen Sprint
  passen. Übersteigt seine Schätzung, was das Team in einem Sprint
  schafft, siehe `team/people.md`, seine Teilung in Epics vorschlagen,
  die jedes für sich noch einen Mehrwert bringen; nachfragen, wenn sich
  keine solche Teilung findet
- Die Vorschläge dem Projektmanagement einzeln zeigen; es nimmt jeden
  an, ändert ihn oder lehnt ihn ab. Nur Angenommenes schreiben
- Für einen Entwickler kein Epic schreiben: die Vorschläge als Liste
  zeigen, die er dem Projektmanagement vorlegt, und bis dahin für jede
  Gruppe ein Label vorschlagen, siehe
  [Tickets über Labels gruppieren](#group-tickets-by-labels)
- Ein angenommenes Epic in jeder Sprache mit einer vorläufigen Nummer
  schreiben, der nächsten freien in `epics`, in `000-index.md`
  eintragen und unter `Zahlt ein auf` jedes seiner Tickets nennen
- Eine Überschrift des Epics weglassen, unter der nichts steht, statt
  einen Platzhalter wie `Bisher keine zugeordnet` zu schreiben; sie
  ergänzen, sobald sie Inhalt hat

## Jedes Epic im Takt seiner Tickets halten <a id="keep-each-epic-in-step-with-its-tickets"></a>

Ein Epic wird nicht geschätzt und nicht von Hand weitergezogen: Seine
Schätzung und sein Status folgen seinen Tickets, denen, die es in seinem
Abschnitt `Tickets` verlinkt, und denen, die es unter `Zahlt ein auf`
nennen. `/gg-epic` bringt bei jedem Lauf jedes Epic des aktuellen
Quartals in Takt:

- **Schätzung** — die Summe der Schätzungen seiner Tickets, in
  Personentagen. Ein Ticket nennt seine Schätzung im Feld `Schätzung`
  seines Status; alte Tickets ohne dieses Feld ihre erwartete Dauer in
  `charts/schedule.md`. Noch nicht geschätzte Tickets folgen mit Namen,
  z. B. `5 Personentage, Tickets 014 und 016 noch offen`; ist kein
  Ticket geschätzt, `offen`
- **Status** — bleibt, wie er ist, solange kein Ticket begonnen hat;
  bis dahin entscheidet die Definition of Ready, wenn das Repo eine
  führt. Sobald ein Ticket begonnen hat:
  - alle Tickets sind fertig: das Epic ist fertig
  - alle Tickets sind im Review oder fertig: das Epic ist im Review
  - sonst: das Epic ist in Arbeit
- Ein Ticket, das wieder geöffnet wird, zieht sein Epic zurück. Eine
  Zeile in `Tickets` ohne Ticket-Datei zählt als Ticket, das noch nicht
  begonnen hat
- Den Status eines Tickets aus dem Feld `Status` seiner Statustabelle
  lesen oder aus `done` in `charts/schedule.md`. Die Statuswerte nehmen,
  die das Repo für Epics und Tickets schon benutzt, z. B. `in Arbeit`,
  `QS`, `done`; sie bleiben in jeder Sprache gleich
- Das Ergebnis in jede Sprachfassung schreiben, Zahlen und Wörter in der
  Sprache der Fassung
- Zeigen, was sich geändert hat, Epic für Epic
- Auch die Zeilen des Abschnitts `Tickets` folgen den Tickets: die
  Zeile eines Tickets ergänzen, das das Epic unter `Zahlt ein auf`
  nennt, und eine Zeile anpassen, wenn ihr Ticket Titel oder Lead
  ändert
- Jeder darf das ausführen, auch Entwickler: Schätzung, Status und die
  Zeilen von `Tickets` sind die einzigen Teile eines Epics, die ein
  Entwickler ändert

## Tickets über Labels gruppieren <a id="group-tickets-by-labels"></a>

- Ein Label gruppiert Tickets quer zu den Epics, z. B. alle Bugs oder
  alles aus dem laufenden Sprint. Entwickler gruppieren ihre Tickets
  über Labels, ohne ein Epic anzulegen
- `pm/<lang>/<quarter>/labels.md` ist der Katalog der Labels: ein
  Abschnitt pro Label mit einer Zeile, die sagt, wann es verwendet wird.
  Jedes PM-Repo beginnt mit diesen Labels; ergänze die, die das Projekt
  braucht:

```markdown
# Labels

## bug

Das Ticket behebt etwas, das kaputt ist.

## kritisch

Das Ticket kann nicht warten: Es blockiert Nutzer oder andere Arbeit.

## nice-to-have

Das Ticket ist gewünscht, aber das Produkt funktioniert auch ohne.

## devops

Das Ticket ändert Build, Pipeline, Deployment oder Infrastruktur.

## next-sprint

Das Ticket ist für den Sprint nach dem laufenden eingeplant.

## current-sprint

Am Ticket wird im laufenden Sprint gearbeitet.
```

- Schreibe ein Label klein, seine Wörter mit Bindestrichen verbunden,
  ohne Leerzeichen, z. B. `nice-to-have`. Der Name ist in jeder Sprache
  gleich; nur seine Zeile wird übersetzt
- Ein Ticket nennt seine Labels in der Zeile `Labels` seiner
  Statustabelle, durch Kommas getrennt, z. B. `bug, kritisch`; ein Epic
  ebenso. Ohne Label bleibt der Wert leer
- Verwende nur Labels aus dem Katalog: Ein neues Label kommt zuerst in
  `labels.md`
- `current-sprint` und `next-sprint` werden von Hand gesetzt und
  entfernt: Nichts verschiebt sie, wenn ein Sprint beginnt oder endet
- Schlage immer, wenn ein Ticket angelegt wird, seine Labels vor: ein
  oder mehrere Labels aus dem Katalog, die zum Ticket passen
- Passt keines, schlage ein neues Label vor, mit einem Namensvorschlag.
  Enthält der Katalog ein Label, das diesem Namen ähnelt, schlage
  dieses vor statt eines neuen
- Der Nutzer bestätigt den Vorschlag, ändert ihn oder lehnt ihn ab.
  Schreibe die bestätigten Labels in die Zeile `Labels` jeder
  Sprachfassung und ein neues Label mit seiner Zeile in `labels.md`
  jeder Sprache

## Den Plan im Repo halten <a id="keep-the-plan-in-the-repo"></a>

- Epics und Tickets leben nur im Repo; es ist für beide die Quelle der
  Wahrheit, kein Werkzeug außerhalb hält eine Kopie

## Die Design-Schichten nutzen <a id="use-the-design-layers"></a>

- Plane mit den sieben Schichten des Produktdesigns; die Schicht
  `dna_design_layers` liefert den
  [Leitfaden zu den Schichten](layers-guide.md), einen Leitfaden pro
  Schicht und die `/layers-*`-Skills
- Führe `/layers-orient` aus, bevor du ein Ticket planst, das das Produkt
  ändert; es nennt die Schicht, die zuerst Aufmerksamkeit braucht
- Schreibe das Ergebnis jeder Schicht ins PM-Repo:

| Schicht                                           | Landet in                     |
| ------------------------------------------------- | ----------------------------- |
| Beobachtetes Verhalten, Domäne, Nutzerbedürfnisse | `topics`                      |
| Produktstrategie                                  | `goals`                       |
| Wozu Bedürfnisse und Strategie verpflichten       | `requirements`                |
| Konzeptmodell, Interaktionsablauf                 | `ux`, `architecture`          |
| Oberfläche                                        | `ux`                          |
| Jede Entscheidung auf dem Weg                     | `decisions`                   |

- Plane kein Ticket auf einer Schicht, deren Fundament schwach ist; plane
  zuerst das Fundament oder sage klar, dass das Ticket eine Wette ist

## Ein Ticket planen <a id="plan-a-ticket"></a>

Die Tickets legen die Entwickler an und ändern sie, die Epics das
Projektmanagement, siehe
[Wissen, wer Epics und Tickets schreibt](#know-who-writes-epics-and-tickets).
Ein Ticket sagt, wie ein Ziel erreicht wird, auch ein technisches. Es muss
kein lieferbares Inkrement bauen, und sein Entwickler darf es selbst
abnehmen.

Lege die Aufgabe fest: ein paar Sätze dazu, was erreicht wird und für
wen.

Liste die Anforderungen, die das Ticket erfüllt, per ID auf. Deckt keine
akzeptierte Anforderung die Arbeit ab, halte an und erhebe die
Anforderungen zuerst mit dem Nutzer, siehe
[Zuerst die Anforderungen erheben](#engineer-the-requirements-first).

Schreibe messbare Akzeptanzkriterien. Plane die Tests, die jedes
nachweisen; wo kein automatisierter Test möglich ist, schlage eine
manuelle Testroutine vor.

Liste unter `Noch nicht` auf, was bewusst weggelassen wird, und die
Arbeitsschritte der Reihe nach, jeden mit seiner Bearbeitung.

Nenne die betroffenen Repos und was sich in jedem ändert, wenn das Ticket
Code ändert.

Sammle die offenen Fragen; kläre sie mit dem Nutzer vor der Umsetzung.

Verlinke die Ziele, Anforderungen, Meilensteine, Entscheidungen und
Themen, auf denen der Plan beruht.

Schlage eine Schätzung in Personentagen vor und lass den Nutzer sie
bestätigen oder ändern. Niemand muss schätzen: Die Schätzung darf
`offen` bleiben.

Schlage die Labels des Tickets vor und lass den Nutzer sie bestätigen,
siehe [Tickets über Labels gruppieren](#group-tickets-by-labels).

Zeige nach dem Anlegen des Tickets die aktuellen Epics und lass den
Nutzer das wählen, auf das das Ticket einzahlt, oder `Kein Epic`.
Schreibe die Wahl unter `Zahlt ein auf` und trage das Ticket in den
Abschnitt `Tickets` des gewählten Epics ein. Diese Zeile bringt das Epic
in Takt mit seinen Tickets; ändere sonst nichts am Epic.

Lass den Nutzer den Plan prüfen und überarbeite ihn, bis er ihn bestätigt.

## Die Ticket-Datei schreiben <a id="write-the-ticket-file"></a>

- Lege `pm/<lang>/<quarter>/tickets/<nnn>-<title>.md` an: die nächste
  freie dreistellige Nummer des Ordners, den Titel in englischem
  Kebab-Case, ohne Prefix. Epics und Tickets werden getrennt gezählt
- Verwende diese Abschnitte in dieser Reihenfolge:

```markdown
# <nnn>: <Was zu tun ist, im Imperativ>, damit <Zweck>

## Aufgabe

<Wer was braucht und wozu; normaler Text, kein Zitat>

## Status

| Feld | Wert |
| ---: | --- |
| Status: | Todo |
| Sprint: | <Sprint> |
| Lead: | <Lead> |
| Support: | <wer an einem Schritt arbeitet oder Sparring gibt, nicht der Lead> |
| Abnahme: | <wer das Ticket abnimmt> |
| Schätzung: | <Personentage, oder offen> |
| Labels: | <Label>, <Label> |
| Source: | <wer es angestoßen hat, Datum> |

## DoR

- ⬜ Das Ticket wurde mit Kollegen besprochen
- ⬜ Alle wichtigen Bestandteile sind vorhanden: Aufgabe, Lead,
  Akzeptanzkriterien, Arbeitsschritte, Zahlt ein auf
- ⬜ Das Ticket ist einem Epic zugeordnet, oder `Kein Epic` ist gewählt

## Akzeptanzkriterien

- [ ] <Messbares Kriterium>

## Noch nicht

- Noch kein <Feature>, siehe Ticket <nnn>

## Arbeitsschritte

- [ ] <Schritt im Imperativ> (Bearbeitung: <Name>, Sparring: <Name>)

## Betroffene Repos

## Zahlt ein auf

- Anforderungen
  - <Ein Satz, der die Anforderung zusammenfasst>: [<ID>](<Link>)
- Ziele
  - <Ziel>
- Meilensteine
  - <Meilenstein>
- Epics
  - [<Nummer>](../epics/<Datei>.md): <Titel des Epics>

## Fragen

- <Frage>
```

- Die Vorlage zeigt jeden möglichen Abschnitt. Lass eine Überschrift
  weg, unter der nichts steht, auch eine Gruppe unter `Zahlt ein auf`,
  statt einen Platzhalter wie `Bisher keine zugeordnet` oder `-` zu
  schreiben; ergänze sie, sobald sie Inhalt hat
- **Status** — nicht begonnen, in Arbeit, im Review oder fertig, z. B.
  `Todo`, `In Arbeit`, `QS`, `Done`; die Werte, die das Repo wählt,
  bleiben in jeder Sprache gleich. Die Entwickler setzen ihn; die KI
  setzt ihn nur, um ein Ticket abzuschließen, siehe
  [Ein Ticket abschließen](#finish-a-ticket). Status und Schätzung des
  Epics folgen ihm, siehe
  [Jedes Epic im Takt seiner Tickets halten](#keep-each-epic-in-step-with-its-tickets)
- **Schätzung** — in Personentagen, `offen`, solange es keine gibt.
  Niemand muss schätzen: Beim Anlegen des Tickets schlägt die KI eine
  Schätzung vor, und der Nutzer bestätigt sie, ändert sie oder lässt sie
  `offen`
- **Labels** — die Labels des Tickets, durch Kommas getrennt, siehe
  [Tickets über Labels gruppieren](#group-tickets-by-labels)
- **DoR** — die Definition of Ready zeigt nur offene Punkte: Entferne
  einen Punkt, sobald er erfüllt ist. Nenne unter dem zweiten Punkt jeden
  fehlenden Bestandteil als eigenen Punkt, z. B.
  `- ⬜ Akzeptanzkriterien fehlen`. Ohne offene Punkte entfällt der
  Abschnitt: Ein Ticket ohne `DoR` ist bereit zur Umsetzung. Schreibe
  `⬜`, keine Checkboxen, die Markdown-Vorschauen durchstreichen
- **Akzeptanzkriterien** — echte Checkboxen, messbar, in der dritten
  Person; die Tests des Tickets weisen sie nach
- **Noch nicht** — jeder Punkt sagt „noch nicht“; nenne das Ticket, das
  ihn umsetzt
- **Arbeitsschritte** — eine Checkbox-Liste im Imperativ; ein Schritt hat
  kein eigenes Ticket
- **Betroffene Repos** — nur, wenn das Ticket Code-Repos ändert
- **Epics** — das Epic, auf das das Ticket einzahlt, oder
  `Kein Epic` für ein Ticket, das einem technischen Ziel dient
- **Fragen** — nur, wenn es welche gibt
- Halte den Plan kurz; schreibe mehr nur bei komplexen Tickets
- Brich Zeilen bei 80 Zeichen um
- Bette Mermaid-Diagramme ein, wenn ein Bild mehr sagt als Text
- Tickets, die vor diesem Aufbau geschrieben wurden, behalten ihren
  Aufbau und ihren Namen

## Den Plan lebendig halten <a id="keep-the-plan-alive"></a>

- Aktualisiere den Plan, wenn die Umsetzung von ihm abweicht
- Verschiebe beantwortete Fragen aus `Fragen` in den Plan oder in eine
  Entscheidungsdatei
- Hake erledigte Arbeitsschritte und erfüllte Akzeptanzkriterien ab und
  setze den Status, während die Arbeit vorangeht
- Setze die Anforderungen, die das Ticket erfüllt hat, auf `done`, wenn es
  abgeschlossen ist
- Markiere das Ticket in `pm/<lang>/<quarter>/charts/schedule.md` mit
  `done`, falls das Projekt einen Zeitplan hat
- Verweise im Blog-Beitrag, der das Ticket abschließt, auf den Plan
- Behalte die Datei: Der Plan dokumentiert, warum die Dinge so sind, wie
  sie sind

## Nachdem ein Ticket gepusht ist <a id="after-a-ticket-is-pushed"></a>

- Sobald der Branch gepusht ist, der ein neues oder geändertes Epic oder
  Ticket enthält, ist für den Plan nichts weiter zu tun: Er liegt im
  Repo und kommt mit seinem Branch auf den Hauptzweig
- Eine Schicht, die ein Werkzeug außerhalb des Repos anbindet, ersetzt
  diesen Abschnitt und sagt, was auf den Push folgt

## Ein Ticket abschließen <a id="finish-a-ticket"></a>

- Ein Ticket mit Code ist abgeschlossen, wenn seine Arbeit mit
  `gg do publish` veröffentlicht ist, nicht früher
- Frage nach dem Publish den Nutzer, welche Ticket-Datei die
  veröffentlichte Arbeit umsetzt, und schlage die beste Entsprechung
  vor: nach dem, was veröffentlicht wurde, seinen Repos und den Tickets
  in Arbeit oder im Review. Setzt sie keine um, ändere nichts
- Setze den Status dieser Datei auf den Fertig-Wert des Repos, z. B.
  `Done`, in jeder Sprachfassung
- Bringe danach ihr Epic in Takt, siehe
  [Jedes Epic im Takt seiner Tickets halten](#keep-each-epic-in-step-with-its-tickets):
  Ein Epic ist abgeschlossen, wenn alle seine Tickets es sind
- Ein Ticket ohne Code wird von Hand abgeschlossen: Sein Entwickler
  setzt den Status auf fertig
- Tue für jedes abgeschlossene Ticket, was
  [Den Plan lebendig halten](#keep-the-plan-alive) zu seinen
  Anforderungen und zum Zeitplan sagt
- Committe die Änderung so, wie das Repo committet. Nennt dieser
  Leitfaden ein Werkzeug außerhalb des Repos, das dem Plan folgt,
  aktualisiere es, wie jener Abschnitt sagt

## Die Zeit planen <a id="plan-the-time"></a>

- Ein Zeitplan ist optional; erstelle einen, wenn der Nutzer ihn will
  oder einen Zieltermin für das Projekt nennt
- Der [Leitfaden Zeitplan](schedule-guide.md) sagt, wie,
  `/gg-plan-schedule` führt es aus: Er fragt nach Zieltermin und
  Kapazität, schneidet die akzeptierten Anforderungen in Tickets, schätzt
  jedes und zeichnet den Plan als Gantt-Diagramm in
  `pm/<lang>/<quarter>/charts/schedule.md`
- Plane die Zeit nur auf akzeptierten Anforderungen

## Ein Quartal beginnen <a id="start-a-quarter"></a>

Lege den Ordner eines neuen Quartals an, bevor die erste Datei dieses
Quartals geschrieben wird, z. B. `pm/en/2027-Q1` beim ersten Ticket im
Januar. Sage es dem Nutzer, zeige, was übernommen wird, und committe es
für sich als `Start <yyyy>-Q<n>`.

Kopiere, was aus dem Vorquartal noch gilt:

| Was                  | In das neue Quartal kopiert                          |
| -------------------- | ---------------------------------------------------- |
| `goals`              | die Ziele mit `proposed` und `active`                |
| `requirements`       | pro Bereich die Anforderungen nicht `done`/`dropped` |
| `team`               | alles                                                |
| `labels.md`          | alles                                                |
| `architecture`       | alles                                                |
| `ux`                 | alles                                                |
| `decisions`          | `000-index.md` ohne die abgelösten Entscheidungen    |
| `charts/schedule.md` | die Tickets nicht `done`, eine frische `History`     |
| `reports`            | die offenen Punkte, per `/gg-plan-report`            |

Verschiebe die offenen Tickets und Bugs mit `git mv` in `tickets` und
`bugs` des neuen Quartals: Ein Ticket ist offen, solange es im Zeitplan
nicht `done` ist und nicht alle seine Anforderungen `done` sind; frage
den Nutzer im Zweifel. Das ist die einzige Änderung an einem älteren
Quartal.

Lass den Rest, wo er geschrieben wurde: Themen, Entscheidungsdateien,
abgeschlossene Tickets, Blog-Beiträge, Besprechungen, Prompts und die
Diagramme außer dem Zeitplan. Das neue Quartal beginnt ohne sie und
verlinkt sie im älteren Quartal, z. B.
`../../2026-Q4/decisions/design-001.md`.

- Korrigiere die Links der kopierten und verschobenen Dateien: Links
  innerhalb des Quartals bleiben, wie sie sind, Links auf das
  Zurückgebliebene zeigen ins ältere Quartal
- Lass einen Anforderungsbereich weg, dessen Anforderungen alle `done`
  oder `dropped` sind; ihre IDs bleiben vergeben
- Ergänze das neue Quartal im `Status` der übernommenen Ziele, z. B.
  `active since 2026-Q3`
- Lass `README.md` auf das neue Quartal zeigen
- Mache dasselbe in jeder Sprache des Repos

## Ein Quartal planen <a id="plan-a-quarter"></a>

Lege zuerst den Quartalsordner an, siehe
[Ein Quartal beginnen](#start-a-quarter).

Wähle die Ziele, an denen das Quartal arbeitet: Füge neue zu `goals` hinzu,
setze übernommene Ziele auf `reached` oder `dropped`, wenn sie es sind.

Leite die Anforderungen gemeinsam mit dem Nutzer aus den Zielen und Themen
ab; füge neue hinzu und ändere die, die die Ziele verändern.

Aktualisiere `architecture/architecture.md`, wenn ein Ziel das Zielbild
ändert.

Leite Tickets aus den Anforderungen ab; jedes Ticket nennt das Ziel, dem es
dient, und die Anforderungen, die es erfüllt.

Aktualisiere `charts/schedule.md`, falls das Projekt einen Zeitplan hat,
und prüfe die Prognose gegen den Zieltermin.

Prüfe `team` und beginne die Berichte des Quartals mit `/gg-plan-report`;
es übernimmt die offenen Punkte des letzten Quartals.
