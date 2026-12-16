#!/usr/bin/env bash
# test-sammelstand.sh: prüft sammelstand.sh an einem Wegwerf-Repo mit lokalem origin, ohne Netz.
# Die PRs liegen dort als refs/pull/<n>/head wie bei GitHub.
# Aufruf: bash test-sammelstand.sh   Exit 0, wenn alle Fälle stimmen, sonst 1.
set -uo pipefail

hier=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
skript=$hier/sammelstand.sh
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
fehler=0
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t
export GIT_CONFIG_NOSYSTEM=1 HOME=$tmp

pruefe() { # name erwartet ist
  if [[ $2 == "$3" ]]; then
    echo "ok   $1"
  else
    echo "FEHL $1"
    printf '  erwartet: %s\n  ist:      %s\n' "$2" "$3"
    fehler=1
  fi
}

# origin mit main: db/0001_start.sql, app.txt
git init -q -b main "$tmp/arbeit"
cd "$tmp/arbeit" || exit 1
mkdir db
echo start >db/0001_start.sql
printf 'eins\nzwei\n' >app.txt
git add . && git commit -q -m start
git clone -q --bare "$tmp/arbeit" "$tmp/origin.git"
git remote add origin "$tmp/origin.git"

pr() { # nummer zweig: legt den Zweig ab main an, Änderung kommt per Funktion danach
  git switch -q -c "$2" main
}
schiebe() { # nummer
  git push -q origin "HEAD:refs/pull/$1/head"
  git switch -q main
}
# #1: neue Migration 0002_a, #2: neue Migration 0002_b (doppelt), #3: ändert app.txt Zeile 1,
# #4: ändert app.txt Zeile 1 anders (Konflikt mit #3), #5: neue Datei ohne Nummer
pr 1 a; echo a >db/0002_a.sql; git add . && git commit -q -m a; schiebe 1
pr 2 b; echo b >db/0002_b.sql; git add . && git commit -q -m b; schiebe 2
pr 3 c; printf 'EINS\nzwei\n' >app.txt; git commit -q -am c; schiebe 3
pr 4 d; printf 'one\nzwei\n' >app.txt; git commit -q -am d; schiebe 4
pr 5 e; echo e >neu.txt; git add . && git commit -q -m e; schiebe 5
# #6: neue Migration 0001_x, Nummer gibt es schon in main
pr 6 f; echo x >db/0001_x.sql; git add . && git commit -q -m f; schiebe 6

# 1. Alles passt: Köpfe, drin, Exit 0, Sammelstand enthält beide Änderungen.
aus=$(bash "$skript" "$tmp/stand" main 1 5)
rc=$?
pruefe "passt: Exit 0" "0" "$rc"
pruefe "passt: drin" $'drin #1\ndrin #5' "$(grep '^drin' <<<"$aus")"
pruefe "passt: Köpfe" "2" "$(grep -c '^kopf #' <<<"$aus")"
pruefe "passt: Dateien da" "ja" "$([[ -f $tmp/stand/db/0002_a.sql && -f $tmp/stand/neu.txt ]] && echo ja)"

# 2. Konflikt: #4 fehlt, die übrigen sind drin, Exit 1, Worktree ohne halben Merge.
aus=$(bash "$skript" "$tmp/stand" main 3 4 5)
rc=$?
pruefe "Konflikt: Exit 1" "1" "$rc"
pruefe "Konflikt: Zeile" "konflikt #4 app.txt" "$(grep '^konflikt' <<<"$aus")"
pruefe "Konflikt: übrige drin" $'drin #3\ndrin #5' "$(grep '^drin' <<<"$aus")"
pruefe "Konflikt: kein offener Merge" "sauber" "$(git -C "$tmp/stand" status --porcelain | grep -q . || echo sauber)"

# 3. Doppelte Nummer zwischen zwei PRs und gegen main.
aus=$(bash "$skript" "$tmp/stand" main 1 2 6)
rc=$?
pruefe "doppelt: Exit 1" "1" "$rc"
pruefe "doppelt: Zeilen" $'doppelt db 0001 #0 #6\ndoppelt db 0002 #1 #2' "$(grep '^doppelt' <<<"$aus")"

# 4. Nie gepusht: origin kennt nur main und die PR-Köpfe.
pruefe "nie gepusht" "1" "$(git -C "$tmp/origin.git" for-each-ref --format='%(refname)' | grep -vc '^refs/pull/')"

# 5. Falscher Aufruf: Exit 2.
bash "$skript" "$tmp/stand" main >/dev/null 2>&1
pruefe "falscher Aufruf" "2" "$?"

exit $fehler
