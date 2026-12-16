#!/usr/bin/env bash
# test-reste.sh: prüft reste.sh ohne Netz; gh ist eine Attrappe mit festen Antworten (RESTE_GH).
# Aufruf: bash test-reste.sh   Exit 0, wenn alle Fälle stimmen, sonst 1.
set -uo pipefail

hier=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
skript=$hier/reste.sh
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
fehler=0

# Attrappe: je Zeile in $MOCK_ANTWORTEN „<Glob über alle Argumente><TAB><JSON>“, die erste passende
# gilt; keine passende Zeile: Fehler wie ein 404.
cat >"$tmp/gh" <<'ATTRAPPE'
#!/usr/bin/env bash
args="$*"
while IFS=$'\t' read -r muster json; do
  [[ -n $muster ]] || continue
  # shellcheck disable=SC2053
  if [[ $args == $muster ]]; then
    printf '%s\n' "$json"
    exit 0
  fi
done <"$MOCK_ANTWORTEN"
echo "gh-Attrappe: keine Antwort für: $args" >&2
exit 1
ATTRAPPE
chmod +x "$tmp/gh"
export RESTE_GH="$tmp/gh" MOCK_ANTWORTEN="$tmp/antworten"

pruefe() { # name erwartet ist
  if [[ $2 == "$3" ]]; then
    echo "ok   $1"
  else
    echo "FEHL $1"
    printf '  erwartet: %s\n  ist:      %s\n' "$2" "$3"
    fehler=1
  fi
}

R=beispiel/app
prs='[{"number":12,"headRefName":"feat/b","mergedAt":"2026-12-02T10:00:00Z","isCrossRepository":false},'
prs+='{"number":11,"headRefName":"feat/a","mergedAt":"2026-12-01T10:00:00Z","isCrossRepository":false},'
prs+='{"number":13,"headRefName":"feat/c","mergedAt":"2026-12-03T10:00:00Z","isCrossRepository":false},'
prs+='{"number":14,"headRefName":"fork-zweig","mergedAt":"2026-12-04T10:00:00Z","isCrossRepository":true}]'

# 1. Steht der Branch noch, ist er ein Rest; gelöschte und Präfix-Treffer zählen nicht; älteste zuerst.
printf '%s\t%s\n' \
  "pr list -R $R --state merged --author bot *" "$prs" \
  "api repos/$R/git/matching-refs/heads/feat/a" '[{"ref":"refs/heads/feat/a"}]' \
  "api repos/$R/git/matching-refs/heads/feat/b" '[]' \
  "api repos/$R/git/matching-refs/heads/feat/c" '[{"ref":"refs/heads/feat/c-weiter"}]' \
  >"$tmp/antworten"
ist=$(bash "$skript" "$R" bot)
rc=$?
pruefe "Rest, gelöscht, Präfix, Fork" "rest #11 feat/a 2026-12-01T10:00:00Z" "$ist"
pruefe "Fork wird nicht abgefragt: Exit 0" "0" "$rc"

# 2. Scheitert eine Branch-Abfrage: übrige Reste trotzdem, Exit 1.
printf '%s\t%s\n' \
  "pr list -R $R --state merged --author bot *" "$prs" \
  "api repos/$R/git/matching-refs/heads/feat/c" '[{"ref":"refs/heads/feat/c"}]' \
  >"$tmp/antworten"
ist=$(bash "$skript" "$R" bot 2>/dev/null)
rc=$?
pruefe "Abfrage scheitert: Rest bleibt" "rest #13 feat/c 2026-12-03T10:00:00Z" "$ist"
pruefe "Abfrage scheitert: Exit 1" "1" "$rc"

# 3. Ohne gemergte PRs: keine Ausgabe, Exit 0.
printf '%s\t%s\n' "pr list -R $R --state merged --author bot *" '[]' >"$tmp/antworten"
ist=$(bash "$skript" "$R" bot)
rc=$?
pruefe "keine PRs" "" "$ist"
pruefe "keine PRs: Exit 0" "0" "$rc"

# 4. Falscher Aufruf: Exit 2.
bash "$skript" "$R" >/dev/null 2>&1
pruefe "falscher Aufruf" "2" "$?"

exit $fehler
