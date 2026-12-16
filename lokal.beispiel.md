# Lokale Angaben (Vorlage)

`einrichten.sh` kopiert diese Datei nach `lokal.md`, wenn es die noch nicht gibt. `lokal.md` bleibt auf
dem Rechner und kommt nicht ins Repo. Eines der Beispiele unten nehmen, anpassen, den Rest löschen.

Hat ein Repo eine eigene Einstellung (`docs/agents/issue-tracker.md`, z. B. aus
`/setup-matt-pocock-skills`), gilt die des Repos. Für eigene Repos ist das der einfachste Weg. `lokal.md`
ist für Repos, in die nichts davon soll.

## Beispiel 1: ein Tracker für alle Repos (Linear)

Linear, Team **ABC**, Ticket-Kennung `ABC-<n>` (Branch: `feat/abc-<n>-<kurz>`).
Zugriff über den Linear-MCP. Unterticket über `parentId`, Blocker über `blockedBy`, Labels über
`addLabels` / `removeLabels`.

- Assignee: <dein Name, oder „keiner“>

Projekt je Repo (Name des Repo-Ordners):

| Repo | Linear-Projekt |
| --- | --- |
| mein-repo | Mein Projekt |

Repo nicht in der Tabelle: vor dem ersten Ticket nach dem Projekt fragen.

## Beispiel 2: Tracker je Repo (GitHub oder lokal)

Tracker je Repo (Name des Repo-Ordners):

| Repo | Tracker |
| --- | --- |
| mein-projekt | GitHub Issues (`gh issue`), Kennung `#<n>`, Branch `feat/<n>-<kurz>` |
| notizen-app | Lokal: Markdown unter `.scratch/<feature>/` im Repo, Kennung `<feature>/<NN>`, Branch `feat/<feature>-<NN>` |

**GitHub:** Issues des Repos über `gh issue`. Unterticket über Sub-Issues, sonst `Part of #<n>` oben im
Text. Labels mit `--add-label` / `--remove-label`.

**Lokal:** Spec in `.scratch/<feature>/spec.md`, Tickets in `.scratch/<feature>/issues/<NN>-<slug>.md`
(ab `01` nummeriert, eine Datei je Ticket). Status als `Status:`-Zeile oben, Blocker als
`Blocked by: <NN>, <NN>`, Kommentare unten unter `## Comments`. Sollen die Tickets nicht mit ins Repo,
steht `.scratch/` in dessen `.gitignore`.

- Assignee: keiner.
- Repo nicht in der Tabelle: vor dem ersten Ticket fragen, welcher Tracker gilt.

## Leitstelle (optional, gilt mit jedem Tracker)

Startwerte für `/leitstelle`. Fehlt der Abschnitt oder eine Zeile, gilt der Wert unten, außer ihre
Klammer sagt, was ohne sie gilt. Im Chat
der Leitstelle lassen sich die Zahlen für die laufende Sitzung ändern (`Grenze 7`, `Schwelle 95 %`,
`Schwelle Woche 98 %`).

- Grenze: 5 (so viele Trupps laufen höchstens gleichzeitig; hängt am Rechner)
- Schwelle: 90 % (ab diesem Anteil des 5-Stunden-Limits startet kein Trupp mehr; hängt am Tarif)
- Schwelle Woche: 95 % (ab diesem Anteil des Wochenlimits über alle Modelle startet kein Trupp mehr;
  fehlt die Zeile, gilt „Schwelle“ auch für die Woche)
- Modell der Untersessions: claude-opus-5-5 (ausdrücklich eintragen; leer erbt jede Untersession das
  Modell, das beim Start gerade im Picker der Leitstelle steht)
- Übergabe: owner/kunden-app (Repos, in denen du offene PRs vor dem Merge prüfst und an den
  übergibst, der merged; hier, weil ein Merge Kunden erreicht: das Repo deployt per Release-Tag vom
  Default-Branch auf Produktion. Repos, in denen ein Merge des Kontos der Sessions an den Rechten
  scheiterte, gelten von selbst. Fehlt die Zeile: nur diese)
- Untertickets: erkunden (jedes Unterticket einer großen Erkundung bekommt vor seinem Trupp eine
  eigene Erkundung, mit Prüfung am heutigen Code und eigenem Einsatzauftrag. Fehlt die Zeile: Die
  Untertickets sind mit der Spec bereit für Trupps)
- Einzeln ab: 4 (hätte ein Einsatzauftrag so viele offene Menschenfragen, kommen sie stattdessen
  einzeln, als hätte der Mensch `einzeln` geschrieben. Fehlt die Zeile: einzeln nur auf Wunsch)

## Umgebung (optional)

Wo die Sessions laufen und was sie außerhalb des Terminals erreichen. Kurz halten: Diese Datei lädt
jede Session.

- Rechner: <z. B. „Linux-Server, per SSH aus der Desktop-App verbunden“ oder „dieser Laptop“>.
  Bei SSH: `localhost` im Browser ist der eigene PC, nicht der Server. Ein Dev-Server auf dem Server
  ist im Browser nur über eine Weiterleitung oder die Deploy-Adresse zu sehen.
- SSH-Host: <Alias aus deiner `~/.ssh/config`, z. B. `mein-server`> (nur bei SSH; damit trägt die
  Übergabe-Seite den fertigen Befehl für die Weiterleitung zur Vorschau)
- Browser: <„Claude in Chrome auf meinem PC, wenn ich ihn verbunden habe“ oder „keiner“>. Ob er
  gerade verbunden ist, prüft die Session selbst (`list_connected_browsers`).
- Computer-Use: <„nur nach Freigabe je App“ oder „nein“>.

## Jev (optional)

Jev (TypeSafe) als zweite Stimme. Fehlt der Abschnitt, gilt „aus“. Die Pfade sind fest: Schlüssel
als `TYPESAFE_API_KEY=…` in `~/.config/leitstelle/jev.env` (Rechte 600, nie hier), Sperrliste in
`~/.config/leitstelle/sperrliste` (ein Name je Zeile, etwa Kunden; ohne Liste sendet `jev.sh`
nichts). Mehr im README.

- Jev bei Menschenfragen: aus (an: Jevs Zahlen unter jeder Frage im Einsatzauftrag, in jedem Repo;
  „an für owner/mein-repo, owner/anderes-repo“: nur dort. Vorher die Kunden- und Mandantennamen
  dieser Repos in die Sperrliste)
- Merge mit Jev: aus (sonst je Repo Name und Mindestwert, z. B. „owner/mein-repo ab 0.9“)
