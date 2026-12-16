# Gemeinsame Regeln für `leitstelle`, `erkundung`, `umsetzen`, `nachbesprechung`

## Begriffe

- **Leitstelle:** der Chat, der Einsätze verteilt, das Lagebild führt und merged.
- **Einsatz:** ein Vorhaben: eine Spec, einzelne Tickets oder eine Idee.
- **Alarm:** Der Mensch nennt einen Einsatz im Chat der Leitstelle.
- **Erkundung:** die Session, die einen Einsatz plant: Triage, Einsatzauftrag, Spec und Tickets.
- **Einsatz-Ticket:** das Ticket, das der Mensch alarmiert hat (bei einer Spec: die Spec), das die
  Erkundung zu seiner Idee angelegt hat, oder das die Leitstelle für ein Thema mit mehreren Tickets
  angelegt hat (`leitstelle`, Schritt 1); die so zusammengefassten Tickets sind selbst keine
  Einsatz-Tickets. Es trägt Einsatzauftrag und Abnahme.
- **Nacharbeits-Ticket:** entsteht aus einer Abnahme; seine Beschreibung beginnt mit „Nacharbeit zu
  <TICKET>“. Es trägt seinen eigenen Einsatzauftrag, hat aber keine eigene Abnahme: Es zählt zur
  Abnahme des genannten Einsatz-Tickets. Tickets einer Nachbesprechung haben keine Abnahme.
- **Unterticket zum Erkunden:** ein Unterticket einer Spec mit `needs-triage`, wo `lokal.md`
  (Abschnitt „Leitstelle“) „Untertickets: erkunden“ sagt. Wie ein Nacharbeits-Ticket trägt es
  seinen eigenen Einsatzauftrag und hat keine eigene Abnahme: Es zählt zur Abnahme der Spec.
- **Einsatzauftrag:** die eine Vorlage der Erkundung an den Menschen: Zielbild, Abnahmekriterien,
  Rahmen, nummerierte Menschenfragen, Anhang (Testpunkte, Aufteilung, Angenommen). Liegt als
  Kommentar am Einsatz-Ticket. Sein **Ja** oder seine Antworten geben den Einsatz frei.
- **Einzelfrage:** eine Menschenfrage, die die Erkundung allein und außerhalb des Einsatzauftrags
  stellt, als Kommentar am Einsatz-Ticket (`erkundung`, Schritt 3). Sie gibt nichts frei.
- **Trupp:** eine Session, die ein Ticket umsetzt.
- **Abnahme:** das Urteil des Menschen über einen fertigen Einsatz, gemessen am Einsatzauftrag. Sie
  kommt nach Merge und `Done` und gibt nichts frei.
- **Nachbesprechung:** der Rückblick über alle Sessions einer abgeschlossenen Spec.
- **Zeitpunkt:** `<Zeitpunkt>` in Kommentaren und Meldungen ist die Ausgabe von
  `date -u '+%d.%m.%Y %H:%M UTC'`, im selben Zug abgefragt. Nennt ein Text einen früheren
  Zeitpunkt („Frage vom <Zeitpunkt>“, „seit <Zeitpunkt>“), wird er übernommen, wo er schon steht
  (Kommentar, auf den er sich bezieht; `mergedAt`); sonst gilt die Zeit, zu der die Session davon
  erfuhr, mit `date` im selben Zug. Regeln lesen Kommentare nach dieser Zeitfolge.

## Quellen

Tracker, Ticket-Kennung, Branch-Regel, Prüfbefehle, Review und Abschluss stehen in den Regeln des
Repos und in `~/.claude/leitstelle/arbeitsweise.md` mit `~/.claude/leitstelle/lokal.md`. Regeln des
Repos sind `CLAUDE.md` bzw. `AGENTS.md` und alles, worauf sie für den berührten Bereich verweisen
(Referenz-Dokumente, Skills des Repos unter `.claude/skills/`), dazu `CONTRIBUTING.md`, die
PR-Vorlage und `docs/agents/`. Sie gelten unverändert. Diese Skills ersetzen dort genau zwei Dinge:

- **Wer den nächsten Schritt startet.** Wo jene Regeln eine Zeile „Nächster Schritt:“ mit einem
  Befehl für den Menschen verlangen, tritt die **Meldung** (unten) an ihre Stelle.
- **Ein PR je Ticket,** auch wo ein Repo einen Sammel-PR je Arbeitsrunde verlangt (Entscheidung des
  Menschen). Nebenbefunde, die das Repo sofort zu beheben verlangt, kommen in den PR des Tickets und
  stehen dort unter „Zur Abnahme“.

## Angenommen

Jede Entscheidung ist entweder eine **Menschenfrage** oder **umkehrbar-technisch**.

- **Menschenfrage:** Umfang und Produktverhalten; Kundenzusagen und Lastenheft; Schema und Daten;
  Kosten; Fehlerverhalten, das Daten oder Nutzer trifft (was bei fehlendem Wert, Fehler oder
  Zeitüberschreitung geschieht, etwa überspringen, abbrechen oder still weitermachen); alles, was
  ein späterer PR nicht ohne Folgen zurückdrehen kann. Sie geht an den Menschen, mit Empfehlung, in
  der Form aus **Nachrichten an den Menschen**.
- **Fremder Bereich:** Nennen Spec, PRD, Ticket oder Repo-Regeln für einen berührten Bereich einen
  anderen Zuständigen als den Menschen, ist eine Entscheidung dort eine Menschenfrage, sobald sie
  etwas festlegt, worauf der Zuständige aufbaut (Schnittstelle, Schema, Verhalten); Details im
  Innern einer Änderung bleiben umkehrbar-technisch. Unter ihr steht die Zeile „Entscheidet: <Rolle>“; der Mensch gibt sie weiter. Gilt
  dort eine jüngere Absprache (etwa ein Kommentar, wer einen Blocker baut), zählt sie.
- **Umkehrbar-technisch:** alles andere. Die Empfehlung gilt als angenommen und kommt als eine Zeile
  (Entscheidung, Grund) in die Liste **Angenommen**.
- Im Zweifel ist es eine Menschenfrage.
- **Im Trupp** ist eine Entscheidung nur dann eine Menschenfrage, wenn sie Zielbild,
  Abnahmekriterien, Definition of Done oder Nicht-Umfang ändert, einen Vorbehalt des Menschen, das
  Lastenheft, Schema, Daten oder Kosten berührt, im fremden Bereich (oben) etwas festlegt,
  Fehlerverhalten festlegt, das Daten oder Nutzer trifft, oder wenn eine Regel des Repos oder des Rechners
  dafür eine Rückfrage verlangt (im Zweifel: ja). Sonst baut der Trupp so, dass ein Revert seines
  PRs die Entscheidung zurückdreht, und führt sie im PR unter „Zur Abnahme“ auf, wenn sie Umfang
  oder Verhalten betrifft.

Das geht der Regel des Skills `grilling` vor, nach der jede Entscheidung an den Menschen geht.
Fakten (Code, Tracker, Lastenheft, Glossar, ADRs) klärt immer ein Subagent, nie der Mensch.

Die Liste wandert mit: Einsatzauftrag → Abschnitt „Angenommen“ in Spec bzw. Ticket → PR-Text.

## Meldung

Die letzte Nachricht jedes Zuges beginnt mit einer Kurzfassung in höchstens 400 Zeichen, weil die
Leitstelle nur diesen Anfang sieht. Ruft eine Untersession `mcp__ccd_turn__wrap_up` auf, gibt die App
dessen `recap` vor der letzten Nachricht weiter; dann beginnt auch `recap` mit derselben ersten
Zeile. Erste Zeile, auf Deutsch:

`<STATUS> <TICKET>: <ein Satz>`, bei `MAYDAY` mit 🚨 davor, bei `SPRECHWUNSCH` mit 🙋 davor. Wer eine
Meldung liest, erkennt den Status am Statuswort in dieser Zeile, mit oder ohne Zeichen und Fettdruck
davor. Was folgt, hat die Form aus **Nachrichten an den Menschen**.

- `LAGEMELDUNG`: Der Zug endet, während eigene Hintergrundarbeit noch läuft (Subagents, etwa die
  Review-Agenten; eine Vorschau aus `umsetzen`, **Vorschau**, zählt nicht). Sagen, worauf gewartet
  wird. Diese Meldung geht nie per `send_message` an die Leitstelle; die Arbeit geht im nächsten
  Zug von selbst weiter.
- `FEUER AUS`: Ergebnis steht (Tickets veröffentlicht, PR offen und grün, Nachbesprechung
  vorgelegt, Nachweis erbracht). Link dazu.
- `SPRECHWUNSCH`: Der Mensch muss antworten, auch zu einem Vorbehalt des Menschen. Sagen, worauf.
  Eine Erkundung unter einer Leitstelle bekommt die Antwort von dort, Trupp und Nachbesprechung hier.
- `MAYDAY`: Zwei Anläufe verbraucht oder festgefahren. Was gebraucht wird, darunter was versucht
  wurde.

Die App weckt die Leitstelle nur nach dem ersten Zug einer Session und nach einem Zug, den eine
Nachricht der Leitstelle ausgelöst hat. Starten darf die Leitstelle nur in Weckzügen, die auf einen
Zug des Menschen folgen; eine Nachricht von dir unterbricht diese Kette. Deshalb wartet die Session
die CI im Vordergrund ab (`gh pr checks <n> --watch`). Subagents laufen dagegen immer im
Hintergrund: Wer auf sie wartet, beendet den Zug mit `LAGEMELDUNG`, und ihr Ergebnis löst einen
neuen Zug aus.

**Senden:** Endet ein Zug mit `FEUER AUS`, `SPRECHWUNSCH` oder `MAYDAY`, und hat ihn weder der Start
der Session noch eine Nachricht der Leitstelle ausgelöst (sondern ein Subagent-Ergebnis, ein Weckruf
oder der Mensch hier), dann geht die Kurzfassung zusätzlich an die Leitstelle, sonst erfährt sie
nichts davon: `mcp__ccd_session_mgmt__send_message` mit `session_id: "parent"` (vorher per
`ToolSearch` laden). Das ist ein eigener Schritt vor dem Zugende, auch nach einer Zusammenfassung
des Kontexts. Zeigt der Zug eine Frage-Karte (**Nachrichten an den Menschen**), geht die
Kurzfassung `SPRECHWUNSCH` immer vor der Karte an die Leitstelle, gleich was den Zug auslöste:
Solange die Karte offen ist, endet der Zug nicht, und die App weckt die Leitstelle nicht.
Nicht gesendet wird im Gespräch des Menschen mit der Erkundung über eine Einzelfrage oder einen
wartenden Einsatzauftrag, solange nichts entschieden ist (`erkundung`, Schritt 3).

Ohne Leitstelle (von Hand gestartet, Terminal): die Meldung an den Menschen richten und mit
➡️ **Nächster Schritt:** samt genauem Aufruf enden, z. B. `umsetzen <TICKET>` je freiem Ticket.

**Push-Stopp:** Nach der Nachricht der Leitstelle „Kein Push, kein Tag bis zur Freigabe.“ gibt es
keinen `git push` und kein Tag, bis sie „Push und Tag wieder frei.“ schreibt (betrifft etwa
`umsetzen` Schritt 6 und **Nachziehen** 3). Steht ein solcher Schritt an: Zug mit **Meldung**
`SPRECHWUNSCH` „wartet auf Push-Freigabe“ beenden. „Push und Tag wieder frei.“ setzt beim
angehaltenen Schritt fort.

## Nachrichten an den Menschen

Diese Form gilt für jede Nachricht, die der Mensch liest: Lagebild, die Seiten zu Einsatzauftrag,
Übergabe und Abnahme, die Vorschläge der Nachbesprechung, Meldungen `SPRECHWUNSCH` und `MAYDAY` und
jede Menschenfrage. Die Skills legen nur fest, was darin steht.

- **Zuerst, was wartet:** 👉 **Wartet auf dich** steht oben. In einer Meldung steht davor nur ihre
  erste Zeile (**Meldung**), und die Überschrift entfällt.
- **Frage:** `❓ **<Titel>**`, dann die Frage, so formuliert, dass `ja` die Empfehlung annimmt.
  Eine Nummer (`❓ **<Nr> – <Titel>**`, ab 1 durch die Seite; eine neue Fassung zählt nach `erkundung`,
  Schritt 6, weiter) tragen nur Fragen, die der Mensch über
  ihre Nummer beantwortet: die Fragen eines Einsatzauftrags, die Vorschläge einer Nachbesprechung,
  die Fragen von `leitstelle-einrichten`. Punkte des Lagebilds tragen keine.
- **Antwort:** Die Zeile darunter beginnt mit ➡️: die Empfehlung und das genaue Wort zum Tippen in
  Backticks. Jedes Wort hat genau einen Empfänger: Im Lagebild nennt es sein Ticket (➡️
  `merge ABC-12`, ➡️ `ja ABC-69` oder `ABC-69:` mit Antworten zu den Nummern); in der Nachricht einer
  Session, die selbst fragt, reicht `ja` bzw. die Nummer. Als Wort steht nur, was der Empfänger
  annimmt (Eingabe der Leitstelle, Antwort des Skills); wo die Leitstelle ein festes Wort verlangt
  (`merge <TICKET>`, `übergeben <TICKET>`, `abgenommen <TICKET>`), steht dieses statt `ja`.
- **Details** (Begründung, weitere Optionen, Belege, Signale) stehen unter der ➡️-Zeile ihres
  Punktes, nie davor.
- **Trenner:** zwischen zwei Punkten bzw. Fragen eine Zeile `---`, mit Leerzeile davor und danach
  (ohne Leerzeile davor wird die Zeile darüber eine Überschrift).
- **Zeichen:** 🚨 vor `MAYDAY`, 🙋 vor `SPRECHWUNSCH`, als `🚨 **MAYDAY** <TICKET>: <was gebraucht
  wird>`. Das Statuswort bleibt wörtlich stehen.
- **Am Ende kompakt:** 🔄 **Läuft:** und ✅ **Fertig:**, je eine Zeile, wo es geht, Einträge durch
  ` · ` getrennt. Ohne Einträge entfällt die Zeile. In der Leitstelle ohne Knopf-Box folgt danach
  eine letzte ➡️-Zeile (`leitstelle`, Schritt 9).
- **Fragen einer Erkundung** gibt die Leitstelle wörtlich in dieser Form weiter, unter dem Punkt
  ihres Einsatzauftrags, mit ihren eigenen Nummern und der Zeile „Jev: …“ unter ihrer Frage; eine
  Einzelfrage als eigenen Punkt, ohne Nummer.
  „Antworten zu den Nummern“ meint diese Nummern, denn die Antwort geht wörtlich an die Erkundung.
- **Frage-Karte:** Eine Frage mit festen Optionen zeigt die Session, die der Mensch direkt
  beantwortet, zusätzlich mit `AskUserQuestion` (Felder nach dem geladenen Schema; fehlt das
  Werkzeug, bleibt es beim Text). Eine Erkundung unter einer Leitstelle zeigt keine Karte; die
  Leitstelle zeigt Karten nur nach `leitstelle`, Schritt 9. Regeln der Karte:
  - höchstens 4 Fragen je Aufruf, bei mehr mehrere Aufrufe nacheinander; je Frage 2–4 Optionen;
  - die Empfehlung zuerst, ihr Label endet auf „ (Empfohlen)“; Jevs Zahlen stehen in der
    Beschreibung der Option, zu der sie gehören;
  - jede Frage steht für sich und nennt ihr Ticket und ihre Nummer („ABC-69, Frage 2: …?“), eine
    Einzelfrage ihr Ticket („ABC-69, Einzelfrage: …?“);
  - die gewählten Optionen und freier Text gelten wie getippte Antworten zu den Nummern (in der
    Leitstelle mit der Einschränkung aus `leitstelle`, Schritt 9); trägt die Frage Buchstaben
    (Einsatzauftrag, Einzelfrage), stehen die Optionen in deren Folge, und die gewählte gilt als ihr Buchstabe;
  - eine Frage mit Optionen „(kombinierbar)“ erlaubt Mehrfachauswahl (`multiSelect`), mehrere
    gewählte gelten als `a+b`; die Kennzeichnung steht in der Beschreibung der Option, nicht im
    Label. Ob die Auswahl zusammenpasst, prüft die Erkundung (`erkundung`, Schritt 6), nicht die
    Karte.

  Fragen ohne feste Optionen bleiben Text. Unter einer Leitstelle geht die Kurzfassung vor der
  Karte an sie (**Senden**). Nach der Antwort geht der Zug weiter wie nach einer getippten; schließt
  der Mensch die Karte ohne Antwort, endet der Zug wie ohne Karte.

Beispiel, ein Lagebild:

```markdown
👉 **Wartet auf dich**

❓ **ABC-57 mergen?** PR #59 grün, Sortierung neu.
➡️ `merge ABC-57`

---

❓ **Einsatzauftrag ABC-69** (3 Fragen, Empfehlungen unten)
➡️ `ja ABC-69` oder `ABC-69:` mit Antworten zu den Nummern

---

🚨 **MAYDAY** ABC-66: braucht Zugang zu …

🔄 **Läuft:** ABC-66 (Review) · ABC-69 (Tests)
✅ **Fertig:** ABC-68 gemergt, Done
```

## Vorbehalte des Menschen

Diese Liste ist abschließend. Keiner der Punkte geschieht ohne das ausdrückliche Wort des Menschen,
im Chat der Leitstelle oder als Antwort auf die Frage der Session, die danach fragt (ohne
Leitstelle: in dieser Session). Unter einer Leitstelle gibt es den Merge nur in ihrem Chat.

1. das Zielbild eines Einsatzes,
2. der Merge in den Default-Branch (einzige Form des Worts vorab: „Merge mit Jev“ in `lokal.md`,
   Abschnitt **Jev**),
3. der Datenbank-Push und jede schreibende Datenbank-Aktion, auch per MCP,
4. alles, was Kunden erreicht,
5. mehr Autonomie: ein Tor abschalten, eine Freigabe ausweiten,
6. Änderungen an Leitplanken (Skills, Regeln, Settings, Hooks, Repo-Regeln wie `CLAUDE.md`,
   `docs/agents/`, `.github/`), außer als PR zu einem alarmierten Ticket, der über das Merge-Wort geht,
7. der Status fremder Tickets (anderer Assignee: nur kommentieren).

Wer einen PR öffnet, endet dort; gemergt wird nur in der Leitstelle. Tracker-Schreibzugriffe, die
dein Skill verlangt, machst du selbst. Schritte, die die Regeln des Repos oder des Rechners an ein
OK des Menschen binden, sind eine Menschenfrage (`SPRECHWUNSCH`), bevor sie geschehen.

## Umgebung und Jev

`lokal.md` kann zwei Abschnitte haben. Fehlt **Umgebung**, laufen die Sessions auf dem Rechner des
Menschen; fehlt **Jev**, gibt es Jev nicht.

- **Umgebung:** wo die Sessions laufen (per SSH mit der Zeile „SSH-Host:“) und welcher Browser
  erreichbar ist. Ob er gerade verbunden ist, zeigt erst `list_connected_browsers` (Werkzeuge
  `claude-in-chrome`, per `ToolSearch` laden); auf dem eigenen Rechner taugt auch der eingebaute
  Browser der App. Fehlen die Werkzeuge oder ist keiner verbunden: „Browser nicht verbunden“. Der Browser
  dient nur zum Ansehen: Adresse öffnen, Seite lesen, messen, auch in einem Tab, in dem der Mensch
  schon angemeldet ist. Nichts absenden, speichern, löschen und sich nicht anmelden; ein Schritt, der
  das verlangt, bleibt dem Menschen. Ausgenommen ist der eigene Browser der Sichtprüfung am
  eigenen lokalen Server (`umsetzen`, **Sichtprüfung vor dem PR**).
- **Jev:** eine zweite Stimme ohne Repo-Wissen, gefragt nur über
  `bash ~/.claude/leitstelle/skills/leitstelle/jev.sh` (Aufruf im Kopf des Skripts). Das Skript sendet nichts ohne Sperrliste
  und nichts, was darauf steht. Jev streicht keine Frage und entscheidet nichts; einzige Ausnahme ist
  „Merge mit Jev“ (`leitstelle`, **Merge**). Scheitert der Aufruf, steht „Jev: nicht erreicht“ bzw.
  „Jev: nicht gesendet (<Grund>)“ da, und der Ablauf geht ohne Jev weiter. Nie Lastenheft-Text,
  Kundennamen oder Zugangsdaten an Jev geben, auch nicht umschrieben.

## Deploy-Stand

Vor jeder Sichtprüfung nach einem Merge (Abnahme, Nachweis) belegen, dass der Merge-Commit live ist:
`gh pr view <n> --json mergeCommit,mergedAt`, dann

`bash ~/.claude/leitstelle/skills/leitstelle/deploy-stand.sh <owner/repo> <Merge-SHA> <mergedAt>
[<Deploy-Workflow-Datei>…] [--umgebung <name>]… [--job <regex>] [--kontext <regex>]`

mit Workflow, Umgebung, Deploy-Jobs und Status-Kontext aus den Repo-Regeln, soweit sie sie nennen.
Nennen sie keinen Deploy-Workflow, liest der Aufrufer ihn selbst: jeder Workflow mit Auslöser
`push` auf den Default-Branch, der deployt und dessen `paths:` der PR trifft (ohne `paths:` jeder;
`git show origin/<Default-Branch>:.github/workflows/<Datei>`), mit `--job`, wenn er auch anderes
tut. Was ohne Angabe gilt, steht im Kopf des Skripts. Es urteilt je **Ziel** (jeder Deploy-Workflow,
jede Umgebung, jeder Deploy-Status-Kontext) und über alle Ziele, fragt GitHub einmal ab und gibt
genau eine Zeile aus:

- `live <Beleg>…`: jedes Ziel mit Signal hat den Merge oder einen späteren Commit, der ihn enthält,
  grün ausgerollt; je Ziel ein Beleg.
- `läuft <Beleg>`: mindestens ein Ziel ist noch nicht live und hat einen Deploy unterwegs; läuft
  ein Deploy-Lauf, beginnt der Beleg mit `Lauf <id>`.
- `rot <Link>`: mindestens ein Ziel ist rot, keines läuft. Das ist das Ergebnis, mit Link, auch
  wenn andere Ziele live sind.
- `nicht prüfbar <Grund>`: kein Signal von GitHub, oder eine Abfrage ist gescheitert, wo sonst
  alles live wäre. Dann prüft der Aufrufer selbst: Nennt die Repo-Doku einen Versions- oder
  Commit-Endpunkt der App, zeigt er den Merge-Commit oder einen späteren, der ihn enthält (`git
  merge-base --is-ancestor`). Sonst zählt eine Sichtprüfung erst ab zehn Minuten nach `mergedAt`.

Solange der Deploy-Stand unbekannt ist, ist eine Sichtprüfung, die die Änderung nicht zeigt, kein
Fehlschlag: Sie heißt „Deploy-Stand nicht prüfbar, Änderung nicht gesehen“ und bleibt offen.

**Wer wartet:**

- **Abnahme** wartet nie (die Leitstelle hat keine Hintergrundarbeit und keinen Wecker). Bei
  `läuft`, oder bei `nicht prüfbar` mit `mergedAt` jünger als zehn Minuten, steht jeder Schritt, der
  den Deploy braucht, ungeöffnet da: „nicht angesehen: Deploy läuft“ bzw. „nicht angesehen:
  Deploy-Stand nicht prüfbar, gemergt <hh:mm>“. Sonst genau eine Sichtprüfung je Schritt.
- **Nachweis** wartet im Vordergrund: das Skript alle 30 Sekunden in einer `until`-Schleife, bis es
  nicht mehr `läuft` meldet (nennt es einen Lauf, darf `gh run watch <id>` die Wartezeit füllen),
  bei `nicht prüfbar` bis zehn Minuten nach `mergedAt`; je im Bash-Aufruf mit dem größten Timeout,
  bei Ablauf erneut, insgesamt höchstens 30 Minuten. Verweigert die Umgebung das Warten im
  Vordergrund: dieselbe Schleife mit `Monitor`, Zug mit `LAGEMELDUNG` beenden; ihr Ende weckt die
  Session. Danach eine Sichtprüfung, wo der Nachweis eine verlangt (`umsetzen`, **Nachweis**).

## Worktree

Eine Untersession startet in einem frischen Worktree ohne installierte Abhängigkeiten, auf einem
App-Branch, der vom Default-Branch abweichen kann. Vor dem ersten Befehl, der Abhängigkeiten braucht:

1. `git fetch`, dann `git merge --ff-only origin/<Default-Branch>`; das bringt den sauberen Worktree
   auf den aktuellen Stand (der Auto-Modus sperrt `git reset --hard`).
2. Abhängigkeiten installieren, nach **Prüfen**. Den Install-Befehl bestimmt, in dieser Folge:
   `packageManager` in `package.json`, dann der Install-Schritt des CI-Jobs, der den Ausschnitt
   prüft, dann das dokumentierte Setup (`CONTRIBUTING.md`, README). Ein Lockfile allein entscheidet
   nicht. Beispiele: `npm ci`, `pnpm install --frozen-lockfile`.

## Prüfen

Schwere Befehle (Typecheck, Tests, Lint, Build, Install) laufen nur für den eigenen **Ausschnitt**:
betroffenes Paket, betroffene Dateien, betroffene Testdateien. Wie der Ausschnitt im Repo geprüft
wird (Lint je Datei, Type-check je Paket, e2e je Spec), steht in den Prüfbefehlen des Repos. Das
geht jeder Anweisung „volle Suite am Ende“ und jedem Ticket-Kriterium „repo-weit“ vor; repo-weit
prüft die CI am PR. Der PR-Text nennt, was lokal ungeprüft blieb. Verlangt das Repo eine volle
Suite vor dem PR, fährt sie die CI; der PR nennt sie als Zeile „Nur in der CI:“ (`umsetzen`,
Schritt 6) mit Verweis auf die Regel des Rechners.

Pflichtprüfungen außerhalb der CI, die die Regeln des Repos für den berührten Bereich verlangen,
laufen wie die Prüfbefehle, außer solchen, die erst beim Release fällig sind. Läuft eine davon gegen
Produktion oder geteilte Live-Daten, ist sie vorher eine Menschenfrage (Vorbehalte 3 und 4).

Gibt es auf dem Rechner `schwer` (`command -v schwer`), läuft jeder schwere Befehl darüber, mit
großzügigem Timeout; Einzelheiten stehen dann in `~/.claude/CLAUDE.md`. Ohne `schwer` laufen sie
direkt. Ein Dev-Server (`umsetzen`, **Vorschau**) ist kein schwerer Befehl und belegt keinen Platz
dort. Hält ein Hook des Rechners ihn trotzdem an, gilt die Ausnahme, die die Regeln des Rechners
dafür nennen; die Meldung begründet sie.
