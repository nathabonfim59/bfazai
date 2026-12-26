#!/usr/bin/env bash
# Looks closer at two processes on a Mac that nobody uses: that of the menu bar's icon and shortcuts,
# and the process that speaks. Usage: look.sh bin/bfazai pictures
set -uo pipefail; bad=0
here=$(cd "$(dirname "$0")" && pwd); [ -n "${CI:-}" ] || exit 2
mkdir -p "$2"; pics=$(cd "$2" && pwd); work=$(mktemp -d); bash "$here/app.sh" "$1" "$work" >/dev/null 2>&1; b="$work/bfazai.app/Contents/MacOS/bfazai"
swiftc -O -o "$work/hand" "$here/hand.swift"; hand() { "$work/hand" "$@"; }
seen() { echo "-- $1"; hand allwindows | grep -i bfazai; echo "said: $(tr '\n' ' ' <"$work/said")"; screencapture -x "$pics/90-$1.png"; }
mkfifo "$work/in"; "$b" tray-room $$ <"$work/in" >"$work/said" 2>"$work/err" & r=$!
exec 7>"$work/in"; echo '{"tip":"bfazai: idle","warn":false,"talk":"ctrl+alt+shift+v","type":"ctrl+alt+shift+space","menu":[]}' >&7
sleep 4; seen start
hand key 49 ctrl alt shift; sleep 1; seen shortcut; hand key 9 ctrl alt shift; sleep 1; seen talk
echo '{"tip":"bfazai: busy","warn":true,"talk":"ctrl+alt+shift+v","type":"ctrl+alt+shift+space","menu":[]}' >&7; sleep 2; seen changed; hand key 49 ctrl alt shift; sleep 1; seen shortcut2
cat "$work/err"; exec 7>&-; sleep 1; kill $r 2>/dev/null
# The system's voice, which has to fall silent while it speaks.
said=$(tr '\n' ' ' <"$work/said"); case "$said" in *type*down*type*) echo "ok   both shortcuts";; *) echo "FAIL shortcuts: $said"; bad=1;; esac
echo "-- voices"; "$b" voice list 2>&1 | head -20
mkfifo "$work/vin"; : >"$work/vsaid"; "$b" voice-room <"$work/vin" >"$work/vsaid" 2>&1 & v=$!; exec 8>"$work/vin"
v1=com.apple.voice.compact.en-US.Samantha
echo '{"op":"speak","id":1,"voice":"'$v1'","text":"One two.","speed":100,"volume":50}' >&8; sleep 6
echo '{"op":"speak","id":2,"voice":"'$v1'","text":"This is a long sentence that goes on and on, so that there is time to stop it before it is over, which takes a while.","speed":100,"volume":50}' >&8; sleep 2; echo '{"op":"stop","id":2}' >&8; sleep 1
said=$(tr '\n' ' ' <"$work/vsaid"); echo "$said"; exec 8>&-; sleep 1; kill $v 2>/dev/null
case "$said" in *ready*done*1*stopped*2*) echo "ok   the voice speaks to the end and falls silent";; *) echo "FAIL the voice: $said"; bad=1;; esac
# How often something escapes a command's keeper that does all it can: a session of its own, one of macOS'
# protected programs, whose mark can't be read, and a parent that ends at once. Counted, not judged; one
# whose parent stays for a moment must not escape.
mkfifo "$work/kin"
escapes() { # name, what the parent does after it started it
    local left=0 n=20 i
    for i in $(seq $n); do
        sleep 20 >"$work/kin" & local hold=$!
        BFAZAI_COMMAND="look$1$i" "$b" bfazai-keeper /bin/sh -c "(/usr/bin/perl -e 'use POSIX; setsid(); exec \"/bin/sleep\", \"7$i.5\"' & $2); sleep 0.3" 3<"$work/kin" 4>"$work/kept" >/dev/null 2>&1
        kill $hold; wait $hold 2>/dev/null
        [ $i = 1 ] && cat "$work/kept"
        if pkill -f "^/bin/sleep 7$i.5"; then left=$((left + 1)); fi
    done
    echo "escaped, $1: $left of $n"; count=$left
}
echo "-- keeper"; escapes gone-at-once :; escapes stays-a-moment "sleep 0.2"
[ "$count" = 0 ] && echo "ok   nothing escapes whose parent was seen" || { echo "FAIL $count escaped"; bad=1; }
exit $bad
