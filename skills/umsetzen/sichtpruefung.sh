#!/usr/bin/env bash
# sichtpruefung.sh: zählt die Runden der Sichtprüfung vor dem PR (umsetzen) und schreibt die
# Kopfzeile ihres Ticket-Kommentars. Schreibt nichts außer auf stdout.
# Aufruf im Worktree: sichtpruefung.sh [--neu] <Kopf-SHA> grün|rot [<Grund>] <kommentare.json
#   stdin:  die Kommentare des Tickets als JSON, alle Seiten hintereinander: die Antwort von Linear
#           list_comments ({"comments": [...]}) oder von gh issue view --json comments, oder ein
#           Array. Jeder Kommentar hat body und createdAt; die Reihenfolge ist egal.
#   --neu:  beginnt wieder bei Runde 1, auch nach drei roten Runden (nur nach Antwort des Menschen
#           auf das MAYDAY).
# Eine Runde gilt für einen Commit: <Kopf-SHA> muss HEAD des aktuellen Ordners sein, und der
# Arbeitsbaum muss sauber sein (git status --porcelain leer).
# Ausgabe: die Kopfzeile „Sichtprüfung <n>/3 (<Kopf-SHA>): grün“ bzw. „…: rot, <Grund>“.
# Exit: 0 grün; 1 rot, nächste Runde frei; 3 rot in Runde 3, also MAYDAY; 4 keine Runde frei (drei
#       rote Runden stehen schon da), keine Ausgabe; 2 falscher Aufruf, Eingabe oder Arbeitsbaum.
# Runden: Zählt die jüngste Kopfzeile, auch fett oder als Überschrift. Eine Serie beginnt mit
# „Sichtprüfung 1/3 …“. Nach „grün“ oder ohne Kopfzeile beginnt die nächste Runde bei 1, nach „rot“
# in Runde n bei n+1. Derselbe Kopf darf mehrere Runden haben (etwa nach einer Reparatur der
# Umgebung).
# Test: bash test-sichtpruefung.sh
set -u

neu=false
if [[ ${1:-} == --neu ]]; then
  neu=true
  shift
fi
aufruf() {
  echo "Aufruf: $0 [--neu] <Kopf-SHA> grün|rot [<Grund>] <kommentare.json" >&2
  exit 2
}
[[ $# -ge 2 ]] || aufruf
sha=$1
ergebnis=$2
grund=${3:-}
[[ $sha =~ ^[0-9a-f]{7,40}$ ]] || { echo "Kopf-SHA ist kein Hex-Wert (7 bis 40 Zeichen): $sha" >&2; exit 2; }
case $ergebnis in
  grün) ;;
  rot) [[ -n $grund ]] || { echo "rot braucht einen Grund" >&2; exit 2; } ;;
  *) aufruf ;;
esac
command -v jq >/dev/null || { echo "jq fehlt" >&2; exit 2; }

kopf=$(git rev-parse HEAD 2>/dev/null) || { echo "kein Git-Ordner" >&2; exit 2; }
[[ $kopf == "$sha"* ]] || { echo "Kopf-SHA $sha ist nicht HEAD ($kopf): erst committen" >&2; exit 2; }
[[ -z $(git status --porcelain) ]] || { echo "Arbeitsbaum nicht sauber: erst committen" >&2; exit 2; }

texte=$(jq -rs '
  [ .[] | if type == "array" then .[] elif type == "object" and has("comments") then .comments[] else error("unbekannte Form") end ]
  | sort_by(.createdAt) | .[].body // empty') || { echo "Kommentare sind kein JSON in bekannter Form" >&2; exit 2; }

# Jüngste Kopfzeile: Runde und Ergebnis („<n> grün“ bzw. „<n> rot“), leer ohne Kopfzeile.
# shellcheck disable=SC2016
letzte=$(printf '%s\n' "$texte" | LC_ALL=C awk '
  { z = $0; sub(/^[ \t>#*_]*/, "", z) }
  z ~ /^Sichtprüfung [1-3]\/3 \([0-9a-f]+\)[*_]*: (grün|rot)/ {
    sub(/^Sichtprüfung /, "", z)
    n = substr(z, 1, 1); sub(/^[^:]*: /, "", z)
    l = n " " (z ~ /^grün/ ? "grün" : "rot")
  }
  END { print l }')

runde=1
if ! $neu && [[ -n $letzte ]]; then
  n=${letzte%% *}
  case ${letzte#* } in
    grün) runde=1 ;;
    rot)
      if [[ $n -ge 3 ]]; then
        echo "Keine Runde frei: drei rote Runden stehen am Ticket (MAYDAY; weiter nur mit --neu nach Antwort des Menschen)" >&2
        exit 4
      fi
      runde=$((n + 1))
      ;;
  esac
fi

if [[ $ergebnis == grün ]]; then
  echo "Sichtprüfung $runde/3 ($sha): grün"
  exit 0
fi
echo "Sichtprüfung $runde/3 ($sha): rot, $grund"
[[ $runde -ge 3 ]] && exit 3
exit 1
