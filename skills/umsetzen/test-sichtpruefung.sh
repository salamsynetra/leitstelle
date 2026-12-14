#!/usr/bin/env bash
# test-sichtpruefung.sh: prüft sichtpruefung.sh ohne Netz; jq für die Eingabe, git nur in einem
# Temp-Repo.
# Aufruf: bash test-sichtpruefung.sh   Exit 0, wenn alle Fälle stimmen, sonst 1.
set -u

hier=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
skript=$hier/sichtpruefung.sh
fehler=0

repo=$(mktemp -d)
trap 'rm -rf "$repo"' EXIT
cd "$repo" || exit 1
git init -q .
git -c user.name=t -c user.email=t@t commit -q --allow-empty -m eins
kopf=$(git rev-parse HEAD)
k=${kopf:0:7}

# Kommentare als Linear-Antwort, neueste zuerst wie list_comments: je Argument ein body, das erste
# ist das älteste.
linear() {
  local i=0 b
  for b in "$@"; do
    i=$((i + 1))
    jq -n --arg b "$b" --arg t "2026-12-14T10:0$i:00.000Z" '{body: $b, createdAt: $t}'
  done | jq -s '{comments: reverse, hasNextPage: false}'
}

fall() { # $1 Name, $2 Eingabe (JSON), $3 erwarteter Exit, $4 erwartete Ausgabe, Rest: Argumente
  local name=$1 eingabe=$2 exit_soll=$3 aus_soll=$4 aus rc
  shift 4
  aus=$(printf '%s' "$eingabe" | bash "$skript" "$@" 2>/dev/null)
  rc=$?
  if [[ $rc == "$exit_soll" && $aus == "$aus_soll" ]]; then
    echo "ok   $name"
  else
    echo "FEHL $name: Exit $rc, „$aus“ (erwartet Exit $exit_soll, „$aus_soll“)"
    fehler=1
  fi
}

rot1=$'Sichtprüfung 1/3 (abc1234): rot, Liste leer\n![Kriterium 1](bild)'
rot2='Sichtprüfung 2/3 (def5678): rot, Knopf fehlt'
rot3='Sichtprüfung 3/3 (def5678): rot, Knopf fehlt'
gruen=$'Sichtprüfung 2/3 (fed4321): grün\nVideo: …'
leer=$(linear)

echo "# Erste Runde"
fall "ohne Kommentare grün" "$leer" 0 "Sichtprüfung 1/3 ($k): grün" "$k" grün
fall "ohne Kommentare rot" "$leer" 1 "Sichtprüfung 1/3 ($k): rot, Liste leer" "$k" rot "Liste leer"
fall "fremde Kommentare zählen nicht" "$(linear 'Vorschau läuft (12:00): Port 3010' 'im Browser gesehen: Sichtprüfung offen')" \
  0 "Sichtprüfung 1/3 ($k): grün" "$k" grün

echo "# Weiterzählen, Reihenfolge nach createdAt"
fall "nach rot 1 kommt 2" "$(linear "$rot1")" 1 "Sichtprüfung 2/3 ($k): rot, Knopf fehlt" "$k" rot "Knopf fehlt"
fall "nach rot 2 grün in 3 (neueste zuerst geliefert)" "$(linear "$rot1" "$rot2")" 0 "Sichtprüfung 3/3 ($k): grün" "$k" grün
fall "rot in Runde 3 ist MAYDAY" "$(linear "$rot1" "$rot2")" 3 "Sichtprüfung 3/3 ($k): rot, immer noch" "$k" rot "immer noch"
fall "voller SHA geht auch" "$(linear "$rot1")" 0 "Sichtprüfung 2/3 ($kopf): grün" "$kopf" grün

echo "# Nach grün und nach MAYDAY"
fall "nach grün neue Serie" "$(linear "$rot1" "$gruen")" 1 "Sichtprüfung 1/3 ($k): rot, Nacharbeit kaputt" "$k" rot "Nacharbeit kaputt"
fall "nach drei roten keine Runde" "$(linear "$rot1" "$rot2" "$rot3")" 4 "" "$k" grün
fall "--neu nach MAYDAY" "$(linear "$rot1" "$rot2" "$rot3")" 0 "Sichtprüfung 1/3 ($k): grün" --neu "$k" grün
fall "Serie nach --neu zählt weiter" "$(linear "$rot3" 'Sichtprüfung 1/3 (ccc3333): rot, Server')" \
  1 "Sichtprüfung 2/3 ($k): rot, Server" "$k" rot Server

echo "# Formen der Eingabe"
fall "fette Kopfzeile" "$(linear '**Sichtprüfung 1/3 (abc1234): rot, x**')" 1 "Sichtprüfung 2/3 ($k): rot, y" "$k" rot y
fall "Kopfzeile als Überschrift" "$(linear '## Sichtprüfung 1/3 (abc1234): rot')" 1 "Sichtprüfung 2/3 ($k): rot, y" "$k" rot y
fall "gh issue view --json comments" '{"comments":[{"body":"Sichtprüfung 1/3 (abc1234): rot, x","createdAt":"2026-12-14T10:00:00Z"}]}' \
  1 "Sichtprüfung 2/3 ($k): rot, y" "$k" rot y
fall "zwei Seiten hintereinander" "$(linear "$rot1")$(linear)" 1 "Sichtprüfung 2/3 ($k): rot, y" "$k" rot y
fall "Array" '[{"body":"Sichtprüfung 2/3 (abc1234): grün","createdAt":"2"},{"body":"Sichtprüfung 1/3 (abc1234): rot, x","createdAt":"1"}]' \
  0 "Sichtprüfung 1/3 ($k): grün" "$k" grün
fall "Text statt JSON" "$rot1" 2 "" "$k" grün

echo "# Falscher Aufruf oder Arbeitsbaum"
fall "ohne Argumente" "$leer" 2 ""
fall "rot ohne Grund" "$leer" 2 "" "$k" rot
fall "kein SHA" "$leer" 2 "" HEAD grün
fall "falsches Ergebnis" "$leer" 2 "" "$k" gelb
fall "SHA ist nicht HEAD" "$leer" 2 "" abc1234 grün
echo x >neu.txt
fall "Arbeitsbaum nicht sauber" "$leer" 2 "" "$k" grün

exit $fehler
