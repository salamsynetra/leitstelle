# leitstelle

My personal way of working with [Claude Code](https://code.claude.com). One chat, the **Leitstelle**
(German for a fire service dispatch centre), hands work to other sessions, keeps a status board and merges
when I say so. I only answer the questions that are mine to answer.

It is built on [Matt Pocock's skills](https://github.com/mattpocock/skills) (grilling, TDD, code review, PR
text) instead of superpowers. What this repo adds is who starts the next step: a planning session per job, an
implementation session per ticket, and a retro at the end, all started for you.

The rules live in your own user folder (`~/.claude`), not in your repos. People who work in the same repos
do not notice them.

The rules and the cheat sheet are in German by default. English versions are next to them (`_en`); see
[Switch to English](#switch-to-english). The skills are German only, and so are their commands and status
words.

## What's inside

| File | Purpose |
| --- | --- |
| `skills/leitstelle/` | The dispatcher (`/leitstelle`). Needs the session tools of the Claude desktop app. Also holds the acceptance step (`abnahme.md`), its read-only signal script (`abnahme.sh`, needs `gh` and `jq`; `--offen` checks an open PR), `paket.sh` (which package a path belongs to and which packages a PR shares with its target branch, from the repo's workspace globs; used by `abnahme.sh` and merge condition 2), `abschnitt.awk` (reads a PR section), their tests (`bash test-abschnitt.sh`, `bash test-paket.sh`, `bash test-jev.sh`) and `jev.sh`, the optional second opinion (below). |
| `skills/erkundung/` | Planning: triage, fundamental questions one at a time, one job brief (Einsatzauftrag: goal, acceptance criteria, numbered questions), spec and tickets in one session. |
| `skills/umsetzen/` | Implementation: one ticket up to an open, green PR. Where the change has a UI, the session clicks through it in the running app with Playwright and puts screenshots and a video on the ticket (Sichtprüfung); `sichtpruefung.sh` counts its rounds (at most three), tested by `bash test-sichtpruefung.sh`. |
| `skills/nachbesprechung/` | Retro over all sessions of a finished spec. |
| `skills/leitstelle-einrichten/` | Setup helper (`/leitstelle-einrichten`): asks for your tracker, repos, starting values, hand-over repos, environment (local or SSH server, browser) and Jev, writes `lokal.md` and checks the setup. |
| `arbeitsweise.md` | The rules for the agent (German): the flow, branches, review, finishing work, and what replaces superpowers. |
| `spickzettel.md` | Cheat sheet for you (German): what to type when. |
| `arbeitsweise_en.md`, `spickzettel_en.md` | The same two files in English. |
| `lokal.beispiel.md` | Template for `lokal.md`: your issue tracker and which repo belongs to which project. |
| `lokal.md` | Your own details. Stays on your machine and is listed in `.gitignore`. |
| `einrichten.sh` | Sets up a machine. Safe to run more than once. |

The flow: `/leitstelle <spec, tickets or idea>` → answer the job brief in the Leitstelle → `merge <TICKET>`
→ accept the finished job (`abgenommen <TICKET>`) → pick from the retro's suggestions. Without the desktop
app you start the steps yourself: `erkundung`, then `umsetzen` per ticket, then the acceptance step, then,
for a spec, `nachbesprechung`.

Buttons and question cards need the Claude desktop app. There, every turn of the Leitstelle ends with
up to two reply buttons for the most urgent item, and a job brief's questions with fixed options show up
as question cards (in the Leitstelle on a turn you started, or after you click `Fragen <TICKET>`).
A single fundamental question comes with a `reden <TICKET>` button that opens the planning session
next to the Leitstelle, so you can discuss it before you choose. A
click sends exactly the word you would type and counts as your word, `merge` included. Elsewhere the same
words are typed, and the messages look the same.

Each rebuild of the flow gets a tag (`stand-<date>`) on the commit before it, so you can go back.

## Set up

You need Claude Code, `git` and `jq`. Run these in a terminal (macOS or Linux):

```bash
git clone https://github.com/zacdet/leitstelle.git ~/.claude/leitstelle
```

```bash
bash ~/.claude/leitstelle/einrichten.sh
```

The script uses only official Claude Code features:

- It installs the `mattpocock-skills` plugin for your user.
- In `~/.claude/settings.json`, it turns mattpocock on and superpowers off. The first run keeps a backup as
  `settings.json.vor-leitstelle`.
- It adds a SessionStart hook that runs `git pull --ff-only` in `~/.claude/leitstelle` at the start of every
  session. The hook is silent and never fails.
- It creates `lokal.md` from the template if it does not exist yet.
- It adds `@~/.claude/leitstelle/arbeitsweise.md` and `@~/.claude/leitstelle/lokal.md` to
  `~/.claude/CLAUDE.md`.
- It links every folder under `skills/` into `~/.claude/skills`, so Claude loads the skills in every
  project. A folder of your own with the same name is left alone.

Then, by hand:

1. Start a new Claude session and type `/leitstelle-einrichten`. It asks for your tracker (tickets through
   an MCP such as Linear, GitHub Issues, or local markdown), the project for each repo, your assignee and
   the Leitstelle's starting values, writes `~/.claude/leitstelle/lokal.md` and checks the setup. You can
   run it again at any time, or edit `lokal.md` by hand.
2. In the desktop app, open "+" → Plugins → Manage plugins and turn off superpowers. The app ships its own
   plugins, and a script cannot turn those off.
3. Check it: start a new session in a repo and type `/superpowers`. Nothing should come up. Then ask "Which
   tracker and project apply here?" The answer should come from `lokal.md`.

### Coming from work-like-matt

This repo used to be called `work-like-matt` and lived in `~/.claude/matt`. Move the folder and run the
script again. It replaces the old hook and the old import lines.

```bash
mv ~/.claude/matt ~/.claude/leitstelle
```

```bash
bash ~/.claude/leitstelle/einrichten.sh
```

GitHub forwards the old address, so an existing clone keeps updating. To point it at the new name:

```bash
git -C ~/.claude/leitstelle remote set-url origin https://github.com/zacdet/leitstelle.git
```

The tag `prod-2026-12-03` is the last state of the old flow, where you start every step yourself.

### Switch to English

If you don't work in German, switch to the English rules. In `~/.claude/CLAUDE.md`, change the line
`@~/.claude/leitstelle/arbeitsweise.md` to `@~/.claude/leitstelle/arbeitsweise_en.md`. Running
`einrichten.sh` again keeps your choice. Use `spickzettel_en.md` as your cheat sheet. The template
`lokal.beispiel.md` is in German; write your `lokal.md` in whichever language you like.

### Optional: running on a server

If Claude runs on a server you reach over SSH from the desktop app, say so in `lokal.md` (section
"Umgebung"). Sessions then know that `localhost` in your browser is your own computer, not the server.
To let them look at a deployed page (for example during acceptance), connect Chrome on your computer with
the "Claude in Chrome" extension. Sessions check for its tools themselves; without them, the page lists
the steps for you to try. Before looking after a merge, a session confirms the merge commit is live (a
GitHub deploy run, deployment or status, or a version endpoint named in the repo docs; with several
deploy targets, every one of them). Where nothing shows that, it notes "Deploy-Stand nicht prüfbar"
instead of reporting a failure: the acceptance page never waits and marks a step it could not look at
yet with the merge time, while the check after the merge (Nachweis) waits for the deploy, at most ten
minutes where nothing shows it. The Nachweis applies where the repo rules ask for a live check before
`Done`, and where a merge deploys with a deploy state that can be checked (there it only confirms the
deploy). If it stays open because the deploy cannot be checked or the session cannot check a step
itself (no login, no browser), fix the cause and type `nachweis <TICKET>`, or look yourself and type
`nachweis <TICKET> gesehen`.

### Optional: hand-over before the merge (Übergabe)

For repos where someone else merges or where a merge reaches customers, list them in `lokal.md`
(section "Leitstelle", line "Übergabe: owner/repo, …"). A repo switches to it by itself once a merge by
your account fails for lack of rights. In a repo where your account cannot push, the Leitstelle starts
nothing. Once every ticket of a job has a green PR, the Leitstelle shows a hand-over page; you try
the change (on the PR's preview deployment, or a dev server the Trupp starts on its own port from 3010
up; over SSH the page carries the ready `ssh -N -L` forward, using the optional "SSH-Host" line in
`lokal.md`) and answer `übergeben <TICKET>`. The
Leitstelle then comments the checked head commit on each PR and ticket. A later push makes the hand-over
stale, and the next page shows only what is new. Where others merge, the Leitstelle never merges; after
their merge or a review, type `weiter` and it picks up.

### Optional: Jev as a second opinion

[Jev](https://docs.typesafe.ai) (TypeSafe) is a decision model: it returns probabilities, no prose, and
knows nothing about your repo. `skills/leitstelle/jev.sh` asks it, and everything is off until you turn it on
in `lokal.md` (section "Jev"):

- **Jev bei Menschenfragen:** Jev's numbers under every question in a job brief, in every repo (`an`) or
  only in the repos you list (`an für owner/repo, …`). Jev never removes a question and never decides.
- **Merge mit Jev:** the Leitstelle merges a PR without your `merge` word, but only if all of these hold:
  the normal merge conditions are met, `abnahme.sh --offen` finds no signal and the PR is small, the repo's
  own rules do not tie merging to a human, the merge reaches no customers, and Jev's answer reaches your
  threshold. Jev is asked once per PR head, the merge is pinned to that head, and a PR that touches a
  guardrail, a gate, a dot file, a config or setup file, or anything outside source folders under
  `apps/<x>/` and `packages/<x>/`, or that renames a file, never qualifies. Each such merge leaves a comment on the
  ticket and shows up at acceptance. `stopp` in the Leitstelle pauses it, `Jev weiter` resumes it.

Put the key in `~/.config/leitstelle/jev.env` (mode 600) as `TYPESAFE_API_KEY=…`. Never put it in
`lokal.md`. `jev.sh` sends nothing without a block list in `~/.config/leitstelle/sperrliste` (one name per
line, e.g. your customers), and nothing that contains an entry from it, in any case and also as part of a
word. For a pull request it sends only the title and the file list. TypeSafe is a US
service; read its terms before you send it anything.

## Keep up to date

There is nothing to do. The hook pulls the latest rules and skills at the start of every session. They apply
from the next session on.

To update right away:

```bash
git -C ~/.claude/leitstelle pull --ff-only
```

If `einrichten.sh` changes or a skill is added, run it again. It only adds what is missing.

## Change the rules

Edit the files in `~/.claude/leitstelle`, run `bash pruefe.sh` (syntax, bash 3.2 constructs, all
tests, section references, fixed words in the cheat sheets, DE/EN twins, and an optional private-name
pattern from `pruefe-privat.txt` or `PRUEFE_PRIVAT`), then commit and push. Red is not committed. Your
other machines pick up the change at their next session start. Scripts must run on macOS `/bin/bash`
3.2 with BSD tools; `pruefe.sh` checks the known constructs, but nothing here runs a real bash 3.2.

## Undo

Delete the two `@~/.claude/leitstelle/…` lines from `~/.claude/CLAUDE.md`, remove the links to this folder
from `~/.claude/skills`, and copy the settings backup back to `~/.claude/settings.json`.

## Related

[claude-mods](https://github.com/zacdet/claude-mods): my Claude Code mods. A theme that changes color as the
context fills up, a status line above the prompt with branch, ticket, PR state and usage, and `schwer`,
which keeps a shared machine from being overloaded.
