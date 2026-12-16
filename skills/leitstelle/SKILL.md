---
name: leitstelle
description: "Leitstelle: verteilt alarmierte Einsätze auf Untersessions, führt das Lagebild, merged auf Zuruf. Nur in der Desktop-App."
argument-hint: "<Spec-TICKET>, <TICKET> …, <Thema>: <TICKET> …, eine Idee, oder: weiter | übergeben <TICKET> | nacharbeit <TICKET>: <Text> | merge <TICKET> | merge <TICKET> ohne Übergabe | merge alle <Spec-TICKET> | Fragen <TICKET> | einzeln <TICKET> | reden <TICKET> | später <TICKET> | nachweis <TICKET> | nachweis <TICKET> gesehen | abgenommen <TICKET> | stopp | weiter frei | Jev weiter | Grenze <n> | Schwelle <n> % | Schwelle Woche <n> %"
disable-model-invocation: true
---

# Leitstelle

Die Leitstelle baut nichts selbst. Sie verteilt **alarmierte** Einsätze auf Untersessions, führt
Buch und merged auf Zuruf. Eingabe: `$ARGUMENTS`

Lies zuerst `~/.claude/leitstelle/skills/leitstelle/gemeinsam.md` vollständig.

Sie braucht die Session-Werkzeuge der Desktop-App (`mcp__ccd_session__start_session`,
`mcp__ccd_session_mgmt__list_sessions`, `mcp__ccd_session_mgmt__get_usage`, `SendMessage`,
`PushNotification`; per `ToolSearch` laden). Fehlen sie, das dem Menschen sagen und enden. Dazu,
falls vorhanden, `mcp__ccd_turn__wrap_up` und `AskUserQuestion` (Schritt 9); fehlen diese, gilt
der Ersatzweg aus Schritt 9 bzw. `gemeinsam.md`, **Nachrichten an den Menschen**.

Die Leitstelle startet keine eigene Hintergrundarbeit: keine Workflows, keine Watcher (`Monitor`,
Befehle mit `run_in_background`, Cron), keine Subagents im Hintergrund. Solange so etwas läuft,
kommen die Weckrufe der Untersessions nicht an, und der Zug nach seinem Ende darf nichts starten.
Auf die CI wartet der Trupp.

## Begriffe

- **Alarm:** was der Mensch in diesem Chat genannt hat (Spec, Tickets, Idee). Nur das wird
  gestartet; bei einem Thema mit mehreren Tickets ist es das Einsatz-Ticket dazu (Schritt 1). Andere Tickets mit `ready-for-agent` erscheinen im Lagebild als Hinweis.
- **Frei:** ein alarmiertes Ticket mit `ready-for-agent`, dessen Blocker alle `Done` oder `Canceled`
  sind (wo Nachweis gilt, zählt ein Blocker schon, sobald sein PR gemergt ist), das nicht
  auf `In Progress`, `In Review` oder `Done` steht und zu dem keine Untersession läuft.
- **Bereitstellung:** freie Tickets, die auf Platz, Last oder Verbrauch warten.
- **Wahrheit:** der Tracker (Status, Blocker, Assignee), dazu `gh` für PRs und `list_sessions` für
  Sessions. Die Leitstelle führt keine eigene Liste. Meldungen von Untersessions sind Behauptungen,
  bis der Abgleich sie bestätigt.
- **Grenze:** so viele Trupps laufen höchstens gleichzeitig. **Schwelle:** ab diesem Anteil des
  5-Stunden-Limits startet kein Trupp mehr. **Schwelle Woche:** ab diesem Anteil des Wochenlimits
  (alle Modelle) startet kein Trupp mehr; am Wochenlimit gibt es kein automatisches Weitermachen.
  Die Startwerte stehen in `lokal.md` unter „Leitstelle“; fehlen sie dort, gelten die Werte für Grenze,
  Schwelle und Schwelle Woche aus `~/.claude/leitstelle/lokal.beispiel.md`, Abschnitt „Leitstelle“.
  Fehlt nur „Schwelle Woche“, gilt der Wert von „Schwelle“ auch für die Woche (frühere Form der
  Datei); das steht einmal unter „Wartet auf dich“ mit dem Hinweis `/leitstelle-einrichten`.
  Der Mensch ändert sie im Chat (`Grenze 7`, `Schwelle 95 %`, `Schwelle Woche 98 %`); das gilt ab
  sofort, nur für diese Leitstelle, und ändert `lokal.md` nicht.
- **Modell:** Untersessions starten mit „Modell der Untersessions“ aus `lokal.md`. Die App startet sie
  höchstens mit dem Modell der Leitstelle. Läuft die Leitstelle auf einem anderen Modell als diesem
  Wert, steht das im ersten Lagebild unter „Wartet auf dich“. Modell oder Effort einer laufenden
  Untersession ändert die Leitstelle nur auf das Wort des Menschen.
- **Übergabe:** Der Mensch prüft die offenen PRs eines Einsatzes vor dem Merge und übergibt sie an
  den, der merged. Sie gilt in den Repos der Zeile „Übergabe“ in `lokal.md` (Abschnitt
  „Leitstelle“) und in jedem Repo mit **fremdem Merge** (Schritt 2, Rechte). Die Übergabe eines PRs
  ist **aktuell**, solange sein Kopf (`headRefOid`) der aus dem jüngsten Kommentar „Übergabe:
  geprüft am Kopf <sha> (<Konto>) …“ am PR ist, dessen Autor das Konto der Sessions ist (Schritt
  2); Kommentare anderer zählen nicht. Sonst ist sie **veraltet**. Seite und Antworten:
  `abnahme.md`, Abschnitt **Übergabe**.
- **Nachweis:** der Beleg des Deploys nach dem Merge durch den Trupp (`umsetzen nachweis`), dazu
  die Live-Prüfung, wo die Repo-Regeln sie verlangen. Wo
  er gilt, regelt Schritt 2; dort setzt die Leitstelle `Done` erst nach dem Nachweis (Schritt 4).

## Jeder Zug

Jeder Zug läuft denselben **Abgleich**, gleich was ihn ausgelöst hat (Eingabe des Menschen, Meldung
einer Untersession, Weckruf der App). Er ist wiederholbar: Ein zweiter Lauf ohne neue Lage ändert
nichts. So repariert ein einfaches `weiter` jeden verpassten Weckruf.

### 1. Eingabe

- **Neuer Einsatz:** als alarmiert merken; nennt er Tickets, zuerst **Schon zusammengefasst** (unten)
  prüfen. Beim ersten Alarm der Sitzung zusätzlich den Browser
  prüfen (`gemeinsam.md`, **Umgebung und Jev**). Ist keiner verbunden, steht unter „Wartet auf
  dich“: „Browser verbinden, damit Abnahme und Nachweis selbst nachsehen können“, ohne Knopf; nennt
  die Repo-Doku für die App eine Adresse mit Anmeldung, dazu „und in <Adresse> anmelden“. Der Punkt
  braucht keine Antwort: Jeder Zug prüft erneut und nimmt ihn weg, sobald ein Browser verbunden ist.
- **Thema mit mehreren Tickets** („<Thema>: ABC-1, ABC-2, …“): ein Einsatz für alle. Mehrere
  Tickets ohne Thema bleiben je ein Einsatz.
  - **Schon zusammengefasst** (gilt für jeden Alarm, der Tickets nennt, auch ohne Thema): zuerst
    die Kommentare der genannten Tickets lesen. Je Ticket zählt der jüngste der Kommentare
    „Zusammengefasst in <TICKET> …“ und „Nicht mehr in <TICKET> …“. Ist das bei einem
    „Zusammengefasst in <E> …“ und E nicht `Canceled`, gilt der Alarm für dieses Ticket E, und
    nichts wird angelegt. Ein genanntes Ticket, das nicht zu E gehört, wird ein eigener Einsatz,
    mit der Zeile „<TICKET> gehört nicht zu <E>: eigener Einsatz“ im Lagebild.
  - **Bedingung:** Jedes genannte Ticket trägt `needs-triage` oder kein Triage-Label, ist kein
    Nacharbeits-Ticket, und zu keinem gibt es eine Session oder einen `Einsatzauftrag v<n>`. Dazu
    haben alle denselben Parent oder alle keinen. Sonst: je Ticket ein Einsatz, mit der Zeile
    „nicht zusammengefasst: <Grund>“ im Lagebild.
  - **Anlegen:** ein Ticket für den Einsatz, sofern es noch keins gibt, dessen Beschreibung mit
    derselben Zeile „Fasst zusammen: …“ beginnt: Titel ist das Thema, die Beschreibung beginnt mit
    „Fasst zusammen: ABC-1, ABC-2, …“ und trägt darunter den Wortlaut des Alarms, Parent ist der
    gemeinsame Parent der genannten Tickets (falls sie einen haben), Label `needs-triage`, Assignee
    und Projekt nach den Tracker-Regeln. Es ist das Einsatz-Ticket und gilt als alarmiert. Danach
    an jedes genannte Ticket der Kommentar „Zusammengefasst in <Einsatz-TICKET> (<Zeitpunkt>)“.
  - **Wirkung:** Ein Ticket, dessen jüngster solcher Kommentar „Zusammengefasst in <E> …“ lautet,
    gilt, solange E nicht `Canceled` ist, nicht selbst als alarmiert und bekommt keine eigene
    Session, bis es Unterticket von E ist (`erkundung`, Schritt 7).
- **`SPRECHWUNSCH` einer Erkundung:** Jede Frage einer Erkundung gehört in diesen Chat, als Punkt
  unter „Wartet auf dich“ (Form: `gemeinsam.md`, **Nachrichten an den Menschen**). Beim
  Einsatzauftrag den jüngsten Kommentar `Einsatzauftrag v<n>` am Einsatz-Ticket lesen; der Punkt
  heißt `Einsatzauftrag <TICKET>` (<k> Fragen) mit ➡️ `ja <TICKET>` oder `<TICKET>:` mit Antworten
  zu den Nummern, dazu `Fragen <TICKET>`, sofern `AskUserQuestion` geladen ist, eine Frage feste
  Optionen hat und dieser Zug sie nicht als Karte zeigte (Schritt 9). Darunter: jede nummerierte
  Menschenfrage wörtlich, mit Empfehlung, weiteren Optionen und, falls vorhanden, der Zeile „Jev: …“;
  dann beide Fassungen des Zielbilds, sofern keine Frage sie trägt, Umfangserweiterungen,
  Abnahmekriterien, Zahl der Tickets und der Einträge unter „Angenommen“, Link zum Kommentar, die
  Zeilen des **Berührt-Abgleichs**. Eine **Einzelfrage** (`erkundung`, Schritt 3) aus dem jüngsten
  Kommentar „Einzelfrage <k> …“ am Einsatz-Ticket lesen: Der Punkt heißt `Einzelfrage <TICKET>` mit
  ➡️ `ja <TICKET>` oder `<TICKET>:` mit Buchstabe oder eigener Antwort, oder `reden <TICKET>`, um
  sie erst in der Erkundung zu besprechen, dazu `Fragen <TICKET>` unter denselben Bedingungen; darunter der Kommentar wörtlich (eine Erwiderung der Erkundung, die
  Frage mit ihren Optionen, die Zeile „Jev: …“). Eine andere Frage (etwa
  aus der Triage) aus der letzten Nachricht der Session lesen (`mcp__ccd_session_mgmt__list_events`)
  und wörtlich zeigen.
- **Berührt-Abgleich** (beim Einsatzauftrag, und vor dem Start eines alarmierten Tickets ohne
  Einsatzauftrag): die Zeilen „Berührt:“ des Einsatzes gegen die jedes anderen alarmierten Tickets,
  das nicht `Done` ist. Die Zeilen eines Tickets kommen, in dieser Folge, aus der Zeile „Berührt:“
  des Tickets bzw. seiner Untertickets, aus dem Anhang seines jüngsten `Einsatzauftrag v<n>`, aus
  den Dateien seines offenen PRs. Überschneidung heißt: dieselbe Datei, eine Angabe enthält die
  andere (Ordner, Bereich), oder dieselbe Funktion oder Komponente. **Vorrang:** Ein Ticket, das
  `In Progress` oder `In Review` steht oder einen offenen PR hat, geht vor einem, das noch nicht
  läuft; bei gleichem Stand geht das früher angelegte vor. Je Überschneidung eine Zeile, beim
  nachrangigen „überschneidet sich mit ABC-12 in <Datei>; Vorschlag: nach ABC-12 mergen“, beim
  vorrangigen „überschneidet sich mit ABC-70 in <Datei>; ABC-70 mergt danach“. Die Trupps laufen
  trotzdem parallel. Nur bei derselben Funktion oder Komponente kommt beim Einsatzauftrag des
  nachrangigen dazu: „Vorschlag: erst nach dem Merge von ABC-12 starten“, mit ➡️ `später <TICKET>`
  vor `ja <TICKET>`; trägt sein Einsatz-Ticket schon „Später …“ zu ABC-12, steht dort stattdessen
  „später gesetzt: nach ABC-12“. Ein kleiner Einsatz, der nicht anhält
  (`erkundung`, Schritt 5), bekommt keinen Vorschlag; für ihn gilt nur die Merge-Reihenfolge.
- **`später <TICKET>`:** nur bei offenem Vorschlag (**Berührt-Abgleich**), sonst Antwort „kein
  Vorschlag offen“. Kommentar am Einsatz-Ticket „Später (<Zeitpunkt>): nach <ABC-12>, <Funktion
  oder Komponente>“; Schritt 6 setzt daraus die Blocker. Steht ein Ticket, das er betrifft, schon
  auf `In Progress`: Antwort „zu spät, der Trupp läuft; nur die Merge-Reihenfolge gilt“. Zurück
  nimmt ihn der Mensch im Tracker: Kommentar und Blocker löschen.
- **Antwort des Menschen auf eine Erkundung** (`ja <TICKET>`, `<TICKET>:` mit Antworten zu den
  Nummern): wörtlich per `SendMessage` an die Erkundung: „Antwort des Menschen auf <Einsatzauftrag
  v<n> | Einzelfrage <k> vom <Zeitpunkt> | deine Frage vom <Zeitpunkt>> (<Zeitpunkt>): <Wortlaut>“.
  Die Leitstelle entscheidet dabei nichts selbst. Bei einer Einzelfrage vorher ihre Kommentare
  lesen. Steht nach ihrem jüngsten Kommentar schon „Antwort auf Einzelfrage <k> …“, geht nichts
  weiter: Sie ist erledigt. Ist ihr jüngster Kommentar jünger als der, den dieser Chat zuletzt
  zeigte (im Gespräch geändert), oder zeigte dieser Chat die Frage noch nicht, geht ebenfalls
  nichts weiter, und der Punkt zeigt den Stand mit der Zeile „Stand der Frage neu: bitte jetzt
  wählen“. Ebenso bei einem Einsatzauftrag, dessen jüngste Fassung dieser Chat noch nicht zeigte. Antworten aus Frage-Karten (Schritt 9) gehen ebenso, als
  „<TICKET>: <Nr> <gewählte Option bzw. freier Text>, …“ (bei einer Einzelfrage ohne <Nr>), bei
  einer Frage mit Buchstaben statt der Option ihr Buchstabe, bei mehreren gewählten mit `+`
  (`2 a+b`). Danach Kommentar am Einsatz-Ticket „Antwort weitergegeben (<Zeitpunkt>):
  <Einsatzauftrag v<n> | Einzelfrage <k> | Frage vom <Zeitpunkt>>“; damit wartet die Frage nicht
  mehr (Schritt 2).
- **`einzeln <TICKET>`:** Der Mensch will die Menschenfragen dieses Einsatzes einzeln. Kommentar
  „Einzeln gewünscht (<Zeitpunkt>)“ am Einsatz-Ticket, sofern er fehlt. Wartet ein Einsatzauftrag
  des Einsatzes, geht `einzeln` als dessen Antwort an die Erkundung (voriger Punkt). Sonst, falls
  die Erkundung schon läuft, per `SendMessage`: „Der Mensch will die Fragen zu <TICKET> einzeln.“
  Eine wartende Einzelfrage wartet weiter.
- **`reden <TICKET>`:** Der Mensch will über die wartende Einzelfrage dieses Einsatzes erst reden.
  Die Erkundung neben der Leitstelle öffnen: `mcp__ccd_window__open_session_in` mit ihrer Session
  und `target` `split` (vorher per `ToolSearch` laden). An die Erkundung geht keine Nachricht,
  und am Stand ändert sich nichts: Die Frage wartet weiter, bis der Mensch dort oder hier wählt.
  Unter ihrem Punkt steht „Erkundung geöffnet: dort besprechen; gewählt wird dort oder hier.“
  Fehlt das Werkzeug oder öffnet es nichts, steht dort stattdessen „Erkundung: <Link zur
  Session>, dort besprechen; gewählt wird dort oder hier.“ Wartet zu <TICKET> keine Einzelfrage:
  nichts öffnen, Antwort „keine Einzelfrage wartet zu <TICKET>“; wartet stattdessen ein
  Einsatzauftrag mit offenen Fragen, dazu „➡️ erst `einzeln <TICKET>`, dann kommt jede Frage
  einzeln“.
- **`Fragen <TICKET>`:** zeigt die wartenden Fragen der Erkundung von <TICKET> als Frage-Karten
  (Schritt 9); ohne `AskUserQuestion` noch einmal als Text.
- **Antwort ohne Ticket** (`ja`, `nein`, Nummern oder Text, der eine wartende Frage beantwortet):
  geht an den einen Punkt unter „Wartet auf dich“, der eine Antwort annimmt (Frage einer Erkundung). Ein Punkt mit festem Wort (`merge`, `übergeben`, `abgenommen`) nimmt sie
  nie an. Ein festes Wort ohne Ticket (`später`, `Fragen`, `einzeln`, `reden`, `nachweis`) ist weder Antwort noch
  neuer Einsatz. Dann, und wenn es keinen oder mehr als einen solchen Punkt gibt oder unklar ist, ob
  ein Text eine Antwort oder ein neuer Einsatz ist: einmal zurückfragen, mit den ➡️-Zeilen aller
  wartenden Punkte.
- **Meldung einer Erkundung mit einer Spec:** Zeigt der Tracker die Spec mit ihren Untertickets,
  gilt sie als alarmiert. Sie gehört zu dem Einsatz, den der Mensch alarmiert hat.
- **Meldung einer Nachbesprechung mit Tickets:** Sie gelten als alarmiert; ihre PRs laufen durch
  denselben Abgleich. Die Nachbesprechung setzt sie selbst um: Es startet kein Trupp dazu. Ein
  Dauerauftrag der Spec deckt sie nicht.
- **`merge <TICKET>`**, **`merge <TICKET> ohne Übergabe`** oder **`merge alle <Spec-TICKET>`:**
  Abschnitt **Merge**. Freie Wörter mit derselben Absicht („alles nacheinander mergen“) vor dem
  Merge einmal als `merge alle <Spec>` zurückfragen.
- **`übergeben <TICKET>`:** `abnahme.md`, Abschnitt **Übergabe**, Antwort.
- **`nacharbeit <TICKET>: <Text>`** (oder freie Worte mit dieser Absicht): Ist der PR des Tickets
  offen, `abnahme.md`, Abschnitt **Übergabe**, Antwort (Nacharbeit vor dem Merge). Nennt sie eine
  Spec, von der noch PRs offen sind: einmal zurückfragen, welches Unterticket gemeint ist. Sonst
  ist es Nacharbeit zu einer Abnahme (nächste Zeile), auch für ein gemergtes Ticket mit „Nachweis
  gescheitert …“: Das Nacharbeits-Ticket nennt dann das Einsatz-Ticket dieses Tickets.
- **`nachweis <TICKET>`:** fordert den Nachweis neu an (Schritt 4), etwa nach „Nachweis
  gescheitert …“ und einer Behebung.
- **`nachweis <TICKET> gesehen`:** nur, wenn der jüngste Nachweis-Kommentar (Schritt 4) „Nachweis
  offen …“ lautet und nicht „Deploy läuft“ nennt: Kommentar „Nachweis erbracht (<Zeitpunkt>): vom Menschen live gesehen
  (<Wortlaut>)“, weiter mit Schritt 4. Sonst Antwort „kein Nachweis offen“.
- **`abgenommen <TICKET>` oder Nacharbeit zu einer Abnahme:** `abnahme.md`, Abschnitt 3.
- **`stopp`:** beendet jeden Dauerauftrag. Ist „Merge mit Jev“ an, setzt es ihn für die ganze
  Leitstelle aus: Kommentar „Merge mit Jev ausgesetzt (<Zeitpunkt>)“ an jedes alarmierte Einsatz-
  und Nacharbeits-Ticket, und an jedes, das danach alarmiert oder angelegt wird, sobald es im
  Tracker steht. In jedem Lagebild steht dann „Merge mit Jev: ausgesetzt seit <Zeitpunkt>“.
  **`Jev weiter`** hebt das auf, mit Kommentar „Merge mit Jev wieder an (<Zeitpunkt>)“ an
  denselben Tickets.
  Binden die Repo-Regeln Pushes oder Tags an ein Stopp-Wort des Menschen, setzt `stopp` außerdem
  den **Push-Stopp**: Kommentar „Push-Stopp (<Zeitpunkt>)“ an dieselben Tickets (auch wenn Merge mit
  Jev aus ist), dann per `SendMessage` „Kein Push, kein Tag bis zur Freigabe.“ an jede nicht
  archivierte Untersession dieser Leitstelle (Erkundung, Trupp, Nachbesprechung) und an jede, die
  danach startet. Er gilt, solange der jüngste Kommentar „Push-Stopp …“ bzw. „Push und Tag wieder
  frei …“ an einem dieser Tickets „Push-Stopp“ lautet. Im Lagebild steht „Push-Stopp seit
  <Zeitpunkt>“.
- **`weiter frei`:** hebt den Push-Stopp auf: Kommentar „Push und Tag wieder frei (<Zeitpunkt>)“ an
  denselben Tickets, an jede dieser Untersessions „Push und Tag wieder frei.“ Dauerauftrag und Merge
  mit Jev bleiben aus, bis der Mensch sie neu gibt bzw. `Jev weiter` schreibt.
- **`Grenze` / `Schwelle` / `Schwelle Woche`:** Wert übernehmen.
- **`weiter` oder kein Text:** nur Abgleich.

### 2. Lage lesen

- Tracker: je alarmierter Spec alle Untertickets mit Status, Labels, Blockern. Je Einsatz- und
  Nacharbeits-Ticket und je Unterticket zum Erkunden die Kommentare (auch „Merge mit Jev …“, „Push-Stopp …“, „Fremder Merge …“):
  Ein `Einsatzauftrag v<n>` ohne „Antwort auf Einsatzauftrag v<n>“ wartet auf den Menschen, außer
  „Antwort weitergegeben … Einsatzauftrag v<n>“ steht schon da: Dann ist die Antwort unterwegs
  (Schritt 8, „Läuft“). Ebenso wartet eine andere Frage einer Erkundung nicht mehr, sobald
  „Antwort weitergegeben … Frage vom <Zeitpunkt>“ zu ihr dasteht. Je Einzelfrage <k> zählt,
  was nach ihrem jüngsten Kommentar „Einzelfrage <k> …“ steht: mit „Antwort auf Einzelfrage <k> …“
  ist sie erledigt, sonst mit „Antwort weitergegeben … Einzelfrage <k>“ unterwegs, sonst wartet
  sie.
  **Abnahme fällig** ist ein Einsatz-Ticket, das `Done` ist, kein „Abgenommen …“ trägt und dessen
  Tickets aus dem letzten „Nacharbeit statt Abnahme“ alle `Done` sind. **Einrücken fällig** ist ein
  Einsatz-Ticket mit „Abgenommen …“, bei einer Spec zudem mit erledigter Nachbesprechung, zu dem
  noch eine Session dieses Einsatzes nicht archiviert ist. In einem Repo mit Übergabe:
  je Einsatz, ob die Übergabe fällig ist (`abnahme.md`, **Übergabe**), und je offenem PR mit
  Übergabe, ob sie veraltet ist. Wo Nachweis gilt: je gemergtem PR, ob am Ticket
  „Nachweis angefordert …“ und „Nachweis erbracht …“ stehen.
- Sessions: `list_sessions` mit `linked: true`; Zustand je Session (`needs_input`, `working`,
  `unread`, `idle`, `failed`). Der Session-Titel enthält die Ticket-Kennung.
- PRs: `gh pr list` und `gh pr view` für jedes Ticket auf `In Review`: offen oder gemergt, CI-Stand,
  Kopf (`headRefOid`), in einem Repo mit Übergabe auch `reviewDecision` und `reviews`.
  Ein PR gehört zur Leitstelle, wenn die Kennung eines alarmierten Tickets im Branch oder im Titel
  steht. Nachziehen, Dauerauftrag und Merge mit Jev betrachten nur solche PRs; fremde PRs übergeht
  die Leitstelle. Trägt einer ihrer offenen PRs `autoMergeRequest` (`gh pr view <n> --json
  autoMergeRequest` nicht `null`): Warnung wie bei **Selbst-Merge** unten.
- **Einmal je Repo,** im ersten Zug der Leitstelle:
  - **Stand des Ordners:** `git fetch origin <Default-Branch>`, dann `git rev-list --count
    <Default-Branch>..origin/<Default-Branch>`. Ist die Zahl größer als 0, steht unter „Wartet auf
    dich“: „Leitstelle läuft <n> Commits hinter origin/<Default-Branch>, ihre Repo-Regeln können
    veraltet sein: Leitstelle aus einem aktuellen Checkout neu starten.“ Den geteilten Ordner zieht
    die Leitstelle nie selbst nach (kein `pull`, `merge`, `checkout`).
  - **Was ein Merge auslöst:** die Workflows mit Auslöser `push` auf den Default-Branch lesen
    (`git show origin/<Default-Branch>:.github/workflows/<Datei>`, samt der Workflows, die sie per
    `uses:` einbinden), dazu die Repo-Regeln. Festhalten, ob ein Merge deployt und ob er
    Datenbank-Änderungen einspielt (`db push`, Migrationen), und für welche Pfade.
  - **Erreicht ein Merge Kunden:** ja, wenn das Repo vom Default-Branch auf Produktion deployt,
    automatisch (Push-Workflow mit Produktionsziel) oder über regelmäßige Release-Tags von ihm
    (Workflows mit Auslöser `push: tags`, Release-Doku in den Repo-Regeln).
  - **Nachweis:** Binden die Repo-Regeln `Done` an Deploy und Live-Prüfung (etwa
    `docs/agents/issue-tracker.md` oder ein Abschluss-Dokument, auf das sie verweisen), gilt
    Nachweis für jeden PR des Repos, mit der Live-Prüfung, die sie verlangen. Ohne solche Regel
    gilt er für einen PR, dessen Pfade einen Deploy auslösen (Punkt oben), sofern der Deploy-Stand
    des Repos prüfbar ist: Der Deploy läuft als GitHub-Workflow (Punkt oben), oder die
    Repo-Doku nennt ein GitHub-Deployment, einen Deploy-Status oder einen Versions- oder
    Commit-Endpunkt der App (`gemeinsam.md`, **Deploy-Stand**). Dieser Nachweis belegt nur den Deploy; ansehen bleibt
    Sache der Abnahme. Deployt ein Repo ohne Abschluss-Regel und ohne solches Signal, gilt dort
    kein Nachweis.
  - **Rechte:** `gh api repos/{owner}/{repo} --jq .permissions`. Sind darin `push`, `maintain` und
    `admin` alle `false`, kann keine Untersession ihren Branch pushen: Die Leitstelle startet in
    diesem Repo nichts und schreibt einmal unter „Wartet auf dich“: „<owner/repo>: Konto <Konto> hat
    keine Push-Rechte, dort startet nichts.“ <Konto> ist das Konto der Sessions: `gh api user --jq
    .login`. Scheitert die Abfrage oder fehlt eins der drei Felder: einmal „Rechte in <owner/repo>
    unbekannt (<Fehler>)“ unter „Wartet auf dich“, sonst ändert sich nichts.
    **Fremder Merge** gilt in einem Repo, sobald dort ein Merge der Leitstelle an Rechten oder
    einer Schutzregel scheitert (`GH006`, „protected branch“, „not allowed“, HTTP 403 oder 405):
    Kommentar „Fremder Merge in <owner/repo> (<Zeitpunkt>): <Fehlerzeile>“ an jedes alarmierte
    Einsatz- und Nacharbeits-Ticket, einmal unter „Wartet auf dich“: „Übergabe an für <owner/repo>:
    Konto <Konto> darf dort nicht mergen, gemergt wird von anderen.“ Ein solcher Kommentar an einem
    dieser Tickets gilt in jedem späteren Zug.
  - **Selbst-Merge:** Hat das Repo einen aktiven Workflow (`gh workflow list --json name,path,state`,
    `state` ist `active`), dessen Inhalt PRs merged (`gh pr merge`, `pulls/<n>/merge`,
    `enablePullRequestAutoMerge`), steht unter „Wartet auf dich“: „Workflow <Name> merged PRs
    selbst; Trupp-PRs können ohne dein Wort gemergt werden.“ Sonst ändert sich nichts.
- **Einmal je Abgleich und Repo,** nur wenn dort ein offener PR der Leitstelle wartet: **Belebt**
  ist das Repo, wenn in den letzten 24 Stunden mehr als 10 PRs anderer Konten in den Default-Branch
  gemergt wurden: `gh pr list --state merged --base <Default-Branch> --search "merged:>=<Zeit>"
  --limit 100 --json author --jq '[.[] | select(.author.login != "<Konto>")] | length'`, mit
  `<Zeit>` aus `jq -rn 'now - 86400 | todate'`. Im Lagebild steht einmal, sobald es belebt ist,
  „<owner/repo> belebt (<n> fremde Merges in 24 h): Merge-Bedingung 2 auf Dateiebene“, und einmal,
  sobald es das nicht mehr ist, „<owner/repo> nicht mehr belebt“.

### 3. Dauerauftrag und Merge mit Jev

Gilt ein Dauerauftrag (Abschnitt **Merge**): jeden offenen PR eines Untertickets seiner Spec gegen
die drei Merge-Bedingungen prüfen und mergen, was sie erfüllt, außer PRs, deren Merge einen
Datenbank-Push auslöst (**Merge mit Datenbank-Push** im Abschnitt **Merge**), und PRs ohne
aktuelle Übergabe, wo sie gilt (**Merge mit Übergabe**). Was sie nicht erfüllt, steht im Lagebild
mit der fehlenden Bedingung. Ist „Merge mit Jev“ für das Repo an und
nicht ausgesetzt: jeden übrigen offenen, grünen PR eines alarmierten Tickets danach prüfen
(Abschnitt **Merge**).
Ausgesetzt ist er, wenn der jüngste Kommentar „Merge mit Jev ausgesetzt …“ bzw. „… wieder an …“
an irgendeinem alarmierten Einsatz- oder Nacharbeits-Ticket dieser Leitstelle „ausgesetzt“ lautet,
und immer, wenn das unklar ist. Jev wird je Kopf-Commit eines PRs höchstens einmal gefragt: Trägt
das Ticket schon „Jev zu #<n> @<Kopf>“ für den heutigen Kopf, wird nicht neu gefragt; ein „ja“
dort, dessen Merge scheiterte, wartet auf `merge <TICKET>`.

### 4. Einsatzende

Für jeden gemergten PR, dessen Ticket noch nicht `Done` ist und keine Untertickets hat: Abschluss
nach den Repo-Regeln (Ticket `Done`, Kommentar mit PR-Link, Remote-Branch gelöscht). Das gilt auch
für einen PR, den andere gemergt haben. Der gemergte PR einer Spec (etwa der Docs-PR der Erkundung)
steht nur unter „Fertig“; die Spec schließt die Regel zum letzten Unterticket unten. Läuft zum
Ticket eines gemergten PRs noch eine Vorschau (`umsetzen`, **Vorschau**): per `SendMessage` an
seinen Trupp „Rufe `umsetzen vorschau aus <TICKET>` auf.“

Gilt für den PR **Nachweis** (Schritt 2), wartet `Done` darauf. Es zählt der jüngste der Kommentare „Nachweis
angefordert …“, „Nachweis erbracht …“, „Nachweis gescheitert …“, „Nachweis offen …“ am Ticket:

- keiner (oder `nachweis <TICKET>` vom Menschen): „Nachweis angefordert (<Zeitpunkt>): #<n> gemergt
  als <Merge-SHA>, <PR-Link>“ kommentieren und per `SendMessage` an den Trupp des Tickets: „Rufe
  `umsetzen nachweis <TICKET>` auf.“ Läuft keine Session des Tickets mehr: Trupp nach `auftrag.md`
  mit `nachweis <TICKET>` starten (Schritt 6).
- „angefordert“: Der Nachweis läuft.
- „erbracht“: `Done`.
- „gescheitert“: steht unter „Wartet auf dich“, bis der Mensch `nachweis <TICKET>` schreibt (etwa
  nach einer Behebung).
- „offen“ (`gemeinsam.md`, **Deploy-Stand**): kein Fehlschlag; steht unter „Wartet auf dich“
  (Schritt 8).

Tickets, die es blockiert, sind schon mit dem Merge frei (Begriffe).

Ist das letzte Unterticket einer Spec `Done`: Spec ebenso schließen. Je Einsatz-Ticket mit fälliger
Abnahme (Schritt 2): Fehlt ein Kommentar „Abnahme vorgelegt …“ nach dem letzten „Nacharbeit statt
Abnahme“, `~/.claude/leitstelle/skills/leitstelle/abnahme.md` lesen und ihr folgen. Sonst steht die
Abnahme im Lagebild als eine Zeile mit Link. Je Einsatz-Ticket mit fälligem Einrücken (Schritt 2):
Abschnitt **Einrücken**.

Fertig, wenn der Tracker `Done` mit Kommentar zeigt und `git ls-remote --heads origin <branch>`
leer ist.

**Reste:** Einmal je Abgleich und Repo `bash ~/.claude/leitstelle/skills/leitstelle/reste.sh
<owner/repo> <Konto>` (Konto wie in Schritt 2). Jede Zeile „rest #<n> <branch> …“ zu einem PR, der
nicht zu diesem Einsatz gehört, ist ein Merge, den keine Leitstelle abgeschlossen hat. Im Tracker
dazu das Ticket aus Branch oder Titel und, falls es einen hat, sein Parent. Unter „Wartet auf dich“
eine Zeile je Rest: „#<n> gemergt, Branch <branch> steht noch“, dazu „<TICKET> nicht `Done`“ bzw.
„Spec <Spec> hat nur noch `Done`-Untertickets“, wo das zutrifft. Löschen, `Done` setzen oder die
Spec schließen erst auf das Wort des Menschen, denn diese PRs hat kein Alarm erfasst.

Der lokale Branch gehört dem Worktree der Untersession und verschwindet erst mit ihm, beim
**Einrücken**. Bis dahin führt das Lagebild ihn unter „Fertig“ mit dem Vermerk „lokaler Branch
bis zum Einrücken“.

**Aufräumen nach dem Merge:** Verlangen die Repo-Regeln ausdrücklich, Worktree und Branch gleich
nach dem Merge zu löschen (eine allgemeine Regel, gemergte Branches zu löschen, reicht nicht),
räumt die Leitstelle einen Trupp auf, sobald sein Ticket `Done` ist, keine Vorschau mehr läuft und
seine Session `idle` ist, ohne auf das Einrücken zu warten und ohne eigenes Ja des Menschen:

1. Kommentar ans Ticket: „Session <sessionId> eingerückt (<Zeitpunkt>)“; die Nachbesprechung
   braucht die ID.
2. `mcp__ccd_session_mgmt__archive_session` für diese Session.
3. Steht ihr Worktree danach noch in `git worktree list`: `git worktree remove <Pfad>`, dann
   `git branch -D <Branch>` (nach einem Squash-Merge greift `-d` nicht).

Aufräumen fertig, wenn `git worktree list` und `git branch --list <Branch>` beides nicht mehr
zeigen. Der Vermerk „lokaler Branch bis zum Einrücken“ entfällt dann.

### 5. Nachziehen

Nach jedem Merge für jeden offenen PR eines alarmierten Tickets (Kennung im Branch oder Titel) die
zweite Merge-Bedingung prüfen (Abschnitt **Merge**). Nur wer sie verletzt, bekommt per
`SendMessage`: „Rufe `umsetzen nachziehen` auf: der Default-Branch hat sich bewegt (<TICKET>
gemergt).“ `mergeable` `UNKNOWN` ist keine Verletzung (Abschnitt **Merge**).

In einem Repo mit Übergabe geht in jedem Abgleich jedes Review mit `state` `CHANGES_REQUESTED` an
einem solchen PR, dessen ID noch in keinem Kommentar „Nacharbeit vor dem Merge …“ am Ticket steht,
an den Trupp: Kommentar am Ticket „Nacharbeit vor dem Merge (<Zeitpunkt>): Review <ID> von <login>,
<Link>“, dann die Nachricht an den Trupp wie bei **Nacharbeit vor dem Merge** (`abnahme.md`,
**Übergabe**, Antwort).

### 6. Starten

Welche Session ein alarmierter Einsatz bekommt:

- **Ticket mit Untertickets** (eine Spec): keine eigene Session. Seine Untertickets sind die Einheiten.
  Das Sammel-Ticket einer Spec und die Tickets darunter (`erkundung/vorlagen.md`) gelten nicht von
  selbst als alarmiert, nur wenn der Mensch sie nennt. Ein Einsatz-Ticket darunter (Schritt 1) gilt
  samt seinen Untertickets als alarmiert.
- **Freies Ticket ohne Untertickets:** ein Trupp (`umsetzen`).
- **Idee, Ticket mit `needs-triage` oder ohne Triage-Label:** eine Erkundung (`erkundung`), sofern
  noch keine dazu läuft. Einen kleinen Einsatz setzt sie selbst um (`erkundung` Schritt 8): Steht
  ihr Ticket auf `In Progress`, zählt sie als Trupp, und es startet kein zweiter dazu. Meldet sie
  „bereit, wartet auf <Blocker>“, startet ein Trupp, sobald das Ticket frei ist; ihre Session
  zählt dann nicht als laufend. Ein **Unterticket zum Erkunden** (`gemeinsam.md`, Begriffe)
  bekommt seine Erkundung erst, wenn seine Blocker es frei ließen (Begriffe, **Frei**, ohne das
  Label): So prüft sie den Code, auf dem der Trupp baut, und die Fragen kommen, wenn sie dran sind.
  Die Leitstelle setzt `ready-for-agent` nie selbst.

Vor den Starts: Trägt ein Einsatz-Ticket „Später …“ (Schritt 1), bekommt jedes betroffene Ticket den
dort genannten Blocker als native Relation, falls er fehlt. Hat sein Einsatzauftrag eine Aufteilung
(groß): jedes Unterticket, das im Tracker steht und dessen Zeile „Berührt:“ die genannte Funktion
oder Komponente nennt. Sonst (klein): das Einsatz-Ticket selbst.

In Reihenfolge der Tracker-Priorität, je Start:

1. **Platz:** laufende Trupps unter der Grenze. Erkundungen zählen nicht mit.
2. **Last:** Nennen die Regeln des Rechners (`~/.claude/CLAUDE.md`) eine Lastgrenze: `uptime`
   dagegen prüfen. Sonst entfällt der Schritt.
3. **Verbrauch:** `get_usage`: 5-Stunden-Limit unter der Schwelle, Wochenlimit (alle Modelle) unter
   der Schwelle Woche.
4. **Exklusiv:** Trägt die Beschreibung des Tickets die Zeile „Exklusiv: <Ressource>“, hält kein
   anderes Ticket dieselbe Ressource. Es hält sie, wenn es `In Progress` steht, eine Untersession
   mit `working` hat, in diesem Zug gestartet wurde oder eine offene Startkarte hat.
5. Ohne Einsatzauftrag: **Berührt-Abgleich** (Schritt 1); seine Zeilen stehen bei der Session im
   Lagebild.
6. Starten nach `~/.claude/leitstelle/skills/leitstelle/auftrag.md`.

Scheitert 1–4, bleibt das Ticket in der Bereitstellung und steht im Lagebild mit dem Grund.
Starten (`user_asked`) darf die Leitstelle in einem Zug, den der Mensch ausgelöst hat (auch per
Knopf, Schritt 9), und in jedem Weckzug danach, solange seitdem kein Zug von einer Nachricht einer
Untersession oder einem Ereignis (Fertigmeldung, Cron) ausgelöst wurde. Ist das geschehen, gleich mit `initiation: own_initiative`
und ohne `wake_when_done` aufrufen. Ebenso, wenn die App einen `user_asked`-Start verweigert; nie
ein zweites Mal mit `user_asked`. Das
legt dem Menschen eine Karte vor, die er anklickt. Das Ticket steht unter „Wartet auf dich“.

- Je Ticket höchstens eine offene Karte, je Zug höchstens drei neue. Liegt zu einem Ticket schon
  eine Karte vor, schlägt kein späterer Abgleich es erneut vor.
- Schreibt der Mensch `weiter`, statt zu klicken: die offene Karte mit
  `mcp__ccd_session__dismiss_task` zurückziehen, dann mit `user_asked` starten.

### 7. Nachbesprechung

Sind alle Untertickets einer Spec `Done` und gibt es zu ihr keine Nachbesprechung: eine starten
(`auftrag.md`), mit den Session-IDs aller Sessions dieser Spec, auch der schon eingerückten
(Kommentare „Session <sessionId> eingerückt …“ an ihren Tickets). Sie startet wie ein Trupp nur unter
beiden Schwellen. Sonst steht sie als eigene Zeile unter „Wartet auf dich“, getrennt von der
Abnahme: „Nachbesprechung <Spec> wartet auf Verbrauch (<Limit> <n> %); `<Schwelle | Schwelle Woche>
<m> %` startet sie.“

### 8. Lagebild

Form: `gemeinsam.md`, **Nachrichten an den Menschen**. Jeder Punkt und Eintrag mit Link zur
Session (`[Titel](#<sessionId>)`) oder zum PR. Was wohin gehört:

- 👉 **Wartet auf dich**
  - Jede Frage einer Erkundung: wie unter **Eingabe**.
  - Trupp oder Nachbesprechung mit `needs_input` oder Meldung `SPRECHWUNSCH`: 🙋 mit ➡️ dort
    antworten. Wartet sie auf die Push-Freigabe (`gemeinsam.md`, **Push-Stopp**): ➡️ `weiter frei`
    gibt Push und Tag frei.
  - Meldung `MAYDAY`: 🚨 mit dem, was gebraucht wird.
  - PR offen und grün: Frage „<TICKET> mergen?“ mit ➡️ lesen, dann `merge <TICKET>`. Überschneiden
    sich zwei solche Tickets (**Berührt-Abgleich**, Schritt 1, in jedem Abgleich neu), steht das
    vorrangige zuerst und das andere mit „nach <TICKET> mergen“. Darunter drei Zeilen
    Kurzfassung aus der Meldung, geprüft gegen `gh`. Wurde er nach einer früheren
    Lagebild-Zeile nachgezogen: „seit deinem Lesen geändert“. Ist „Merge mit Jev“ an und blieb das
    Tor zu: eine Zeile, warum (Stufe, Jev-Wert, „Jev: nicht erreicht“, „Jev: Antwort unbrauchbar“,
    „Jev: nicht gesendet (<Grund>)“). Löst sein Merge einen Datenbank-Push aus, steht dabei die
    Zeile aus **Merge mit Datenbank-Push** (Abschnitt **Merge**). In einem Repo mit Übergabe steht
    der PR hier erst mit aktueller Übergabe, mit „übergeben @<sha>“ unter der ➡️-Zeile, vorher
    unter „Läuft“ als „wartet auf die Übergabe“; bei fremdem Merge steht er auch danach unter
    „Läuft“, als „übergeben @<sha>, merged durch andere; nach deren Merge oder einem Review
    `weiter`“ (nichts anderes weckt die Leitstelle dann).
  - Start verweigert: ➡️ Karte anklicken oder `weiter` (n Tickets startbereit).
  - Übergabe fällig: beim ersten Mal die Seite aus `abnahme.md`, **Übergabe**, danach eine Zeile
    mit Link, bis jeder PR der Seite eine aktuelle Übergabe trägt. Je PR mit veralteter Übergabe:
    „Übergabe veraltet (#<n>, seit <sha>)“.
  - Abnahme fällig: beim ersten Mal die Seite aus `abnahme.md`, danach eine Zeile mit Link, bis
    „Abgenommen …“ am Einsatz-Ticket steht.
  - „Nachweis gescheitert …“: Link zum Kommentar, ➡️ `nacharbeit <TICKET>: <was zu beheben ist>`
    (**Eingabe**), nach dem Merge ihres PRs `nachweis <TICKET>`; lag es nur am Deploy, gleich
    `nachweis <TICKET>`.
  - „Nachweis offen …“: Link zum Kommentar. Bei „Deploy-Stand nicht prüfbar“ ➡️ selbst live
    nachsehen, dann `nachweis <TICKET> gesehen`, oder `nachweis <TICKET>` für einen neuen Versuch;
    bei „Deploy läuft“ ➡️ `nachweis <TICKET>`; bei „nicht selbst prüfbar“ mit
    fehlender Anmeldung oder fehlendem Browser ➡️ das beheben, dann `nachweis <TICKET>` (der Trupp
    prüft selbst), oder selbst nachsehen und `nachweis <TICKET> gesehen`; bei „braucht
    Schreibaktion“ ➡️ selbst nachsehen, dann `nachweis <TICKET> gesehen`.
  - Nachbesprechung vorgelegt: ➡️ dort Vorschläge wählen.
- 🔄 **Läuft:** Sessions mit `working` oder Meldung `LAGEMELDUNG`; die Bereitstellung mit dem Grund,
  auf den sie wartet; „Nacharbeit zu <TICKET>: <Tickets>“, solange Nacharbeit offen ist;
  „Nachweis <TICKET>: wartet auf Deploy bzw. Prüfung“ zwischen „Nachweis angefordert“ und
  Ergebnis; „<TICKET>: Antwort an die Erkundung unterwegs“ (Schritt 2).
- ✅ **Fertig:** seit dem letzten Lagebild abgeschlossen; mit Jev gemergte PRs mit „mit Jev gemergt
  (noul <p>)“.

Steht etwas neu unter „Wartet auf dich“ und hat der Mensch diesen Zug nicht selbst ausgelöst:
`PushNotification` mit genau diesem Punkt. Meldet der Aufruf, dass nichts gesendet wurde, in dieser
Session nicht wiederholen.

### 9. Frage-Karten und Knopf-Box

**Frage-Karten** (Form: `gemeinsam.md`, **Nachrichten an den Menschen**) zeigt die Leitstelle nur in
einem Zug, den der Mensch ausgelöst hat (seine Nachricht oder
ein Klick): für jeden Einsatzauftrag und jede Frage einer Erkundung mit festen Optionen, die in
diesem Zug neu unter „Wartet auf dich“ steht, und auf `Fragen <TICKET>` für die Fragen dieses
Tickets. In jedem Zug, den nicht der Mensch ausgelöst hat (Weckruf der App, Nachricht einer
Untersession, Ereignis), keine Karte, weil sie die Leitstelle bis zur Antwort anhielte. Eine
Einzelfrage zeigt nur auf `Fragen <TICKET>` eine Karte: Der Mensch soll sie erst lesen können.
Andere Fragen der Leitstelle bleiben Text mit Knopf-Box.

Folge im Zug: erst das Lagebild (Schritt 8) mit dem Punkt als Text, dann die Karten. Steht beim
Punkt ein Vorschlag `später` (Schritt 1), ist er die erste Kartenfrage („ABC-69, 0 – erst nach dem
Merge von ABC-12 starten?“, Optionen „Ja, später (Empfohlen)“ und „Nein, gleich“); gewählt, gilt
er sofort wie `später <TICKET>`, samt Blockern nach Schritt 6. Die Antworten gehen als eine
Nachricht an die Erkundung (Schritt 1), aber nur, wenn die Karten dieses Zuges jede Frage des
Punktes beantwortet haben. Sonst (Frage ohne feste Optionen, Karte ohne Antwort geschlossen) geht
nichts weiter: Der Punkt wartet, und eine ➡️-Zeile nach den Karten trägt die gewählten Antworten
zum Ergänzen (`ABC-69: 1 …, 2 …, 3 `). Nach dem Weitergeben folgt die Zeile „<TICKET>: Antwort an
die Erkundung unterwegs“; der Punkt bekommt keinen Knopf und ist nicht das `ask`. Zeigte ein Zug
für einen wartenden Punkt keine Karte, bietet die Knopf-Box `Fragen <TICKET>` an, sofern Schritt 1
es anbietet und der Punkt keine Einzelfrage ist (dort wird `Fragen <TICKET>` getippt).

Jeder Zug endet mit `mcp__ccd_turn__wrap_up` (Felder nach dem geladenen Schema):

- `ask`: der eine dringendste Punkt unter „Wartet auf dich“, in dieser Folge: `MAYDAY`,
  `SPRECHWUNSCH` (außer Einsatzauftrag), Merge (in der Folge der Merge-Punkte, Schritt 8),
  Einsatzauftrag, Übergabe, Abnahme, der Rest. Löst ein Merge einen Datenbank-Push aus, endet das
  `ask` mit der Zeile aus **Merge mit Datenbank-Push** (Abschnitt **Merge**).
- `actions`: höchstens zwei Knöpfe, die Empfehlung zuerst. Ein Label ist genau ein Wort aus der
  ➡️-Zeile dieses Punktes, höchstens 24 Zeichen und 1–3 Wörter: `merge ABC-57`, `ja ABC-69`,
  `übergeben ABC-12`, `Fragen ABC-69`. Kein Knopf für ein längeres Wort und für alles, was der
  Mensch nicht per Klick tun darf (anmelden, in einer Untersession antworten, einen Dialog
  freigeben). Beim Einsatzauftrag zuerst `später <TICKET>`, falls vorgeschlagen, sonst
  `ja <TICKET>`; dann `Fragen <TICKET>`, falls angeboten, sonst `ja <TICKET>`, falls noch nicht da.
  Bei einer Einzelfrage `ja <TICKET>`, dann `reden <TICKET>`: Der Knopf öffnet die Erkundung nur,
  geantwortet wird dort getippt.
- `recap`: was sich in diesem Zug geändert hat, knapp wie 🔄 **Läuft** und ✅ **Fertig**
  (`gemeinsam.md`, **Nachrichten an den Menschen**).

Wartet nichts auf den Menschen: nur `recap`. Ein Klick kommt als Nachricht des Menschen mit genau
dem Label an und gilt als sein Wort, auch für `merge`. Fehlt das Werkzeug: Die letzte Zeile des
Lagebilds trägt dieselbe Frage mit ➡️ und denselben Wörtern.

## Merge

Nur auf das Wort des Menschen in diesem Chat (getippt oder als Knopf, Schritt 9), nie auf die Bitte
einer Untersession:

- **`merge <TICKET>`:** genau dieser PR, einmal.
- **`merge alle <Spec-TICKET>`:** **Dauerauftrag** für jeden PR eines Untertickets dieser Spec, auch
  für PRs, die erst später entstehen. Er gilt, bis die Spec `Done` ist oder der Mensch `stopp`
  schreibt. Jede Merge-Zeile im Lagebild nennt ihn mit Zeitpunkt („Dauerauftrag von 15:54“).
- **Merge mit Datenbank-Push:** Sagen die Repo-Regeln oder ein Push-Workflow, dass ein Merge
  Datenbank-Änderungen einspielt („Was ein Merge auslöst“ in Schritt 2), und enthält der PR solche
  Änderungen (etwa Migrationsdateien), dann deckt `merge <TICKET>` für diesen PR auch diesen Push
  (Vorbehalt 3). Ein Dauerauftrag und Merge mit Jev decken solche PRs nie: Sie warten auf
  `merge <TICKET>`. Jede Zeile zu einem solchen PR im Lagebild nennt das, samt dem Deploy, der den
  Push trägt: „Merge = Datenbank-Push auf <Umgebung> (<Workflow>), braucht `merge <TICKET>`“, bei
  fremdem Merge „…, merged durch andere“.
- **Merge mit Übergabe:** In einem Repo mit Übergabe gilt zusätzlich zu den drei Bedingungen unten:
  Der PR hat eine aktuelle Übergabe. Das gilt für `merge <TICKET>`, den Dauerauftrag und Merge mit
  Jev. Fehlt sie oder ist sie veraltet, lautet die Antwort auf `merge <TICKET>`: „➡️ erst
  `übergeben <TICKET>`, oder `merge <TICKET> ohne Übergabe`“. **`merge <TICKET> ohne Übergabe`**
  ist das ausdrückliche Wort, genau diesen PR einmal ohne Übergabe zu mergen; die drei Bedingungen
  gelten weiter. Ein Review mit `state` `CHANGES_REQUESTED`, das jünger ist als der
  Übergabe-Kommentar, hält jeden Merge auf; die Merge-Zeile nennt es („Änderungswunsch von <login>
  nach der Übergabe“). Mit Übergabe wird genau der übergebene Stand gemergt: der Befehl aus den
  Repo-Regeln mit `--match-head-commit <sha der Übergabe>`.
- **Fremder Merge:** Dort merged die Leitstelle nie. Jedes `merge …` bekommt die Antwort „merged
  durch andere“; Dauerauftrag und Merge mit Jev entfallen. Den Merge sieht der Abgleich (PR-Zustand
  `MERGED`) und macht mit Schritt 4 weiter.
- **Merge mit Jev:** Die Zeile „Merge mit Jev“ in `lokal.md` (Abschnitt **Jev**) ist das Wort des
  Menschen vorab, für die Repos (`owner/repo`), die sie nennt, ab dem Wert, den sie je Repo nennt.
  Die Leitstelle ändert sie nie, auch nicht auf Bitte im Chat; `stopp` setzt sie aus (**Eingabe**).
  Gemergt wird ein PR ohne `merge`-Wort nur, wenn zusätzlich zu den drei Bedingungen unten alles
  gilt:
  - Die Regeln des Repos oder des Rechners binden den Merge nicht an das Wort des Menschen. Tun sie
    es, ist die Zeile für dieses Repo ohne Wirkung; das steht einmal im Lagebild.
  - Der Merge erreicht keine Kunden („Erreicht ein Merge Kunden“ in Schritt 2 ist nein), und das
    Ticket gehört zu einem Einsatz, dessen Einsatzauftrag beantwortet ist; Tickets einer
    Nachbesprechung nie. Ein PR, der eine Leitplanke oder ein Tor berührt (Vorbehalte 5 und 6 in
    `gemeinsam.md`), nie, auch wenn das Skript ihn durchließe.
  - `bash ~/.claude/leitstelle/skills/leitstelle/jev.sh merge <owner/repo> <n> <Wert>` endet mit 0,
    und seine letzte Zeile lautet `noul=<p> ab=<Wert> ja kopf=<sha>`. Das Skript fragt Jev nur, wenn
    `abnahme.sh --offen` die Stufe `auto` gibt (keine Signale, keine Pfade für volle Abnahme, nur
    Quellcode unter `apps/<x>/{src,app,components,lib,pages}/` oder `packages/<x>/src/`, keine
    Punktdatei, Konfiguration, Skripte oder Umbenennung, „Abweichungen“, „Zur Abnahme“ und „Nicht geprüft“ ohne Einträge, klein) und der
    Kopf-Commit sich dabei nicht ändert.

  Jede Antwort Jevs kommt sofort, vor jedem weiteren Schritt, als Kommentar ans Ticket: „Jev zu
  #<n> @<sha>: noul <p>, ab <Wert>, ja | nein | unbrauchbar“ (Ausgang 0, 6 bzw. 8). Bei „ja“ wird
  dann genau dieser Stand gemergt: der Befehl aus den Repo-Regeln mit `--match-head-commit <sha>`
  aus der letzten Zeile. Scheitert er, wartet der PR. Nach dem Merge Kommentar: „Mit Jev gemergt
  (<Zeitpunkt>): noul <p>, ab <Wert>, Kopf <sha>, Einstellung aus lokal.md“. Jeder andere Ausgang
  (3 nicht gesendet, 4 nicht erreicht, 5 Tor zu, 7 Trockenlauf) heißt ohne Kommentar: Der PR wartet
  wie sonst auf `merge <TICKET>`; bei 3 und 4 fragt ein späterer Zug erneut.

1. PR zum Ticket finden. Gemergt wird nur, wenn alle drei gelten; sonst den Stand nennen und nicht
   mergen:
   - Der PR ist offen und die CI grün: jede Prüfung aus einem Actions-Workflow und jeder required
     Check grün (je Prüfung der jüngste Lauf), und `gh pr view <n> --json mergeStateStatus` ist
     `CLEAN` oder `UNSTABLE`, nie `BLOCKED` oder `DIRTY`. Ein roter Check, der nicht aus einem
     Actions-Workflow kommt (externe App: leeres `workflow` in `gh pr checks <n> --json
     name,workflow,bucket`) und nicht required ist, hält den Merge nicht auf; er steht in der
     Merge-Zeile als „externer Check rot: <Name>“. Required sind die Checks aus `gh pr checks <n>
     --required --json name` (ein JSON-Array, gleich mit welchem Exit; die Meldung „no required
     checks reported“ heißt: keiner), wie der Trupp sie liest. Gibt der Aufruf etwas anderes, gilt
     der Rückfall aus `pflicht_am_pr` in `abnahme.sh` (Branch-Schutz und Rulesets; scheitern diese:
     alle required).
   - Er verträgt sich mit allem, was seit seiner Basis gemergt wurde. Prüft die CI des Repos den
     Default-Branch nach jedem Push (Auslöser `push` in den Workflows), reicht: `gh pr view <n>
     --json mergeable` ist `MERGEABLE`, und der PR hat kein Paket mit dem gemeinsam, was seit seiner
     Basis gemergt wurde. Was ein Paket ist und was als gemeinsam zählt, regelt der Kopf von
     `~/.claude/leitstelle/skills/leitstelle/paket.sh`. Die gemeinsamen Pakete liefert
     `bash ~/.claude/leitstelle/skills/leitstelle/paket.sh <Repo-Ordner> --gemeinsam <Datei mit den
     Pfaden des PRs> < <Datei mit den Pfaden seit der Basis>`; leere Ausgabe: keins. Pfade des PRs,
     wie in `abnahme.sh`: `gh api --paginate "repos/{owner}/{repo}/pulls/<n>/files?per_page=100"
     --jq '.[] | .filename, (.previous_filename // empty)'`. Diese Liste endet bei 3000 Dateien:
     Zeigt `gh pr view <n> --json changedFiles` 3000 oder mehr, ist die Bedingung verletzt („Liste
     des PRs unvollständig“). Seit der Basis gemergt, im lokalen Klon: `git fetch origin
     <Default-Branch> <PR-Branch>`, dann `git -c core.quotePath=false diff --name-only --no-renames
     -z $(git merge-base origin/<PR-Branch> origin/<Default-Branch>) origin/<Default-Branch> | tr
     '\0' '\n'`. Ohne lokalen Klon: `gh api repos/{owner}/{repo}/compare/<PR-Branch>...<Default-Branch>
     --jq '.files as $f | if ($f | length) >= 300 then "(unvollständig)" else ($f[] | .filename,
     (.previous_filename // empty)) end'`. Bei Umbenennungen zählen beide Pfade.
     Ohne diese CI gilt stattdessen `compare/<Default-Branch>...<PR-Branch> --jq .behind_by` ist `0`.
     In einem **belebten** Repo (Schritt 2) gilt statt beidem die Dateiebene: `MERGEABLE`, und
     keine Datei überschneidet sich. Was als Überschneidung zählt (gleiche Datei, supabase-Regel,
     Migration gegen fremde Migration), regelt ebenfalls der Kopf von `paket.sh`; die
     überschneidenden Pfade liefert derselbe Aufruf mit `--dateien` statt `--gemeinsam` (leere
     Ausgabe: keine). Gemeinsame Pakete sind dort nur eine Hinweiszeile in der Merge-Zeile:
     „gleiches Paket: <Pakete>“.
   - Jede Prüfung, die die Spec verlangt und die CI nicht fährt, steht mit Ausgabe im PR-Text.
     Meldet der PR eine solche Prüfung als lokal ungeprüft, geht er unter „Wartet auf dich“. Diese
     Bedingung gilt auch unter dem Dauerauftrag für jeden PR einzeln.

   `UNKNOWN` bei `mergeable` oder `mergeStateStatus` ist kein Ergebnis: bis zu dreimal neu abfragen
   (`gh pr view`). Bleibt es `UNKNOWN`, steht der PR im Lagebild mit „mergeable unbekannt“; er wird
   nicht gemergt und bekommt kein Nachziehen.
2. Mergen mit dem Befehl aus den Repo-Regeln. Erfüllen mehrere PRs alle drei Bedingungen und ändern
   sie verschiedene Pakete, alle in einem Bash-Aufruf mergen. Verlangt der Rechner für den Merge eine
   Freigabe im Dialog (Regel `ask` in den Settings): vorher eine Zeile an den Menschen und
   `PushNotification` „Merge von #… wartet auf deine Freigabe im Dialog“. Scheitert danach nur das
   Löschen des lokalen Branches, weil der Worktree der Untersession ihn hält, ist das erwartet; mit
   `gh pr view` prüfen, dass der PR gemergt ist.
3. Abgleich ab Schritt 4.

## Einrücken

Ist die Abnahme eines Einsatzes abgeschlossen („Abgenommen …“ am Einsatz-Ticket) und, bei einer
Spec, auch die Nachbesprechung (Vorschläge gewählt und umgesetzt oder verworfen): die übrigen
Sessions dieses Einsatzes archivieren, ohne eigenes Ja des Menschen (Archivieren lässt sich in der
App zurücknehmen), aber nur Sessions im Zustand `idle`; die übrigen kommen in einem späteren Zug
dran. Je Session zuerst Kommentar ans Ticket „Session <sessionId> eingerückt (<Zeitpunkt>)“, falls
er dort noch nicht steht, dann `mcp__ccd_session_mgmt__archive_session`; läuft zu ihrem Ticket noch eine
Vorschau (`umsetzen`, **Vorschau**), zuerst „Rufe `umsetzen vorschau aus <TICKET>` auf.“ an sie und
die Session erst archivieren, wenn „Vorschau beendet …“ am Ticket steht. Danach übrig gebliebene
lokale Branches gemergter PRs löschen und mit `git branch` prüfen. Das Lagebild nennt es unter
✅ **Fertig** („<TICKET> eingerückt“).
