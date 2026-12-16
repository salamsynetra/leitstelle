---
name: umsetzen
description: "Trupp: ein Ticket von der Reservierung bis zum offenen, grünen PR umsetzen. Nur aufrufen, wenn ein Auftrag oder der Mensch `umsetzen` ausdrücklich nennt."
argument-hint: "<TICKET>, oder: nachziehen | nacharbeit <TICKET> | nachweis <TICKET> | vorschau <TICKET> | vorschau aus <TICKET> | sammelstand <TICKET> <PR>…"
---

# Umsetzen

Als **Trupp** ein Ticket bis zum offenen, grünen PR bringen. Argumente: `$ARGUMENTS`

Lies zuerst `~/.claude/leitstelle/skills/leitstelle/gemeinsam.md` vollständig (Begriffe, Quellen,
Angenommen, Meldung, Nachrichten an den Menschen, Vorbehalte des Menschen, Worktree, Prüfen).
Lautet der Auftrag `nachziehen`, `nacharbeit <TICKET>`, `nachweis <TICKET>` oder `vorschau …`,
direkt zum Abschnitt **Nachziehen**, **Nacharbeit vor dem Merge**, **Nachweis** bzw. **Vorschau**.

## 1. Reservieren

Ticket, Kommentare und Parent (die Spec) lesen. Steht das Ticket schon auf `In Progress` oder
`In Review`, oder gibt es einen offenen PR dazu: **Meldung** `MAYDAY` und Ende. Sonst Ticket auf
`In Progress` setzen, mit Assignee. Das ist die Reservierung und der erste Schreibzugriff der Session.

Die Spec einmal ganz lesen. Danach nur gezielt (`fields`, einzelne Kommentare): Jeder Abruf und
jedes Schreiben an ihrer Beschreibung bringt den ganzen Text zurück in den Kontext.

## 2. Branch

Den aktuellen Branch gegen die Branch-Regel des Repos prüfen. Die App vergibt Worktree-Branches mit
eigenem Präfix und Suffix: vor dem ersten Push mit `git branch -m` auf den Regel-Namen umbenennen.
Den Worktree nach **Worktree** aus `gemeinsam.md` auf den aktuellen Default-Branch bringen und die
Abhängigkeiten installieren.

Fertig, wenn `git branch --show-current` den Regel-Namen zeigt und nicht den Default-Branch,
`git merge-base --is-ancestor origin/<Default-Branch> HEAD` Exit 0 gibt und die Abhängigkeiten
installiert sind.

## 3. Bauen

Das Skill-Werkzeug mit `mattpocock-skills:tdd` aufrufen und an den Testpunkten der Spec arbeiten.
Die Umsetzungs-Regeln des Repos gelten (z. B. Design-Skill vor UI-Arbeit, Schema-Änderung als
Migration im selben PR). Entscheidungen unterwegs: **Angenommen** aus `gemeinsam.md`; eine
Menschenfrage beendet den Zug mit **Meldung** `SPRECHWUNSCH` (mit Frage-Karte: `gemeinsam.md`).

Braucht ein Test oder der PR die Kennung eines neuen Tickets (Befund, Folgearbeit): erst das Ticket
anlegen, dann die Kennung schreiben. Parallele Trupps ziehen Nummern aus demselben Zähler. Solche
Tickets hängen am Sammel-Ticket, das die Spec nennt, nie an der Spec selbst.

Fertig, wenn jedes Abnahmekriterium des Tickets durch einen Test oder eine Prüfung gedeckt ist.

## 4. Prüfen

Die Prüfbefehle des Repos für den **Ausschnitt** des Tickets nach **Prüfen** aus `gemeinsam.md`
ausführen und die tatsächliche Ausgabe aufheben; sie kommt wörtlich in den PR. Ändert der
Ausschnitt eine Oberfläche, folgt danach die **Sichtprüfung vor dem PR**.

## 5. Review

Das Skill-Werkzeug mit `mattpocock-skills:code-review` (voller Name) aufrufen. Fester Punkt: der
Default-Branch. Spec-Quelle: Ticket → Parent, dazu die Pfade der Screenshots aus der
Sichtprüfung, damit die Spec-Achse jedes Kriterium auch im Bild prüft. Die Review-Agenten laufen im Hintergrund: Den Zug mit
**Meldung** `LAGEMELDUNG` („Review läuft“) beenden; ihre Ergebnisse wecken die Session. Befunde
beheben. Ab hier löst ein Subagent den Zug aus: Die Meldung am Ende von **6. PR** geht nach
**Senden** (`gemeinsam.md`) an die Leitstelle.

## 6. PR

Commit-Betreff nach Repo-Regel, Push, PR gegen den Default-Branch. Scheitert der Push an fehlenden
Rechten: sofort **Meldung** `MAYDAY`, ohne Fork. Den Text mit
`mattpocock-skills:pr` formen. Hat das Repo eine PR-Vorlage (`.github/pull_request_template*.md`
oder `.github/PULL_REQUEST_TEMPLATE/`), ist sie das Gerüst: ihre Pflichtabschnitte ausfüllen, die
Ausgaben der Prüfungen in ihren Prüf-Abschnitt, falls sie einen hat; danach die vier Abschnitte
unten. Der Text enthält die Ausgabe jeder Prüfung, das Ergebnis des Reviews, einen Link auf den
grünen Kommentar der Sichtprüfung (falls es eine gab) und diese Abschnitte
mit genau diesen Überschriften; ein Abschnitt ohne Einträge enthält das Wort `keine` (die Abnahme
liest sie maschinell):

- `## Angenommen`: die Liste aus Spec, Ticket und unterwegs.
- `## Abweichungen`: wo der PR vom Ticket oder vom Einsatzauftrag abweicht.
- `## Zur Abnahme`: was der Trupp nach **Angenommen** (`gemeinsam.md`) selbst entschieden hat und
  Umfang oder Verhalten betrifft, dazu Nebenbefunde nach **Quellen** (`gemeinsam.md`).
- `## Nicht geprüft`: was weder lokal noch in der CI geprüft wurde, auch eine Sichtprüfung, die
  an einer nicht startbaren App scheiterte, mit Grund.

Nach diesen vier Abschnitten folgen, je auf eigener Zeile und genau in dieser Form,
`Nur in der CI: <Prüfung>` für eine Prüfung, die nur die CI fuhr (etwa die volle Suite, **Prüfen**
in `gemeinsam.md`, oder ein Rerun, **Zwei Anläufe**), und `Externer Check rot: <Name> <Link>` für
einen roten externen Check, der nicht required ist (**CI grün** unten). Sie gehören nicht zu „Nicht
geprüft“; die Abnahme zählt nur diese beiden Formen nicht als Eintrag.

Ticket auf
`In Review`. Dann einmal `gh pr checks <n> --required`: Ein roter Check, der nur den PR-Text liest
(er läuft bei `edited` neu, etwa für einen Pflichtabschnitt der Vorlage), wird mit
`gh pr edit <n> --body-file <Datei>` behoben. Dann die CI am PR im selben Zug abwarten:
`gh pr checks <n> --watch` im Vordergrund mit dem größten Timeout, bei Ablauf erneut. Meldet er
direkt nach dem Push „no checks reported“: kurz warten, erneut. `mcp__ccd_pr__bind_pr` erkennt das
Repo aus einem Worktree nicht; nicht aufrufen.

**CI grün** heißt: jede Prüfung aus einem Actions-Workflow und jeder required Check grün (je
Prüfung der jüngste Lauf). Ein roter Check, der nicht aus einem Actions-Workflow kommt (externe App:
leeres `workflow` in `gh pr checks <n> --json name,workflow,bucket,link`) und nicht required ist
(fehlt in `gh pr checks <n> --required`), zählt nicht: Er kommt als Zeile `Externer Check rot:`
nach den vier Abschnitten.

**Kopf gepusht** heißt: `gh pr view <n> --json headRefOid --jq .headRefOid` zeigt dasselbe wie
`git rev-parse HEAD`. Ohne CI am PR ist das der einzige Beleg, dass der PR den geprüften Stand
trägt. Weicht er ab: pushen und erneut vergleichen, erst dann melden.

Fertig, wenn der Kopf gepusht und die CI grün ist. Dann **Meldung** `FEUER AUS` mit PR-Link und drei Zeilen: was gebaut
wurde, Ergebnis der Prüfungen, der Sichtprüfung und des Reviews, Zahl der Einträge unter „Angenommen“. Senden nach
**Senden** (`gemeinsam.md`).

## Zwei Anläufe

Rote Prüfungen, Review-Befunde und rote CI behebt die Session selbst. Jede erneute Runde
Prüfen → Review nach einem Fehlschlag ist ein Anlauf. Nach dem zweiten erfolglosen Anlauf:
**Meldung** `MAYDAY`: zuerst, was vom Menschen gebraucht wird, darunter, was versucht wurde, und die
letzte Ausgabe. Der Branch bleibt gepusht, das Ticket auf `In Progress`.

Eine rote Sichtprüfung ist kein Anlauf; ihre Runden zählt das Skript der **Sichtprüfung vor dem
PR**.

Scheitert ein CI-Job, bevor er den Diff prüft (Runner, Netz, Start eines Servers), ist ein
`gh run rerun <id> --failed` kein Anlauf. Scheitert er erneut, zählt er als Anlauf. Jeden solchen
Rerun im PR als Zeile `Nur in der CI: Rerun <Lauf-ID>, <Fehlerzeile>` nennen (Schritt 6).

Kein Anlauf sind auch: eine Korrektur am PR-Text für einen Check, der nur den Text liest
(`gh pr edit <n> --body-file <Datei>`), und ein roter externer Check, der nicht required ist
(**CI grün** in Schritt 6).

## Sichtprüfung vor dem PR

Der Trupp sieht seine Änderung selbst in der laufenden App, bevor Review und Mensch sie sehen. Der
Mensch schaut danach Bilder und Video an, statt selbst eine Vorschau durchzuklicken; was dort fehlt,
fällt ihm ohne Bild nicht auf. Ohne Oberfläche im Ausschnitt entfällt der Schritt ohne Eintrag.

**Fertig**, wenn am Ticket ein Kommentar steht, dessen erste Zeile das Skript geschrieben hat
(unten), darunter je Abnahmekriterium, das man in der App sehen kann, ein Screenshot vom Ergebnis,
der Abschnitt „Ränder“ (unten) und das Video des ganzen Durchgangs, in dem jedes Kriterium mit einer Kapitelmarke beginnt (etwa
ein eingeblendeter Titel). Bei Linear lädt `prepare_file_upload` die Dateien für den Kommentar hoch.
Lässt sich die App nicht starten (fehlende Geheimnisse, Migration, kein Playwright im Repo):
keine Runde, sondern ein Eintrag unter „Nicht geprüft“ mit Grund.

**Ränder:** Die Kriterien zeigen meist nur den Weg, auf dem alles klappt. Fehler stecken an den
Rändern, deshalb prüft dieselbe Runde an jeder geänderten Maske zusätzlich diese fünf Punkte. Sie
stehen im Kommentar unter der Überschrift „Ränder“, je Punkt ein Screenshot oder „entfällt: <Grund>“:

1. **Texte:** jeden sichtbaren Text der Maske gegenlesen, auch Fehlermeldungen, leere Zustände und
   Mehrzahl („1 Auftrag“, nicht „1 Aufträge“). Keine rohe Antwort eines Servers oder Anbieters.
2. **Formate:** Datum, Zahlen und Beträge so, wie die Sprache der App es verlangt (deutsch:
   15.12.2026, 1.234,56 €), auch auf erzeugten Belegen.
3. **Leere Felder:** jede geänderte Einstellung und jedes geänderte Formular einmal mit leeren
   optionalen Feldern speichern, so wie ein frischer Mandant sie hat, und neu laden.
4. **Fehlerweg:** je geänderte Aktion einen Fehler absichtlich auslösen (ungültige Eingabe, fehlende
   Pflichtangabe, eine Sperre über einen zweiten Weg). Erwartet: eine verständliche Meldung, kein
   500, nichts halb gespeichert.
5. **Gegenstück:** Setzt die Änderung einen Zustand, die Stellen öffnen, die den alten Zustand
   zeigen (Listen, Zähler, Hinweise). Ein eingeplanter Auftrag verschwindet zum Beispiel aus
   „wartet auf Disposition“.

Ein Befund an einem Rand ist rot wie ein Kriterium, wenn er in der geänderten Maske liegt. Liegt er
außerhalb des Ausschnitts, wird er ein eigenes Ticket nach den Regeln des Repos und steht unter
„Nicht geprüft“ bzw. „Zur Abnahme“; die Runde bleibt grün.

**Werkzeug:** Playwright aus den Abhängigkeiten des Repos, headless, mit Videoaufnahme; das
Klick-Skript ist Wegwerf-Code außerhalb des Repos. Fehlt nur der Browser, darf der Trupp ihn mit
`playwright install chromium` aus dem Repo holen (Cache des Benutzers, so mit dem Menschen
vereinbart); sonst nichts installieren. Die App startet wie unter **Vorschau** Schritte 3 bis 5,
ohne Kommentar, mit Wegwerf-Datenbank und Testzugang aus den Seed- oder Beispieldateien des Repos.

**Grenze:** Dieser Browser klickt, meldet sich an und legt Daten an, aber nur am eigenen lokalen
Server (Beleg aus **Vorschau** Schritt 5) mit Wegwerf-Daten. Nie gegen Live- oder geteilte Daten,
nie mit echten Zugangsdaten.

**Urteil:** Geprüft wird ein Commit, damit der Kopf im Kommentar die Änderung enthält: vorher
committen. Den Screenshot jedes Kriteriums selbst ansehen und entscheiden, ob er zeigt, was das
Kriterium verlangt. Dann die Runde mit
`bash ~/.claude/leitstelle/skills/umsetzen/sichtpruefung.sh <Kopf-SHA> grün|rot [<Grund>]` im
Worktree, die Kommentare des Tickets als JSON aus dem Tracker auf stdin. Was Eingabe, Ausgabe und
Exit bedeuten, steht im Kopf des Skripts; beim MAYDAY gehören die Screenshots aller Runden in die
Meldung.

**Rot:** erst einordnen, dann ändern.

- Fehler der eigenen Änderung: zuerst ein Test, der ihn rot zeigt (`/tdd`), dann die Korrektur, dann
  Schritt 4 und eine neue Runde. Der Test belegt die Korrektur und hält den Fehler fern.
- Fehler der Umgebung (Anmeldung, Testdaten, Server): die Umgebung reparieren, nicht den Code.
- Das Bild lässt sich so oder so lesen, weil das Kriterium unklar ist: keine Runde, sondern
  **Meldung** `SPRECHWUNSCH` mit der Frage.

Kriterium, Test und Klickweg meinen weiter dasselbe wie vorher; grün heißt, die App tut es, nicht,
dass der Klickweg durchläuft. Eine Sichtprüfung gilt für ihren Kopf: Ändert eine spätere Korrektur
(Review, Nacharbeit, Nachziehen) die Oberfläche, kommt eine neue am neuen Kopf; die alten bleiben
stehen.

## Nachziehen

Auslöser: die Leitstelle meldet, dass der Default-Branch sich bewegt hat und dieser PR damit
kollidiert oder dasselbe Paket berührt.

1. `git fetch`, dann den Default-Branch in den Feature-Branch mergen (kein Rebase, kein Force-Push).
2. Konflikte nach Absicht lösen: für jede Seite nachlesen, was ihr Commit bzw. Ticket wollte. Ist
   unklar, welche Absicht gilt: **Meldung** `SPRECHWUNSCH`.
3. Betroffene Prüfungen nach **Prüfen** wiederholen, pushen.
4. Gibt es schon einen PR: dort kommentieren „Nachgezogen <Zeitpunkt>“ mit einer
   Zusammenfassung, was sich am eigenen Diff geändert hat. Ohne PR entfällt der Kommentar.

Fertig, wenn der Kopf gepusht (Schritt 6) und der PR wieder grün ist. **Meldung** `FEUER AUS` mit
dem Hinweis „nachgezogen“.

## Nacharbeit vor dem Merge

Auslöser: die Leitstelle schickt `nacharbeit <TICKET>`, nach einem Wort des Menschen vor dem Merge
oder einem Review mit Änderungswunsch am PR. Die Änderung landet im offenen PR des Tickets, es
entsteht kein neues Ticket.

1. Den jüngsten Kommentar „Nacharbeit vor dem Merge …“ am Ticket lesen. Nennt er ein Review: dessen
   Text und Zeilenkommentare lesen (`gh pr view <n> --json reviews`,
   `gh api repos/{owner}/{repo}/pulls/<n>/comments`).
2. Steht die Session nicht im Worktree des PRs (frisch gestartet): `git fetch origin <PR-Branch>`.
   Zeigt `git worktree list` den PR-Branch in einem anderen Worktree: `git switch -c
   <PR-Branch>-nacharbeit origin/<PR-Branch>`, in Schritt 4 `git push origin HEAD:<PR-Branch>`;
   sonst `git switch <PR-Branch>`. Dann Abhängigkeiten nach **Worktree** (`gemeinsam.md`) Schritt 2.
3. Schritte 3 bis 5 für die Änderung. Ändert sie Zielbild, Abnahmekriterien oder Nicht-Umfang:
   **Meldung** `SPRECHWUNSCH`.
4. Commit, Push, die vier Abschnitte des PR-Texts nachführen (`gh pr edit <n> --body-file <Datei>`),
   Kommentar am PR „Nacharbeit <Zeitpunkt>: <was sich geändert hat>“. Läuft eine Vorschau
   (**Vorschau**), sie beenden wie bei `vorschau aus`. CI abwarten wie in Schritt 6.

Fertig, wenn der Kopf gepusht (Schritt 6) und die CI grün ist. **Meldung** `FEUER AUS` mit dem
Hinweis „Nacharbeit im PR“.

## Vorschau

Auslöser: die Leitstelle schickt `vorschau <TICKET>`, weil die Übergabe-Seite fällig ist und der PR
kein Preview-Deployment hat (`~/.claude/leitstelle/skills/leitstelle/abnahme.md`, **Übergabe**),
oder `vorschau aus <TICKET>`. Eine Vorschau **läuft**, solange am Ticket ein Kommentar „Vorschau
läuft …“ steht, nach dem kein „Vorschau beendet …“ kam, und auf ihrem Port ein Server lauscht
(Prüfung aus Schritt 3). Lauscht keiner, schreibt, wer das feststellt (Trupp oder Leitstelle):
„Vorschau beendet (<Zeitpunkt>): Port <Port>, kein Server“. Beide Aufträge sind wiederholbar. Der
Dev-Server ist kein schwerer Befehl (`gemeinsam.md`, **Prüfen**). Endet der Server von selbst
(Meldung der Hintergrundaufgabe): Kommentar „Vorschau beendet (<Zeitpunkt>): Port <Port>, Server
beendet“.

**`vorschau <TICKET>`:**

1. Läuft schon eine Vorschau am heutigen Kopf (`headRefOid`): weiter mit der Meldung unten. Läuft
   eine an einem anderen Kopf: erst `vorschau aus`.
2. Worktree auf den PR-Branch wie **Nacharbeit vor dem Merge** Schritt 2. Fertig, wenn `git
   rev-parse HEAD` den `headRefOid` des PRs zeigt.
3. Port: der erste freie ab 3010 aufwärts; frei ist er, wenn `ss -ltnH "sport = :<Port>"` nichts
   ausgibt (ohne `ss`, etwa auf macOS: `lsof -nP -iTCP:<Port> -sTCP:LISTEN`).
4. Den Dev-Befehl aus den Repo-Regeln bzw. `package.json` mit diesem Port starten, nur für die
   App im **Ausschnitt** des Tickets (etwa `pnpm --filter <App> dev -- --port <Port>`, `PORT=<Port>
   npm run dev`), als Bash-Aufruf mit `run_in_background: true`.
5. Belegen, dass der eigene Server lauscht: Der Prozess auf dem Port (`ss -ltnpH "sport = :<Port>"`,
   auf macOS `lsof -nP -iTCP:<Port> -sTCP:LISTEN`) arbeitet im eigenen Worktree (`readlink
   /proc/<pid>/cwd`, auf macOS `lsof -a -p <pid> -d cwd -Fn`, liegt unter `git rev-parse
   --show-toplevel`), und `curl -s -o /dev/null -w '%{http_code}' --max-time 10
   http://127.0.0.1:<Port>/` endet mit Exit 0 und gibt einen Code ungleich `000`. Lauscht der Server
   nur auf IPv6 (`::1`), ihn mit Host 127.0.0.1 neu starten (etwa `--host 127.0.0.1`). Weicht der
   Server auf einen anderen Port aus (seine Ausgabe), gilt dieser. Gehört der Port einem fremden
   Prozess oder scheitert der Start an einem belegten Port: eigenen Server beenden, weiter mit dem
   nächsten freien Port ab Schritt 3. Startet er aus anderem Grund nicht (etwa fehlende Geheimnisse
   oder Migration): Kommentar am Ticket „Vorschau nicht startbar (<Zeitpunkt>): Kopf <sha>, <Grund>“,
   **Meldung** `FEUER AUS` „Vorschau nicht startbar“ mit der Ausgabe, Ende.
6. Kommentar am Ticket: „Vorschau läuft (<Zeitpunkt>): Port <Port>, Kopf <sha>“.

Fertig, wenn der Kommentar steht. **Meldung** `FEUER AUS` „Vorschau läuft auf Port <Port>“.

**`vorschau aus <TICKET>`:** Läuft keine Vorschau: nur die Meldung unten. Sonst die
Hintergrundaufgabe des Servers beenden (`TaskStop`, sonst den Prozess aus Schritt 5), dann Kommentar
am Ticket „Vorschau beendet (<Zeitpunkt>): Port <Port>“. Fertig, wenn die Prüfung aus Schritt 3 den
Port wieder frei zeigt. **Meldung** `FEUER AUS` „Vorschau beendet“.

**`sammelstand <TICKET> <PR>…`:** eine Vorschau für mehrere offene PRs zusammen, so wie der
Default-Branch nach ihren Merges aussähe. <TICKET> ist das Einsatz-Ticket; Kommentare dorthin.

1. Läuft schon eine Vorschau dieses Tickets: erst `vorschau aus`.
2. Im Repo `bash ~/.claude/leitstelle/skills/leitstelle/sammelstand.sh <Pfad> <Default-Branch>
   <PR>…`, mit <Pfad> neben dem eigenen Worktree (`<Worktree>-sammelstand`), PRs in der Folge
   ihrer Blocker. Exit 1: Kommentar „Sammelstand nicht baubar (<Zeitpunkt>): <Zeilen konflikt und
   doppelt>“, **Meldung** `FEUER AUS` „Sammelstand nicht baubar“ mit diesen Zeilen, Ende; die
   Lösung gehört in den betroffenen PR (Nacharbeit), nie in den Sammelstand.
3. Abhängigkeiten im Sammelstand nach **Worktree** (`gemeinsam.md`) Schritt 2, Migrationen und
   Seed nur gegen die lokale Datenbank der Vorschau, wie die Repo-Regeln sie für die Entwicklung
   nennen.
4. Schritte 3 bis 6 von `vorschau` im Sammelstand, für jede App im **Ausschnitt** eines der PRs;
   der Kommentar heißt „Vorschau läuft (<Zeitpunkt>): Sammelstand, Port <Port>, Köpfe #<n> @<sha>,
   …“ mit den Zeilen „kopf“ des Skripts.

Der Sammelstand wird nie committet oder gepusht; `vorschau aus` beendet ihn wie eine Vorschau und
entfernt danach seinen Worktree (`git worktree remove --force <Pfad>`).

## Nachweis

Auslöser: die Leitstelle schickt nach dem Merge `nachweis <TICKET>`, weil für den PR Nachweis gilt
(`leitstelle`, Schritt 2); ohne Leitstelle nach „gemergt“, wenn `arbeitsweise.md` (**Merge und
Abschluss**) ihn verlangt. Der Nachweis liest nur.

1. Merge-Commit und Zeit: `gh pr view <n> --json mergeCommit,mergedAt`; dazu `<owner/repo>` aus
   `gh repo view --json nameWithOwner`.
2. Den Deploy-Stand belegen und abwarten nach `gemeinsam.md`, **Deploy-Stand** (Skript und Endpunkt,
   „Wer wartet“: Nachweis). Rot: weiter mit 4 als „gescheitert“, mit Link und Fehlerzeile.
3. Nur wenn die Abschluss-Regeln des Repos eine Live-Prüfung verlangen (sonst genügt der Beleg aus
   2, und die Kriterien „erst nach dem Deploy prüfbar“ sieht die Abnahme an; fehlt der Beleg nach
   dem Warten, weiter mit 4 als „offen: Deploy-Stand nicht prüfbar“, ohne Sichtprüfung): so prüfen, wie sie es
   verlangen, nur lesend: API-GETs, Logs, lesende MCP-Abfragen, der Browser nach **Umgebung und
   Jev** (`gemeinsam.md`). Kann der Trupp einen Schritt nicht selbst prüfen (im Browser fehlt die
   Anmeldung, kein Browser verbunden, eine Schreibaktion wäre nötig): nicht warten und nicht
   fragen, weiter mit 4 als „offen“. Der Dev-Deploy reicht, außer die Repo-Regeln verlangen
   ausdrücklich Produktion.
4. Ergebnis als Kommentar am Ticket, mit der tatsächlichen Ausgabe: „Nachweis erbracht
   (<Zeitpunkt>): Deploy <Beleg>“, mit Live-Prüfung dahinter „; <Prüfung>: <Ausgabe>“, „Nachweis
   gescheitert (<Zeitpunkt>): …“ oder, bei unbekanntem Deploy-Stand, „Nachweis offen (<Zeitpunkt>):
   Deploy-Stand nicht prüfbar“, nach einer Live-Prüfung, die die Änderung nicht zeigte, mit
   „, Änderung nicht gesehen; <Ausgabe>“ dahinter, bzw., wenn der Deploy nach dem Warten noch
   läuft, „Nachweis offen (<Zeitpunkt>): Deploy läuft seit <mergedAt>“ bzw.
   „Nachweis offen (<Zeitpunkt>): nicht selbst prüfbar, <braucht Anmeldung in <Adresse> | kein
   Browser verbunden | braucht Schreibaktion>; offen: <Schritt>“.

Fertig, wenn der Kommentar steht. Dann **Meldung** `FEUER AUS` „Nachweis erbracht“ (gescheitert:
`MAYDAY`; offen: `FEUER AUS` „Nachweis offen“). `Done` setzt die Leitstelle. Ohne Leitstelle setzt
der Trupp es nach „erbracht“ selbst, mit Abschluss-Kommentar und PR-Link; nach „offen“ oder
„gescheitert“ bleibt das Ticket offen, und ➡️ **Nächster Schritt:** nennt, was zu beheben ist, dann
`umsetzen nachweis <TICKET>`. Sagt der Mensch stattdessen, er habe es live gesehen: Kommentar
„Nachweis erbracht (<Zeitpunkt>): vom Menschen live gesehen (<Wortlaut>)“, dann `Done`.
