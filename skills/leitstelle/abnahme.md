# Abnahme

Der Mensch urteilt über einen fertigen Einsatz, gemessen am Einsatzauftrag. Die Abnahme ist kein
Freigabetor: Merge, Deploy und `Done` liefen vorher nach den Repo-Regeln. Sie ist der Punkt, an dem
der Mensch die Richtung prüft. `abgenommen` löst nie einen Merge aus und ändert keinen Status.

**Fällig**, sobald das Einsatz-Ticket (`gemeinsam.md`, Begriffe) `Done` ist, kein „Abgenommen …“
trägt und jedes Ticket aus dem letzten Kommentar „Nacharbeit statt Abnahme“ `Done` ist.
Nacharbeits-Tickets und Tickets einer Nachbesprechung haben keine eigene Abnahme. Die
Nachbesprechung startet davon unabhängig.

**Ohne Leitstelle** (der Mensch schreibt „Abnahme <TICKET>“): dieselben Schritte, die Seite geht
direkt an den Menschen, die Schlusszeile nach `gemeinsam.md`, **Meldung** (ohne Leitstelle). Nach
Nacharbeit ist der nächste Schritt `erkundung <TICKET>` je Nacharbeits-Ticket; ist die Nacharbeit
fertig, „Abnahme <Einsatz-TICKET>“ für das Ticket, das ihre Beschreibung nennt. Nach „abgenommen“
bei einer Spec: `nachbesprechung <Spec-TICKET>`.

## 1. Material

- **Maßstab:** der letzte Kommentar `Einsatzauftrag v<n>` am Einsatz-Ticket mit der Antwort darauf.
  Fehlt er, gelten Spec bzw. Ticket.
- **PRs:** je Ticket des Einsatzes der gemergte PR (`gh pr list --state merged --search "<TICKET>
  in:title"`), dazu die PRs der Tickets aus „Nacharbeit statt Abnahme“.
- **Signale:** `bash ~/.claude/leitstelle/skills/leitstelle/abnahme.sh <owner/repo> <PR> …`. Das
  Skript liest nur. Es meldet je PR die Basis beim Merge, die CI am PR-Kopf, gelöschte oder
  abgeschaltete Tests, neue Lint- und Typ-Ausnahmen, geänderte Abhängigkeiten, die PR-Abschnitte
  „Abweichungen“, „Zur Abnahme“, „Nicht geprüft“ und eine Schattenstufe. Unter „Hinweise“ stehen
  rote externe Checks, die nicht required sind; sie zählen auf der Seite unter 1.4 (Ausnahmen,
  Signale des Skripts).
- **Sichtprüfung:** je PR der jüngste Ticket-Kommentar „Sichtprüfung <n>/3 (<sha>): grün“ (`umsetzen`,
  **Sichtprüfung vor dem PR**). Er zählt, wenn <sha> der Kopf des PRs (`headRefOid`) oder ein
  Vorfahr davon ist (`git merge-base --is-ancestor`); dann steht er als „gesehen am <sha>, seither
  <n> Commits“ da, mit <n> aus `git rev-list --count <sha>..<Kopf>`.
- **Mit Jev gemergt:** die Kommentare „Mit Jev gemergt …“ und „Jev zu … ja“ an den Tickets des
  Einsatzes und an den Tickets aus „Nacharbeit statt Abnahme“.

**Nach einer Übergabe** (jeder gemergte PR des Einsatzes trägt einen Kommentar „Übergabe: geprüft am
Kopf <sha> …“ des Kontos der Sessions; nur diese zählen, `SKILL.md`, Begriffe) prüft die Abnahme
nur noch:

- (a) was zwischen diesem <sha> und dem Kopf beim Merge (`headRefOid` des gemergten PRs) dazukam,
  ermittelt wie unter **Übergabe**, Material,
- (b) die Kriterien „erst nach dem Deploy prüfbar“, die die Übergabe nicht ausprobiert hat (ihre
  Zeile „<was ausprobiert wurde>“).

Sind (a) und (b) leer: ohne Seite und ohne Frage Kommentar am Einsatz-Ticket „Abgenommen über die
Übergabe @<sha>, seither unverändert“ (mehrere PRs: „Abgenommen über die Übergabe #<n> @<sha>,
#<m> @<sha>, seither unverändert“). Sonst zeigt die Seite nur (a) und (b).

## 2. Seite

Ein Punkt unter „Wartet auf dich“ (Form: `gemeinsam.md`, **Nachrichten an den Menschen**): Titel
`Abnahme <TICKET>`, Frage „Abnehmen? Ziel: <Zielbild in einem Satz>“, dann ➡️ `abgenommen <TICKET>`,
`abgenommen <TICKET>, offen: <Punkte>` oder Nacharbeit nennen; Antwort hier im Chat, Linear nur zum
Nachlesen. Darunter in dieser Folge (Nacharbeit, die seit der letzten Seite fertig wurde, steht mit
ihren PRs darin):

1. **Ausnahmen:** höchstens fünf, in dieser Folge, dazu die Gesamtzahl („5 von 9“):
   1. offene Vorbehalte des Menschen (Datenbank-Push, etwas an Kunden); ein Datenbank-Push, den
      schon der Merge auf `merge <TICKET>` auslöste (`SKILL.md`, **Merge**), ist nicht offen,
   2. Abweichungen vom Einsatzauftrag: Umfangserweiterungen, Einträge unter „Abweichungen“ und
      „Zur Abnahme“,
   3. was weder lokal noch in der CI geprüft wurde (Einträge unter „Nicht geprüft“, ohne die Zeilen
      nach den Abschnitten aus `umsetzen` Schritt 6),
   4. die Signale des Skripts und jeder mit Jev gemergte PR (mit seinem Wert),
   5. geändertes Verhalten; Stellen an Rechten, Mandanten oder Daten zuerst.

   Jede Zeile nennt ihre Quelle (PR, Kommentar, Skript). Grün gibt es nur mit Beleg aus CI oder `gh`.
2. **So probierst du es aus:** die Kriterien „erst nach dem Deploy prüfbar“ als höchstens drei
   Schritte mit Adresse, darüber je PR der Deploy-Stand (`gemeinsam.md`, **Deploy-Stand**) mit
   seinem Beleg bzw. „Deploy-Stand nicht prüfbar“. Die Seite wartet nie auf den Deploy (dort, „Wer
   wartet“: Abnahme). Ist ein Browser verbunden und lässt der Deploy-Stand eine Sichtprüfung zu:
   jeden Schritt, den die Browser-Regel (`gemeinsam.md`, **Umgebung und Jev**) erlaubt, vor dem
   Vorlegen einmal selbst öffnen und nennen, was zu sehen war („im Browser gesehen: …“); jeden
   anderen mit „ändert Daten bzw. braucht Anmeldung, nicht angesehen“ (ein Tab, in dem der Mensch
   schon angemeldet ist, braucht keine). Steht am Ticket „Nachweis erbracht …“, gilt, was er
   prüfte, mit seinem Beleg als gesehen; nur das Übrige selbst öffnen.
   Was eine Sichtprüfung (Material) zeigt, steht mit ihrem Screenshot und Link als gesehen da.
   Darunter je PR die **Ränder** der Sichtprüfung (`umsetzen`, **Sichtprüfung vor dem PR**) mit
   ihren Screenshots, damit der Mensch sie in den Bildern prüft. Fehlt einer der fünf Punkte ohne
   „entfällt: <Grund>“, ist das eine Zeile unter 1.
3. **Schattenstufe** aus dem Skript, mit dem Zusatz „nur zur Messung, ändert nichts“.

Andere Fragen an den Menschen (etwa ob die Nachbesprechung trotz Verbrauch startet) stehen nicht
auf dieser Seite, sondern als eigener Punkt unter „Wartet auf dich“.

Danach Kommentar am Einsatz-Ticket: „Abnahme vorgelegt (<Zeitpunkt>): Ausnahmen <n>, Schattenstufe
<Stufe>“. Er hält fest, dass die Seite gezeigt wurde, auch über einen Kontextverlust hinweg.

## 3. Antwort

- **`abgenommen <TICKET>`:** Kommentar am Einsatz-Ticket: „Abgenommen vom Menschen (<Zeitpunkt>):
  <Wortlaut>“. Die Zeit seit „Abnahme vorgelegt“ ist die Lesezeit.
- **`abgenommen <TICKET>, offen: <Punkte>`** (oder freie Worte mit dieser Absicht: abnehmen, einzelne
  Entscheidungen vertagen): wie `abgenommen`. Die offenen Punkte kommen als Abschnitt „Offen aus der
  Abnahme von <TICKET>“ in das Sammel-Ticket des Einsatzes; gibt es keins, ein Ticket mit
  `needs-triage`, Assignee, ohne Parent, als verwandt verknüpft. Sie gelten nicht als alarmiert.
- **Nacharbeit:** je Punkt ein Nacharbeits-Ticket: Beschreibung beginnt mit „Nacharbeit zu
  <TICKET>“, dann der Wortlaut des Menschen; `needs-triage`, Assignee, kein Parent (sonst sähe das
  Einsatz-Ticket wie eine Spec aus), als verwandt verknüpft, wo der Tracker das kann. Es gilt als
  alarmiert und bekommt eine Erkundung. Kommentar am Einsatz-Ticket: „Nacharbeit statt Abnahme
  (<Zeitpunkt>): <Tickets>“. Sind diese Tickets `Done`, ist die Abnahme erneut fällig.

Fertig, wenn am Einsatz-Ticket „Abgenommen …“ steht. Bis dahin steht die Abnahme im Lagebild, und
das Einrücken wartet.

## Übergabe

Der Mensch prüft offene PRs eines Einsatzes vor dem Merge und übergibt sie an den, der merged
(`SKILL.md`, Begriffe). Nur in Repos mit Übergabe.

**Fällig**, sobald ein offener PR des Einsatzes keine aktuelle Übergabe hat und jedes Ticket des
Einsatzes (die Untertickets der Spec bzw. das eine Ticket) eines davon ist: gemergt, `Canceled`,
`Done` ohne PR, mit aktueller Übergabe, mit offenem PR nach Merge-Bedingung 1 (`SKILL.md`,
**Merge**; `BLOCKED` reicht, wenn alle Prüfungen grün sind und `reviewDecision` `REVIEW_REQUIRED`
ist), oder nur blockiert von Tickets des Einsatzes, die noch nicht gemergt sind. Steht schon
„Übergabe vorgelegt …“ mit genau diesen Köpfen am Einsatz-Ticket, steht sie im Lagebild als eine
Zeile mit Link.

### Material

Wie Abschnitt 1, mit diesen Unterschieden:

- **PRs:** die offenen PRs des Einsatzes ohne aktuelle Übergabe.
- **Signale:** `bash ~/.claude/leitstelle/skills/leitstelle/abnahme.sh --offen <owner/repo> <PR> …`.
  Seine Zeilen „Kopf #<n>: <sha>“ sind die Köpfe der Seite.
- **Veraltet:** Hatte ein PR schon eine Übergabe am Kopf <sha>, zählt für ihn nur das Neue bis zu
  seinem heutigen Kopf <Kopf> (`headRefOid`), nach `git fetch origin pull/<n>/head` (geht auch nach
  dem Merge): die eigenen Commits mit Diff (`git log --first-parent --no-merges -p <sha>..<Kopf>`),
  und je Merge vom Default-Branch dazwischen (`git log --first-parent --merges --oneline
  <sha>..<Kopf>`) eine Zeile „nachgezogen“ mit dem Kommentar „Nachgezogen …“ des Trupps am PR. Die
  Seite ist dann kurz: Ausnahmen nur aus dem Neuen.

### Seite

Ein Punkt unter „Wartet auf dich“ wie die Seite der Abnahme (Abschnitt 2, Punkte 1 bis 3, auch der
Browser): Titel `Übergabe <TICKET>`, Frage „Übergeben? Ziel: <Zielbild in einem Satz>“, dann
➡️ `übergeben <TICKET>` oder `nacharbeit <Ticket des PRs>: <Text>`; Antwort hier im Chat. Darunter
zuerst je PR `#<n> @<Kopf>`, bei einer Spec mit seinem Unterticket. Unterschiede zur Abnahme:

- **So probierst du es aus** nimmt die Kriterien des Einsatzauftrags, die sich vor dem Merge
  ausprobieren lassen; der Deploy-Stand entfällt (vor dem Merge gibt es keinen Merge-Commit).
  Kriterien, die eine Sichtprüfung (Material) zeigt, stehen mit Screenshot und Video-Link da und
  brauchen keinen Zugang; eine Vorschau für sie nur, wenn der Mensch sie verlangt. Die Ränder der
  Sichtprüfung stehen wie in der Abnahme darunter. Für die übrigen
  der Zugang, in dieser Folge:
  0. Stehen zwei oder mehr PRs auf der Seite und braucht mindestens ein Kriterium die laufende
     App: der **Sammelstand** (`umsetzen`, **Vorschau**, `sammelstand`) mit allen PRs der Seite,
     statt je PR eine Vorschau. Er zeigt, was nach allen Merges zusammen gilt. Per `SendMessage`
     an den Trupp des ersten PRs „Rufe `umsetzen sammelstand <Einsatz-TICKET> <PR>…` auf.“ (läuft
     keine Session: Trupp nach `auftrag.md` mit diesen Worten). Bis er läuft, wartet die Seite wie
     bei der Vorschau. „Sammelstand nicht baubar …“ am Einsatz-Ticket: Die Seite kommt mit diesen
     Zeilen als Ausnahmen und je betroffenem PR dem Vorschlag `nacharbeit <TICKET>: …`; danach
     geht es weiter mit Punkt 1.
  1. Das Preview-Deployment des PRs, falls das Repo eines hat, ohne Weiterleitung: `environment_url`
     des jüngsten Status aus `gh api "repos/{owner}/{repo}/deployments?sha=<Kopf>" --jq
     '.[0].statuses_url'`, sonst ein Link aus `gh pr checks <n> --json name,link`, dessen Name
     „preview“ enthält.
  2. Sonst die **Vorschau** des Trupps (`umsetzen`, **Vorschau**), nur wenn mindestens ein
     Kriterium die laufende App braucht. Ein Kriterium, das eine noch nicht eingespielte Migration
     oder Geheimnisse braucht, die der Worktree nicht hat, steht als „erst nach dem Merge prüfbar“
     da. Läuft keine Vorschau am Kopf der Seite: per `SendMessage` an den Trupp „Rufe `umsetzen
     vorschau <TICKET>` auf.“ (läuft keine Session des Tickets mehr: Trupp nach `auftrag.md` mit
     `vorschau <TICKET>`). Bis sie läuft, wartet die Seite; im Lagebild unter „Läuft“: „Vorschau
     <TICKET> startet“. Steht „Vorschau nicht startbar …“ mit dem Kopf der Seite am Ticket, geht
     die Seite ohne Vorschau hinaus, mit dieser Zeile, und es geht kein neuer Auftrag an den Trupp. Adresse `localhost:<Port>` mit
     dem Port aus ihrem Kommentar. Der Weg dorthin nach `lokal.md`, Abschnitt **Umgebung**: ohne
     den Abschnitt oder mit lokalem Rechner die Adresse direkt öffnen (Claude in Chrome oder der eingebaute Browser der App,
     Browser-Regel in `gemeinsam.md`); per SSH trägt die Seite den fertigen Befehl `ssh -N -L
     <Port>:127.0.0.1:<Port> <SSH-Host>`, mit dem Wert der Zeile „SSH-Host:“; fehlt sie, steht
     `<SSH-Host>` da und einmal der Hinweis `/leitstelle-einrichten`. Per SSH öffnet die
     Leitstelle die Vorschau nicht selbst: Ihr Browser sähe `localhost` des Menschen, bevor die
     Weiterleitung steht.
- Die Stufe aus dem Skript steht mit dem Zusatz „nur zur Messung“.

Danach Kommentar am Einsatz-Ticket: „Übergabe vorgelegt (<Zeitpunkt>): #<n> @<Kopf>, …; Ausnahmen
<n>, Stufe <Stufe>“.

### Antwort

- **`übergeben <TICKET>`** (Einsatz-Ticket: alle PRs der letzten Seite; ein anderes Ticket: nur sein
  PR): Gibt es für diese PRs noch kein „Übergabe vorgelegt …“, zuerst die Seite vorlegen und auf
  die Antwort warten. Sonst je PR `headRefOid` gegen den Kopf der Seite prüfen. Hat er sich bewegt:
  für diesen PR nichts schreiben und die Seite kurz neu vorlegen (Material, **Veraltet**). Sonst an
  den PR
  (`gh pr comment <n> --body-file <Datei>`) und an sein Ticket: „Übergabe: geprüft am Kopf <sha>
  (<gh-Konto>). <eine Zeile, was ausprobiert wurde>“, mit `gh api user --jq .login` als Konto und
  der Zeile aus „So probierst du es aus“ bzw. den Worten des Menschen, darin Rollen statt Kunden-
  und Mandantennamen wie im Einsatzauftrag. Enthält die Zeile danach noch einen Namen, auch einen
  Eintrag aus `~/.config/leitstelle/sperrliste` (falls vorhanden; ohne Rücksicht auf
  Groß-/Kleinschreibung, auch als Teil eines Worts), entfällt sie. Bei einer Spec dazu an die
  Spec: „Übergabe: #<n> @<sha>, … (<gh-Konto>)“. Das Wort des Menschen ist die Zustimmung zu diesen
  Kommentaren. Läuft für einen übergebenen PR eine Vorschau (`umsetzen`, **Vorschau**): per
  `SendMessage` an seinen Trupp „Rufe `umsetzen vorschau aus <TICKET>` auf.“
- **`nacharbeit <TICKET>: <Text>`** bei offenem PR (**Nacharbeit vor dem Merge**, in jedem Repo,
  auch ohne Übergabe): Kommentar am Ticket „Nacharbeit vor dem Merge (<Zeitpunkt>): <Wortlaut>“,
  dann per `SendMessage` an den Trupp
  des Tickets: „Rufe `umsetzen nacharbeit <TICKET>` auf.“ Läuft keine Session des Tickets mehr:
  Trupp nach `auftrag.md` mit `nacharbeit <TICKET>` starten (`SKILL.md`, Schritt 6). Kein neues
  Ticket; die Änderung landet im selben PR. Danach ist die Übergabe veraltet, und die Seite kommt
  kurz wieder.

Fertig, wenn jeder PR der Seite eine aktuelle Übergabe trägt. Wer merged, regelt `SKILL.md`,
**Merge**. Merged ein anderer: Unter „Wartet auf dich“ steht dann ein Entwurf der Nachricht an ihn,
kurz und im Ton des Menschen, mit den übergebenen PRs in der Folge ihrer Blocker und dem Satz, dass
sie zusammen ausprobiert wurden, wo ein Sammelstand lief. Die Leitstelle schickt sie nicht.
