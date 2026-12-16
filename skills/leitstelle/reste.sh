#!/usr/bin/env bash
# reste.sh: findet Reste fremder Merges (SKILL.md, Schritt 4, Reste): gemergte PRs eines Kontos,
# deren Branch auf GitHub noch steht. Nur lesend (gh, jq). Läuft unter macOS /bin/bash 3.2.
#
# Aufruf: reste.sh <owner/repo> <konto>
#   <konto>  das Konto der Sessions (gh api user --jq .login)
#
# Ausgabe: je Rest eine Zeile „rest #<n> <branch> <mergedAt>“, älteste zuerst; ohne Rest nichts.
# Betrachtet die jüngsten 100 gemergten PRs des Kontos. PRs aus einem Fork zählen nicht (ihr Branch
# liegt nicht im Repo). Exit 0, 1 wenn eine Abfrage scheitert (Meldung auf stderr), 2 bei falschem
# Aufruf oder fehlendem gh/jq.
#
# RESTE_GH=<pfad> ersetzt gh (Tests).
set -uo pipefail

gh=${RESTE_GH:-gh}
if [[ $# -ne 2 ]]; then
  echo "Aufruf: reste.sh <owner/repo> <konto>" >&2
  exit 2
fi
command -v jq >/dev/null || { echo "jq fehlt" >&2; exit 2; }
command -v "$gh" >/dev/null || { echo "gh fehlt" >&2; exit 2; }
repo=$1
konto=$2

if ! prs=$("$gh" pr list -R "$repo" --state merged --author "$konto" --limit 100 \
  --json number,headRefName,mergedAt,isCrossRepository); then
  echo "reste.sh: gh pr list scheiterte" >&2
  exit 1
fi

status=0
while IFS=$'\t' read -r n branch merged; do
  [[ -n $n ]] || continue
  if ! refs=$("$gh" api "repos/$repo/git/matching-refs/heads/$branch"); then
    echo "reste.sh: Branch $branch von #$n nicht abgefragt" >&2
    status=1
    continue
  fi
  if jq -e --arg r "refs/heads/$branch" 'any(.[]; .ref == $r)' >/dev/null <<<"$refs"; then
    printf 'rest #%s %s %s\n' "$n" "$branch" "$merged"
  fi
done < <(jq -r '[.[] | select(.isCrossRepository | not)] | sort_by(.mergedAt) | .[]
  | [.number, .headRefName, .mergedAt] | @tsv' <<<"$prs")
exit $status
