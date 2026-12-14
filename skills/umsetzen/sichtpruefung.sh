#!/usr/bin/env bash
# sichtpruefung.sh: zählt die Runden der Sichtprüfung vor dem PR (umsetzen) und schreibt die
# Kopfzeile ihres Ticket-Kommentars. Liest nur stdin, schreibt nichts.
# Aufruf: sichtpruefung.sh [--neu] <Kopf-SHA> grün|rot [<Grund>] <kommentare
#   stdin:  die Kommentare des Tickets als Text, älteste zuerst.
#   --neu:  beginnt wieder bei Runde 1, auch nach drei roten Runden (nur nach Antwort des Menschen
#           auf das MAYDAY).
# Ausgabe: die Kopfzeile „Sichtprüfung <n>/3 (<Kopf-SHA>): grün“ bzw. „…: rot, <Grund>“.
# Exit: 0 grün; 1 rot, nächste Runde frei; 3 rot in Runde 3, also MAYDAY; 4 keine Runde frei (drei
#       rote Runden stehen schon da), keine Ausgabe; 2 falscher Aufruf.
# Runden: Eine Serie beginnt mit der jüngsten Kopfzeile „Sichtprüfung 1/3 …“. Nach „grün“ oder ohne
# Kopfzeile beginnt die nächste Runde bei 1, nach „rot“ in Runde n bei n+1. Derselbe Kopf darf
# mehrere Runden haben (etwa nach einer Reparatur der Umgebung).
# Test: bash test-sichtpruefung.sh
set -u

neu=false
if [[ ${1:-} == --neu ]]; then
  neu=true
  shift
fi
aufruf() {
  echo "Aufruf: $0 [--neu] <Kopf-SHA> grün|rot [<Grund>] <kommentare" >&2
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

# Jüngste Kopfzeile: Runde und Ergebnis („<n> grün“ bzw. „<n> rot“), leer ohne Kopfzeile.
# shellcheck disable=SC2016
letzte=$(LC_ALL=C awk '
  /^[ \t]*Sichtprüfung [1-3]\/3 \([0-9a-f]+\): (grün|rot)/ {
    z = $0; sub(/^[ \t]*Sichtprüfung /, "", z)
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
