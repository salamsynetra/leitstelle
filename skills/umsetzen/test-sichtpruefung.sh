#!/usr/bin/env bash
# test-sichtpruefung.sh: prüft sichtpruefung.sh ohne Netz.
# Aufruf: bash test-sichtpruefung.sh   Exit 0, wenn alle Fälle stimmen, sonst 1.
set -u

hier=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
skript=$hier/sichtpruefung.sh
fehler=0

fall() { # $1 Name, $2 Kommentare, $3 erwarteter Exit, $4 erwartete Ausgabe, Rest: Argumente
  local name=$1 kommentare=$2 exit_soll=$3 aus_soll=$4 aus rc
  shift 4
  aus=$(printf '%s' "$kommentare" | bash "$skript" "$@" 2>/dev/null)
  rc=$?
  if [[ $rc == "$exit_soll" && $aus == "$aus_soll" ]]; then
    echo "ok   $name"
  else
    echo "FEHL $name: Exit $rc, „$aus“ (erwartet Exit $exit_soll, „$aus_soll“)"
    fehler=1
  fi
}

rot1=$'Sichtprüfung 1/3 (abc1234): rot, Liste leer\n![Kriterium 1](bild)'
rot2=$'Sichtprüfung 2/3 (def5678): rot, Knopf fehlt'
rot3=$'Sichtprüfung 3/3 (def5678): rot, Knopf fehlt'
gruen=$'Sichtprüfung 2/3 (fed4321): grün\nVideo: …'

echo "# Erste Runde"
fall "ohne Kommentare grün" "" 0 "Sichtprüfung 1/3 (abc1234): grün" abc1234 grün
fall "ohne Kommentare rot" "" 1 "Sichtprüfung 1/3 (abc1234): rot, Liste leer" abc1234 rot "Liste leer"
fall "fremde Kommentare zählen nicht" $'Vorschau läuft (12:00): Port 3010\nim Browser gesehen: Sichtprüfung offen\nNachweis erbracht' \
  0 "Sichtprüfung 1/3 (abc1234): grün" abc1234 grün

echo "# Weiterzählen"
fall "nach rot 1 kommt 2" "$rot1" 1 "Sichtprüfung 2/3 (def5678): rot, Knopf fehlt" def5678 rot "Knopf fehlt"
fall "nach rot 2 grün in 3" "$rot1"$'\n'"$rot2" 0 "Sichtprüfung 3/3 (aaa1111): grün" aaa1111 grün
fall "rot in Runde 3 ist MAYDAY" "$rot1"$'\n'"$rot2" 3 "Sichtprüfung 3/3 (aaa1111): rot, immer noch" aaa1111 rot "immer noch"
fall "derselbe Kopf darf wiederkommen" "$rot1" 0 "Sichtprüfung 2/3 (abc1234): grün" abc1234 grün

echo "# Nach grün und nach MAYDAY"
fall "nach grün neue Serie" "$rot1"$'\n'"$gruen" 1 "Sichtprüfung 1/3 (bbb2222): rot, Nacharbeit kaputt" bbb2222 rot "Nacharbeit kaputt"
fall "nach drei roten keine Runde" "$rot1"$'\n'"$rot2"$'\n'"$rot3" 4 "" def5678 grün
fall "--neu nach MAYDAY" "$rot1"$'\n'"$rot2"$'\n'"$rot3" 0 "Sichtprüfung 1/3 (ccc3333): grün" --neu ccc3333 grün
fall "Serie nach --neu zählt weiter" "$rot3"$'\n'"Sichtprüfung 1/3 (ccc3333): rot, Server" \
  1 "Sichtprüfung 2/3 (ccc3333): rot, Server" ccc3333 rot Server
fall "eingerückte Kopfzeile zählt" "  $rot1" 1 "Sichtprüfung 2/3 (abc1234): rot, x" abc1234 rot x

echo "# Falscher Aufruf"
fall "ohne Argumente" "" 2 ""
fall "rot ohne Grund" "" 2 "" abc1234 rot
fall "kein SHA" "" 2 "" HEAD grün
fall "falsches Ergebnis" "" 2 "" abc1234 gelb

exit $fehler
