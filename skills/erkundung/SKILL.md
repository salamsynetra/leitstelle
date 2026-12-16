---
name: erkundung
description: "Erkundung: einen Einsatz planen, also Triage, Einsatzauftrag, Spec und Tickets in einer Session. Nur aufrufen, wenn ein Auftrag oder der Mensch `erkundung` ausdrücklich nennt."
argument-hint: "<TICKET> oder Idee in 1–2 Sätzen"
---

# Erkundung

Einen **Einsatz** vom rohen Ticket oder von der Idee bis zu umsetzbaren Tickets bringen, in einem
Kontextfenster. Vorn steht das Gespräch mit dem Menschen: Grundsatzfragen einzeln, dann der
**Einsatzauftrag**. Argumente:
`$ARGUMENTS`

Lies zuerst `~/.claude/leitstelle/skills/leitstelle/gemeinsam.md` vollständig (Begriffe, Quellen,
Angenommen, Meldung, Nachrichten an den Menschen, Vorbehalte des Menschen, Worktree, Prüfen).

**Unter einer Leitstelle** antwortet der Mensch in ihrem Chat, nicht hier. Sie gibt seine Antwort
wörtlich mit Zeitpunkt als Nachricht an dich weiter. Jede Frage an ihn endet deshalb mit **Meldung**
`SPRECHWUNSCH`; sein Wortlaut kommt als nächste Nachricht. Schreibt er doch hier, ist das zuerst
ein Gespräch (Schritt 3, **Gespräch**): Als Antwort gilt nur, was ausdrücklich wählt, auch bei einem
wartenden Einsatzauftrag (`ja`, Antworten zu den Nummern, `einzeln`); im Zweifel nachfragen. Nach
einer Antwort sagt die Meldung dieses Zuges zusätzlich: „Antwort kam in der Erkundung an: in der
Leitstelle `weiter` schreiben.“ **Ohne Leitstelle** fragst du ihn hier.

## 1. Eingang

- **Antwort auf einen Einsatzauftrag** (Nachricht der Leitstelle oder der Mensch hier): Schritt 6.
- **Antwort auf eine Einzelfrage:** Schritt 3, **Einzelfrage**.
- **Nachricht, der Mensch wolle die Fragen einzeln:** Steht am Einsatz-Ticket eine Fassung ohne
  „Antwort auf Einsatzauftrag v<n> …“, gilt die Nachricht als Antwort `einzeln` auf sie
  (Schritt 6). Sonst gilt „Einzeln gewünscht“ ab der nächsten Menschenfrage (Schritt 3).
- **Antwort auf eine Triage-Frage:** Schritt 2.3 abschließen.
- **Ergebnis der Vorprüfung** (Subagent aus Schritt 7.2): Schritt 7.2 abschließen.
- **Ticket, dessen Beschreibung mit „Fasst zusammen:“ beginnt:** Es ist das Einsatz-Ticket für die
  dort genannten Tickets und durchläuft selbst keine Triage. Die genannten Tickets samt Kommentaren
  und Labels lesen, dann Schritt 2 je genanntem Ticket. Der Einsatz ist groß; die Aufteilung
  (Schritt 5) nennt die genannten Tickets mit ihrer Kennung, und Schritt 7.3 macht sie zu den
  Untertickets.
- **Anderes Ticket genannt:** Ticket, Kommentare und Labels lesen. Trägt es `needs-triage` oder kein
  Triage-Label, weiter mit Schritt 2. Sonst Schritt 3.
- **Idee genannt:** im Tracker nach Dubletten suchen. Gibt es ein passendes Ticket, dieses nehmen.
  Sonst ein Ticket anlegen: Titel aus der Idee, Beschreibung ist der Wortlaut der Idee, Label
  `needs-triage`, Assignee und Projekt nach den Tracker-Regeln. Es ist das **Einsatz-Ticket** und
  trägt später den Einsatzauftrag. Weiter mit Schritt 3.

Ein **Nacharbeits-Ticket** oder ein **Unterticket zum Erkunden** (`gemeinsam.md`, Begriffe) nimmt
in dieser Session die Rolle des Einsatz-Tickets ein: Einsatzauftrag und Antwort stehen an ihm. Es wird nie eine Spec; passt es nicht
in einen kleinen Einsatz, ist das eine Menschenfrage.

Fertig, wenn es ein Einsatz-Ticket gibt und feststeht, ob Triage nötig ist.

## 2. Triage (nur rohes Ticket)

1. **Schon gebaut?** Im Code nach dem verlangten Verhalten suchen, nach dem Fachbegriff, nicht nach
   dem Wortlaut. Nennen, wo gesucht wurde.
2. **Stimmt die Behauptung?** Einen Fehler nach den gemeldeten Schritten nachstellen. Ergebnis:
   bestätigt (mit Codepfad), nicht bestätigt, oder zu wenig Angaben.
3. **Einordnen:** Kategorie (`bug` / `enhancement`) und Zustand.
   - Umsetzbar: hier weiter mit Schritt 3. Das Ticket behält `needs-triage`, bis Schritt 7 bzw. 8
     es zur Spec bzw. zum Umsetzungs-Ticket macht.
   - `needs-info`, `wontfix`, `ready-for-human`: Menschenfrage. Nach der Antwort Label und
     Kommentar setzen (Triage-Regeln des Repos), dann **Meldung** `FEUER AUS` und Ende. Bei einem
     Einsatz-Ticket mit „Fasst zusammen:“ fällt nur das triagierte Ticket aus dem Einsatz: seinen
     Eintrag in der Zeile „Fasst zusammen:“ streichen und an ihm kommentieren „Nicht mehr in
     <Einsatz-TICKET> (<Zeitpunkt>)“. Die Erkundung läuft mit den übrigen weiter. Bleibt keins: das
     Einsatz-Ticket mit Kommentar auf `Canceled`, dann `FEUER AUS` und Ende.

Fertig, wenn beide Prüfungen ein Ergebnis haben und der Zustand feststeht.

## 3. Entscheidungen sammeln

**Stand prüfen,** auch bei einem Ticket, das schon triagiert ist oder aus einer anderen Erkundung
stammt: Ein Subagent prüft jede Aussage von Ticket, Spec und Kommentaren über den heutigen Code
(„gibt es schon“, „fehlt noch“, „baut auf … auf“, Namen von Dateien, Tabellen, Endpunkten) gegen
den Default-Branch (`git fetch`, dann `origin/<Default-Branch>`) und nennt je Aussage stimmt oder
stimmt nicht, mit Datei und Zeile. Was nicht stimmt, ändert den Baum und steht im Einsatzauftrag
unter Rahmen (Schritt 5) als „Stand:“ mit dem Beleg.

Das Skill-Werkzeug zweimal aufrufen: `mattpocock-skills:grilling` und
`mattpocock-skills:domain-modeling`. Aus `grilling` gilt der Entscheidungsbaum, nicht das Fragen in
Runden:

- Fakten klärt ein Subagent.
- Umkehrbar-Technisches kommt nach **Angenommen** (`gemeinsam.md`) in die Liste.
- Jede Menschenfrage wird eine **Einzelfrage** (unten) oder eine nummerierte Frage im
  Einsatzauftrag. Hängt eine an der Antwort einer nummerierten, wartet sie auf die nächste Fassung.

**Einzelfrage:** eine Menschenfrage, die allein und außerhalb des Einsatzauftrags kommt, in der
Regel vor ihm, damit der Mensch sie für sich entscheiden kann, bevor der Rest auf ihr aufbaut.

- **Welche:** jede **Grundsatzfrage**, also eine, deren Antwort den Umfang des Einsatzes ändert
  (Zielbild, Aufteilung) oder an der andere Menschenfragen hängen. Höchstens zwei je Einsatz; bei
  mehr die zwei, an denen am meisten hängt, die übrigen stehen im Einsatzauftrag. Die Frage nach
  dem Zielbild (Schritt 5) ist keine Grundsatzfrage und bleibt im Einsatzauftrag. Fragen der
  Triage (Schritt 2) bleiben, wie sie sind, und zählen nicht mit.
- **Einzeln gewünscht:** Steht am Einsatz-Ticket der Kommentar „Einzeln gewünscht …“, kommt jede
  Menschenfrage als Einzelfrage, ohne Obergrenze, zuerst das Zielbild, sofern es nach Schritt 5
  eine Frage ist, dann die, an denen andere hängen; nur Fragen der Triage nicht. Die Kommentare des
  Einsatz-Tickets vor jeder Menschenfrage und vor jeder Fassung des Einsatzauftrags darauf lesen.
  Unter einer Leitstelle schreibt sie den Kommentar; sagt der Mensch hier `einzeln`, schreibst du
  „Einzeln gewünscht (<Zeitpunkt>)“ selbst. Nennt `lokal.md` (Abschnitt „Leitstelle“) „Einzeln ab:
  <n>“ und hätte die nächste Fassung des Einsatzauftrags mindestens <n> nummerierte Menschenfragen,
  schreibst du vorher „Einzeln gewünscht (<Zeitpunkt>): ab <n> Fragen“ und stellst sie einzeln.
- **Frage:** Kommentar „Einzelfrage <k> (<Zeitpunkt>)“ am Einsatz-Ticket, <k> ab 1 durch den
  Einsatz. Trägt das Ticket schon Einzelfragen (frischer Kontext): Beantwortete gelten, eine
  wartende wird nur noch einmal gemeldet, und <k> zählt weiter. Darunter die Frage in der Form einer Menschenfrage des Einsatzauftrags (Schritt 5,
  Punkt 1), aber ohne Nummer: `❓ **<Titel>**`, ➡️ a) mit der Empfehlung, weitere Optionen, Zeile
  „Jev: …“. Dann **Meldung** `SPRECHWUNSCH` mit der Frage und warten. Es wartet immer nur eine;
  die nächste kommt nach der Antwort, denn die kann sie ändern oder erübrigen.
- **Antwort:** Kommentar „Antwort auf Einzelfrage <k> (<Zeitpunkt>): <Wortlaut>“. `ja` nimmt a,
  ein Buchstabe wählt, `a+b` verbindet wie in Schritt 6; eigener Text gilt, wie er dasteht.
  Entscheidet eine Nachricht der Leitstelle nichts (Gegenfrage, „weiß nicht“): ein neuer
  Kommentar „Einzelfrage <k> (<Zeitpunkt>)“ mit demselben <k>, darin zuerst die Erwiderung, dann
  die Frage noch einmal. Die Leitstelle zeigt dem Menschen diesen Kommentar, nicht deine Meldung.
  Nennt ihre Nachricht einen älteren Stand der Frage als deinen jüngsten Kommentar, und hieße `ja`
  oder der Buchstabe dort etwas anderes: nicht werten, sondern ebenso neu stellen, mit dem
  Hinweis, dass sich die Frage geändert hat.
- **Gespräch:** Schreibt der Mensch hier, während eine Einzelfrage wartet, redet er mit dir über
  sie (unter einer Leitstelle öffnet `reden <TICKET>` dafür diese Session). Dasselbe gilt unter
  einer Leitstelle, während ein Einsatzauftrag wartet, mit dessen Antwortformen (Schritt 6); wo
  unten ein neuer Kommentar „Einzelfrage <k>“ steht, ist es dort Schritt 6.1 mit dem Wortlaut und
  eine Fassung `v<n+1>` mit dem Stand des Gesprächs. Auf das eingehen, was
  er fragt oder einwendet; Fakten klärt ein Subagent. Entschieden ist erst, wenn er ausdrücklich
  wählt: `ja`, ein Buchstabe, oder ein Satz, der eine Option oder eine eigene Antwort festlegt. Im
  Zweifel („b, aber was kostet das?“) erst antworten, dann fragen: „Soll ich das als Antwort
  nehmen: <Antwort>?“ Der Zug endet dann mit dieser Rückfrage statt mit der Einzelfrage, und sein
  `ja` bestätigt die genannte Antwort.
  - Solange nichts entschieden ist, endet jeder Zug sonst mit der Frage in ihrem jüngsten Stand,
    als Text und ohne Frage-Karte. Nach einem Zug, den der Mensch hier ausgelöst hat, und nach
    einem Subagent-Ergebnis daraus geht nichts an die Leitstelle (Ausnahme von **Senden**,
    `gemeinsam.md`). Ändert das Gespräch Optionen oder Empfehlung, steht die Frage als neuer
    Kommentar „Einzelfrage <k> (<Zeitpunkt>)“ am Ticket, damit die Leitstelle denselben Stand
    zeigt.
  - Ist entschieden: **Antwort** (oben), mit der gewählten Antwort ausgeschrieben, nicht nur dem
    Buchstaben. Die Meldung des Zuges, der danach mit einem Ergebnis oder der nächsten Frage
    endet, geht nach **Senden** an die Leitstelle, wie bei jeder Antwort, die hier ankommt.
  - Kommt währenddessen eine Antwort über die Leitstelle, gilt sie. Nur ein `ja` von dort bei
    offener Rückfrage ist doppeldeutig: nicht werten, die Frage neu stellen (**Antwort**).
- **Danach:** den Baum mit der Antwort neu durchgehen. Der Einsatzauftrag nennt jede beantwortete
  Einzelfrage unter „Entschieden“ (Schritt 5).

Fertig, wenn jede Entscheidung im Baum in der Liste steht, eine beantwortete Einzelfrage oder eine
nummerierte Menschenfrage ist.

## 4. Größe

- **Klein:** eine Session, ein PR, und weder Schema noch Daten, Lastenheft, Kunde oder Kosten.
- **Groß:** alles andere.

Ein Unterticket zum Erkunden wird nicht weiter geteilt: Es läuft wie klein, wartet nach dem
Einsatzauftrag aber auf die Antwort wie groß, wenn es Schema, Daten, Lastenheft, Kunde oder Kosten
berührt.

## 5. Einsatzauftrag

Eine Seite in der Form aus **Nachrichten an den Menschen** (`gemeinsam.md`), kurz genug zum
Überfliegen. Unter der Kopfzeile `Einsatzauftrag v<n>` steht ➡️ `ja` oder Antworten zu den Nummern,
dann in dieser Folge:

1. **Menschenfragen,** nummeriert, je `❓ **<Nr> – <Titel>**` mit der Frage, darunter ➡️ die
   Empfehlung als Option a (`➡️ a) …`); `ja` nimmt sie an. Darunter je ein Listenpunkt für jeden
   weiteren Weg, der ernsthaft in Frage kommt: `- b) …`, dann `- c) …` und `- d) …`, mindestens b,
   höchstens d. Der Mensch wählt mit Nummer und Buchstabe (`2 b`) oder antwortet mit eigenem Text.
   Optionen, die sich in jeder Auswahl zusammen umsetzen lassen, tragen am Ende „(kombinierbar)“
   (`- b) E-Mail (kombinierbar)`), mindestens zwei je Frage oder keine; der Mensch verbindet sie
   mit `+` (`2 a+b`). Empfiehlt die Erkundung selbst eine Kombination, steht sie ausgeschrieben als
   Option a, und keine Option dieser Frage trägt die Kennzeichnung.
   Das Zielbild ist immer die erste, außer der Alarm nennt das sichtbare Ergebnis schon oder eine
   Einzelfrage hat es entschieden; dann steht in Punkt 2 die entschiedene Fassung. Als Frage trägt
   es seine beiden Fassungen (Punkt 2) unter sich; a ist die eigene Fassung.
   Unter den Fragen steht „Entschieden:“ mit je einer Zeile für jede beantwortete Einzelfrage
   (Schritt 3): Titel, Antwort, Zeitpunkt. Sie tragen keine Nummer und werden nicht noch einmal
   gefragt. Beispiel einer Frage:

   ```markdown
   ❓ **2 – Reihenfolge:** Wie ist die Liste sortiert?
   ➡️ a) nach Datum, neueste zuerst
   - b) nach Name
   - c) nach Größe

   Jev: a 0.7 · b 0.2 · c 0.1
   ```

   Gilt „Jev bei Menschenfragen“ in `lokal.md` (Abschnitt **Jev**) für dieses Repo: je Frage eine
   Zeile mit Jevs Zahlen darunter. Sie gilt bei „an“ für jedes Repo, bei „an für owner/repo, …“ nur
   für die genannten; vor dem ersten Aufruf das Repo mit `gh repo view --json nameWithOwner --jq
   .nameWithOwner` gegen die Liste prüfen. Aufruf mit Heredoc in einfachen Anführungszeichen,
   damit die Shell nichts ersetzt; der Zustand ist die eigene Fassung des Zielbilds und der
   Fragetext, ohne Kundennamen und ohne Lastenheft-Text:

   ```bash
   bash ~/.claude/leitstelle/skills/leitstelle/jev.sh frage choice <<'EOF'
   Frage: <Frage in einer Zeile>
   Option a: <Empfehlung>
   Option b: <Option b>
   ---
   <Zustand>
   EOF
   ```

   Je weitere Option eine Zeile `Option c: …` bzw. `Option d: …`. Zeile: „Jev: a <p> · b <q>“, je
   Option der Frage ein Wert (aus `probabilities`); bei einer Frage mit kombinierbaren Optionen
   endet sie auf „(einzeln bewertet)“, denn Jev bewertet jede Option für sich und keine Kombination.
   Ohne Antwort heißt die Zeile „Jev: nicht erreicht“ (Ausgang 4 oder 8) bzw. „Jev: nicht gesendet
   (<Grund>)“ (Ausgang 2 oder 3). Die Zeilen `Frage:`, `Option`, `---` und
   `EOF` beginnen in der ersten Spalte. Jev ändert weder Frage noch Empfehlung (`gemeinsam.md`,
   **Umgebung und Jev**).
2. **Zielbild,** sofern keine Frage es trägt: der Text des Alarms bzw. Tickets wörtlich, daneben die
   eigene Fassung als sichtbares Ergebnis aus Sicht des Nutzers. Was darüber hinausgeht, ist als
   **Umfangserweiterung** markiert.
3. **Abnahmekriterien** in zwei Klassen:
   - **bis zum PR prüfbar:** je Kriterium ein Prüfbefehl des Repos für den **Ausschnitt**
     (`gemeinsam.md`, Prüfen), ein Test oder die CI. Nur diese zählen für den Merge.
   - **erst nach dem Deploy prüfbar:** Adresse und Klickpfad. Sie kommen in die Abnahme.
4. **Rahmen:** Nicht-Umfang; Abdeckung des Lastenhefts, wenn das Repo eines kennt; Leitlinien nur als
   Verweis.
5. **Anhang:** Testpunkte (die Seams, vorhandene vor neuen, so hoch wie möglich), Aufteilung (nur
   groß: nummerierte Tickets mit Titel, „Blockiert von“, Zeile „Berührt:“ und was das Ticket von
   Ende zu Ende liefert; Schnittregeln in `~/.claude/leitstelle/skills/erkundung/vorlagen.md`;
   klein: nur die Zeile „Berührt:“), die Liste Angenommen.
   Der Anhang steht eingeklappt (`+++ Anhang` … `+++`), damit die Punkte 1–4 auf eine
   Bildschirmseite passen.

Als Kommentar `Einsatzauftrag v<n>` an das Einsatz-Ticket schreiben, mit Rollen statt Kundennamen
(„Pilotkunde“), auch im zitierten Alarm. Diese Fassung ist der Maßstab der Abnahme.

- **Groß:** immer warten. **Meldung** `SPRECHWUNSCH` mit Link zum Kommentar und der Zahl der
  Menschenfragen.
- **Klein:** warten nur, wenn Menschenfragen offen sind, wenn dies die erste Fassung nach einer
  Einzelfrage ist oder Schritt 6 es verlangt. Sonst Kommentar „Antwort auf
  Einsatzauftrag v<n> (<Zeitpunkt>): keine Menschenfragen, ohne Halt weiter“, den Einsatzauftrag in
  der Meldung nennen und weiter mit Schritt 8.

## 6. Antwort

1. Die Antwort als Kommentar ans Einsatz-Ticket: „Antwort auf Einsatzauftrag v<n> (<Zeitpunkt>):
   <Wortlaut>“, mit <n> der jüngsten Fassung am Ticket. Nennt die Nachricht eine ältere (die
   Antwort war unterwegs, als die neue entstand), beantwortet sie nur die noch offenen Fragen, die
   schon dort standen. Hat die jüngste gegenüber der genannten Zielbild, Abnahmekriterien oder
   Aufteilung geändert, folgt danach in jedem Fall Fassung `v<n+1>` und wartet, auch klein.
2. „ja“ nimmt jede Empfehlung an, ein Buchstabe zu einer Nummer (`2 b`) wählt diese Option,
   `2 a+b` alle genannten, sofern jede „(kombinierbar)“ trägt. Verbindet die Antwort Optionen
   ohne diese Kennzeichnung und sagt nicht, wie sie zusammen gemeint sind, ist das eine neue
   Menschenfrage: nicht raten.
   Abweichende Antworten übernehmen. Lautet die Antwort `einzeln`: „Einzeln gewünscht
   (<Zeitpunkt>)“ ans Einsatz-Ticket, sofern es fehlt; jede offene Frage dieser Fassung kommt als
   Einzelfrage (Schritt 3), danach Fassung `v<n+1>` ohne offene Frage.
   Nennt die Antwort nur einen Teil der Nummern, sind nur diese beantwortet; die übrigen bleiben
   offen und gelten nicht als angenommen, außer ein „ja“ ohne Nummer steht dabei
   (`1 b, sonst ja`): Es gilt für jede Nummer, die die Antwort nicht nennt.
   Ändern die Antworten Zielbild, Abnahmekriterien oder Aufteilung, werfen sie neue Menschenfragen
   auf oder bleibt eine Frage offen: Fassung `v<n+1>` mit dem Beantworteten eingearbeitet und nur
   noch den offenen Fragen, die ihre Nummer behalten; eine neue Frage bekommt die nächste Nummer,
   die noch keine Fassung vergeben hat. Steht „Einzeln gewünscht …“ am Ticket, kommt stattdessen
   jede Frage, die offen bleibt oder neu entsteht, als Einzelfrage (Schritt 3), und `v<n+1>` folgt
   danach ohne offene Frage. Zurück zu Schritt 5.

Fertig, wenn die Antwort am Ticket steht und keine Menschenfrage mehr offen ist. Soll sich danach
Zielbild, ein Abnahmekriterium oder der Umfang ändern: neue Fassung und **Meldung** `SPRECHWUNSCH`.

## 7. Veröffentlichen (groß)

1. Das Einsatz-Ticket wird zur Spec: ursprünglichen Wortlaut in einen Kommentar retten, die
   Beschreibung nach der Vorlage in `vorlagen.md` ersetzen; eine Zeile „Fasst zusammen: …“ bleibt
   ihre erste Zeile (mit Zielbild, beiden Klassen der
   Abnahmekriterien, „Angenommen“ und allem, was die Repo-Regeln für eine Spec zusätzlich
   verlangen). Die Labels bleiben bis Punkt 4.
2. Nur wenn die Repo-Regeln eine unabhängige Vorprüfung des Briefs verlangen: Vor dem Anlegen der
   Tickets prüft ein frischer Subagent Spec und geplante Tickets gegen den aktuellen Default-Branch
   (`git fetch`, dann `origin/<Default-Branch>`): die tatsächlichen Schreiber und Leser der
   berührten Daten, Schnittstellen und heutigen Tore, und was die Repo-Regeln sonst für die
   Vorprüfung nennen. Den Zug mit **Meldung** `LAGEMELDUNG` beenden; sein Ergebnis weckt die
   Session. Befunde kommen in die Spec. Ändern sie Zielbild, Abnahmekriterien oder Aufteilung: neue
   Fassung, zurück zu Schritt 5.
3. Tickets als Untertickets der Spec anlegen, Blocker zuerst, Blocker als native Relation. Sieht
   die Spec Tickets aus der Umsetzung vor: das Sammel-Ticket dazu (`vorlagen.md`, Schnittregeln).
   Die Tickets aus „Fasst zusammen:“ (Schritt 1) werden selbst Untertickets, statt neue anzulegen.
   Zuerst die Tickets anlegen, die die Aufteilung zusätzlich braucht. Dann je zusammengefasstem
   Ticket in dieser Folge: ursprünglichen Wortlaut in einen Kommentar retten, Beschreibung nach der
   Ticket-Vorlage, Blocker, `needs-triage` entfernen und `ready-for-agent` hinzufügen (Labels
   einzeln), zuletzt Parent auf die Spec. Erst mit dem Parent kann die Leitstelle es starten.
   Sagt `lokal.md` (Abschnitt „Leitstelle“) „Untertickets: erkunden“, trägt jedes Unterticket
   stattdessen `needs-triage` und nicht `ready-for-agent`: Vor seinem Trupp kommt seine eigene
   Erkundung (`gemeinsam.md`, **Unterticket zum Erkunden**). Die Aufteilung muss dann nicht jede
   Einzelheit entscheiden; was nur ein Ticket betrifft, fragt dessen Erkundung.
4. Erst wenn die Untertickets stehen, an der Spec `needs-triage` entfernen und `ready-for-agent`
   hinzufügen (Labels einzeln). Vorher sähe die Leitstelle sie als freies Ticket ohne Untertickets.
5. Haben Glossar oder ADRs sich geändert: eigener Docs-Branch nach der Branch-Regel des Repos, PR
   gegen den Default-Branch, in der Spec verlinkt.

Fertig, wenn die Spec `ready-for-agent` trägt und jedes Ticket Parent, Assignee, `ready-for-agent`
(bzw. `needs-triage` bei „Untertickets: erkunden“), seine Blocker, die Zeile „Berührt:“ und Abnahmekriterien als Prüfungen mit sichtbarer Ausgabe hat.
Dann **Meldung** `FEUER AUS` mit Spec-Kennung, der Liste der Tickets und, falls vorhanden, dem
Docs-PR.

## 8. Umsetzen (klein)

Das Einsatz-Ticket wird das Umsetzungs-Ticket: Zielbild, Zeile „Berührt:“, Abschnitt „Angenommen“
und Abnahmekriterien ergänzen (Ticket-Vorlage in `vorlagen.md`), `needs-triage` entfernen und
`ready-for-agent` hinzufügen. Hält ein Blocker das Ticket noch auf (`leitstelle`, Begriffe,
**Frei**; etwa von der Leitstelle nach `später`): **Meldung** `FEUER AUS` „bereit, wartet auf
<Blocker>“ und Ende; den Trupp startet die Leitstelle, sobald das Ticket frei ist. Sonst in dieser
Session das Skill-Werkzeug mit `umsetzen` und der Ticket-Kennung aufrufen. Dessen Meldung beendet
die Session.
