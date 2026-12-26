#!/usr/bin/env bash
# Looks closer at two things on a Mac that nobody uses: the process of the menu bar's icon and shortcuts,
# by itself, and what a command's stray processes do without a keeper. Usage: look.sh bin/bfazai pictures
set -uo pipefail
here=$(cd "$(dirname "$0")" && pwd); [ -n "${CI:-}" ] || exit 2
mkdir -p "$2"; pics=$(cd "$2" && pwd); work=$(mktemp -d); bash "$here/app.sh" "$1" "$work" >/dev/null 2>&1; b="$work/bfazai.app/Contents/MacOS/bfazai"
swiftc -O -o "$work/hand" "$here/hand.swift"; hand() { "$work/hand" "$@"; }
seen() { echo "-- $1"; hand allwindows | grep -i bfazai; echo "said: $(tr '\n' ' ' <"$work/said")"; screencapture -x "$pics/90-$1.png"; }
mkfifo "$work/in"; "$b" tray-room $$ <"$work/in" >"$work/said" 2>"$work/err" & r=$!
exec 7>"$work/in"; echo '{"tip":"bfazai: idle","warn":false,"talk":"ctrl+alt+shift+v","type":"ctrl+alt+shift+space","menu":[]}' >&7
sleep 4; seen start; sample $r 1 -mayDie 2>/dev/null | grep -A40 "Call graph" | grep "blood\|HIToolbox" | cut -c1-150 | head -14
lsappinfo info -app "$r" 2>/dev/null | head -12; lsappinfo find pid=$r
hand key 49 ctrl alt shift; sleep 1; seen shortcut; hand key 9 ctrl alt shift; sleep 1; seen talk
echo '{"tip":"bfazai: busy","warn":true,"talk":"ctrl+alt+shift+v","type":"ctrl+alt+shift+space","menu":[]}' >&7; sleep 2; seen changed; hand key 49 ctrl alt shift; sleep 1; seen shortcut2
open -a TextEdit; sleep 5; seen app; hand key 49 ctrl alt shift; sleep 1; seen shortcut3; hand key 49 cmd ctrl alt shift; sleep 1
cat "$work/err"; exec 7>&-; sleep 1; kill $r 2>/dev/null; pkill -x TextEdit
echo "-- strays"
if [ -x /usr/local/bin/setsid ]; then for i in 1 2 3; do
    /bin/sh -c '(env -i /usr/local/bin/setsid /bin/sh -c '"'"'(/usr/local/bin/setsid /bin/sh -c "echo inner \$\$; exec /bin/sleep 3" &) ; echo outer $$'"'"' &)
sleep 1; ps -Ao pid,ppid,pgid,stat,command | grep "sleep 3" | grep -v grep'; done; fi
