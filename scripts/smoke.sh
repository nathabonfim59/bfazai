#!/usr/bin/env bash
# Whether a packed bfazai starts on this machine at all: its version, its extension, the daemon and what that
# answers. It uses the user's own folders and windows, so only a machine that nobody uses.
# Usage: scripts/smoke.sh PROGRAM VERSION [cpu the program has to be for, on macOS]
set -uo pipefail
[ -n "${CI:-}" ] || { echo "only for a machine that nobody uses: set CI=1 if this is one"; exit 2; }
b=$1; bad=0; log=$(mktemp)
check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in: ${2:0:900}"; bad=1; fi; }
check "its version" "$("$b" --version 2>&1)" "bfazai $2"
[ -z "${3:-}" ] || check "its processor" "$(lipo -archs "$b")" "$3"
echo "-- doctor"; "$b" doctor 2>&1 | head -40
said=$("$b" browser install edge 2>&1); echo "$said"; check "it finds its extension" "${said/pick the extension folder/}" " and pick "
"$b" daemon >"$log" 2>&1 & d=$!
for _ in $(seq 20); do said=$("$b" ctl status 2>&1); [[ "$said" == *'"state"'* ]] && break; sleep 0.5; done
echo "${said:0:500}"; check "the daemon answers" "$said" '"state":"'
check "it knows its plugin" "$("$b" plugin list 2>&1)" "eminders"
sleep 2; check "and stays" "$(kill -0 $d 2>&1 && echo up)" up
kill $d 2>/dev/null; wait $d 2>/dev/null; echo "-- its log"; head -40 "$log"
exit $bad
