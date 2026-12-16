#!/usr/bin/env bash
# sammelstand.sh: baut den Sammelstand (abnahme.md, Übergabe): ein Worktree mit dem Default-Branch
# und den Köpfen offener PRs, nur lokal, nie gepusht. Meldet, was zusammen nicht geht.
# Läuft unter macOS /bin/bash 3.2 mit BSD-Werkzeugen.
#
# Aufruf im Repo: sammelstand.sh <pfad> <default-branch> <PR-nummer>…
#   <pfad>  neuer Worktree; besteht er schon, wird er zuerst entfernt (git worktree remove --force)
#
# Ablauf: git fetch origin <default-branch> und pull/<n>/head je PR, Worktree am Stand
# origin/<default-branch> (losgelöst), dann je PR in der genannten Folge git merge --no-ff. Scheitert
# ein Merge, wird er abgebrochen, der PR fehlt im Sammelstand, die übrigen kommen dazu.
#
# Ausgabe, je Befund eine Zeile:
#   kopf #<n> <sha>                 der Kopf, der geholt wurde
#   drin #<n>                       im Sammelstand
#   konflikt #<n> <datei> …         Merge scheiterte; Dateien mit Konflikt
#   doppelt <ordner> <nummer> #<n> … gleiche Nummer vorn im Dateinamen (etwa Migrationen 0090_…),
#                                   in mehreren PRs neu oder in einem PR neu und im Default-Branch;
#                                   „#0“ steht für den Default-Branch
#   stand <sha>                     HEAD des Sammelstands
# Exit 0, wenn jeder PR drin ist und nichts doppelt ist; 1 bei Konflikt oder Doppel; 2 bei falschem
# Aufruf oder wenn fetch oder Worktree scheitern.
set -uo pipefail

if [[ $# -lt 3 ]]; then
  echo "Aufruf: sammelstand.sh <pfad> <default-branch> <PR-nummer>…" >&2
  exit 2
fi
pfad=$1
basis=$2
shift 2

git fetch -q origin "$basis" || { echo "sammelstand.sh: fetch $basis scheiterte" >&2; exit 2; }
for n in "$@"; do
  git fetch -q origin "+pull/$n/head:refs/sammelstand/$n" ||
    { echo "sammelstand.sh: fetch PR $n scheiterte" >&2; exit 2; }
  echo "kopf #$n $(git rev-parse "refs/sammelstand/$n")"
done

if [[ -e $pfad ]]; then
  git worktree remove --force "$pfad" 2>/dev/null || { echo "sammelstand.sh: $pfad belegt" >&2; exit 2; }
fi
git worktree add -q --detach "$pfad" "origin/$basis" || exit 2

status=0
for n in "$@"; do
  if git -C "$pfad" merge -q --no-ff --no-edit -m "Sammelstand #$n" "refs/sammelstand/$n" >/dev/null 2>&1; then
    echo "drin #$n"
  else
    dateien=$(git -C "$pfad" diff --name-only --diff-filter=U | paste -s -d ' ' -)
    git -C "$pfad" merge --abort 2>/dev/null
    echo "konflikt #$n ${dateien:-unbekannt}"
    status=1
  fi
done

# Neue Dateien mit Nummer vorn: <ordner>\t<nummer>\t<PR>; der Default-Branch als #0.
nummern=$(mktemp)
trap 'rm -f "$nummern"' EXIT
nummer_zeilen() { # $1 PR-Nummer; Dateinamen auf stdin
  awk -v pr="$1" '{
    n = split($0, teil, "/"); name = teil[n]; ordner = substr($0, 1, length($0) - length(name) - 1)
    if (match(name, /^[0-9]+[_-]/)) print ordner "\t" substr(name, 1, RLENGTH - 1) "\t" pr
  }'
}
for n in "$@"; do
  git diff --name-only --diff-filter=A "origin/$basis...refs/sammelstand/$n" | nummer_zeilen "$n" >>"$nummern"
done
cut -f1 "$nummern" | sort -u | while IFS= read -r ordner; do
  [[ -n $ordner ]] || continue
  git ls-tree --name-only "origin/$basis" "$ordner/" | nummer_zeilen 0
done >>"$nummern"
doppelt=$(sort -u "$nummern" | awk -F'\t' '{ k = $1 "\t" $2; z[k]++; prs[k] = prs[k] " #" $3 }
  END { for (k in z) if (z[k] > 1) { split(k, t, "\t"); print "doppelt " t[1] " " t[2] prs[k] } }' | sort)
if [[ -n $doppelt ]]; then
  echo "$doppelt"
  status=1
fi
echo "stand $(git -C "$pfad" rev-parse HEAD)"
exit $status
