#!/usr/bin/env bash
# bfazai on a real Mac, from the outside. Never run it on a Mac somebody uses.
# Usage: scripts/mac.sh bin/bfazai [folder for pictures]
set -uo pipefail
b=$(cd "$(dirname "$1")" && pwd)/$(basename "$1"); pics=${2:-pics}; mkdir -p "$pics"
bad=0
check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; fi; }
log=$(mktemp)
check "it tells its version" "$("$b" --version 2>&1)" "bfazai"
"$b" daemon >"$log" 2>&1 & d=$!
trap 'kill $d 2>/dev/null' EXIT
sleep 2
check "the daemon stays" "$(kill -0 $d 2>&1 && echo up; cat "$log")" up
check "its socket is the user's alone" "$(ls -l "$HOME/Library/Application Support/bfazai/run/bfazai/bfazai.sock" 2>&1)" "srw-------"
check "it answers" "$("$b" ctl status 2>&1)" '"state"'
"$b" doctor 2>&1
cat "$log"
exit $bad
