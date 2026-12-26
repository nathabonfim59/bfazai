#!/usr/bin/env bash
# bfazai on a real Mac, from the outside: its app, windows, tools, plugins, pages and what it does when a
# person takes over. It uses the mouse, the keyboard and the user's own folders: never run it on a Mac
# that somebody uses.
# Usage: scripts/macos/check.sh bin/bfazai [folder for pictures] [app|tools|pages|all]
# The three groups are independent of each other, so that three Macs can do them at once.
set -uo pipefail
here=$(cd "$(dirname "$0")" && pwd); group=${3:-all}; mkdir -p "${2:-pics}"; pics=$(cd "${2:-pics}" && pwd)
[ -n "${CI:-}" ] || { echo "only for a Mac that nobody uses: set CI=1 if this is one"; exit 2; }
bad=0; work=$(mktemp -d); cfg="$HOME/Library/Application Support/bfazai"; d=0; ws=0
want() { [ "$group" = all ] || [ "$group" = "$1" ]; }
part() { echo; echo "::group::$1"; }
fin() { echo "::endgroup::"; }
check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in: ${2:0:1500}"; bad=1; fi; }
shot() { screencapture -x "$pics/$1.png"; echo "picture $1"; }
swiftc -O -o "$work/hand" "$here/hand.swift" 2>&1 | grep error:
hand() { "$work/hand" "$@"; }
up() { "$b" daemon >"$work/daemon.log" 2>&1 & d=$!; sleep 3; }
down() { kill $d 2>/dev/null; wait $d 2>/dev/null; sleep 1; cat "$work/daemon.log"; }
st() { "$b" ctl status 2>&1; }
until_state() { local i; for ((i = 0; i < ${2:-20} * 5; i++)); do [[ "$(st)" == *"\"state\":\"$1\""* ]] && return 0; sleep 0.2; done; echo "never $1, but $(st | head -c 700)"; return 1; }
say() { echo "> $1"; "$b" ctl ask "$1"; sleep 1.5; }
last() { local h; h=$(find "$cfg/history" -type f -print0 | xargs -0 ls -t 2>/dev/null | head -1); [ -n "$h" ] && tail -c "$1" "$h"; echo; }
open_window() { "$b" window "$1" >"$work/window.log" 2>&1 & ws=$!; sleep 3; }
shut_window() { kill $ws 2>/dev/null; wait $ws 2>/dev/null; cat "$work/window.log"; }
# The words of a step and the plan for the agent; approves what it asks for unless told otherwise.
plan() { printf '%s\n' "$1" >"$HOME/plan.txt"; : >"$HOME/agent.txt"; }

part "The app"
bash "$here/app.sh" "$1" "$work" --zip || bad=1
b="$work/bfazai.app/Contents/MacOS/bfazai"
check "its version" "$("$b" --version 2>&1)" "bfazai 0"
check "where its extension is" "$(ls "$work/bfazai.app/Contents/Resources/extension")" "manifest.json"
want app && { "$b" doctor 2>&1; "$b" autostart 2>&1; }
fin

if want app; then
up; "$b" ctl type; sleep 1; hand windows | grep -i bfazai >"$work/seen"; "$b" ctl cancel; check "its windows stay out of pictures" "$(cat "$work/seen")" "shared 0"; down
export BFAZAI_SEEN_IN_CAPTURES=1 # from here on they are in them
part "The daemon"
up
check "stays" "$(kill -0 $d 2>&1 && echo up; cat "$work/daemon.log")" up
check "its socket is the user's alone" "$(ls -l "$cfg/run/bfazai/bfazai.sock" 2>&1)" "srw-------"
check "answers" "$(st)" '"state":"'
st; shot 01-idle; hand windows | grep -i bfazai
fin

part "Typing a request"
"$b" ctl type; sleep 1; shot 02-type
for c in 4 14 37 37 31; do hand key $c; done; sleep 1; shot 03-typed; st | head -c 400; echo
hand key 53; sleep 1; "$b" ctl cancel >/dev/null 2>&1
# The shortcut for it.
hand key 49 ctrl alt shift; sleep 1; shot 04-shortcut; check "the shortcut to type" "$(hand windows | grep "bfazai | bfazai")" "layer 26"; hand key 53; sleep 1
"$b" ctl show hud; sleep 1
fin

part "Windows"
for w in conversations settings plugins setup; do open_window $w; shot "10-$w"; hand windows | grep -i bfazai; shut_window; done
defaults write -g AppleInterfaceStyle Dark; osascript -e 'tell application "System Events" to tell appearance preferences to set dark mode to true' 2>&1; sleep 2
for w in settings plugins; do open_window $w; shot "11-$w-dark"; hand move 640 500; hand wheel -5; sleep 1; shot "12-$w-dark-below"; shut_window; done
osascript -e 'tell application "System Events" to tell appearance preferences to set dark mode to false' 2>&1; defaults delete -g AppleInterfaceStyle 2>/dev/null
fin

part "Changes from outside"
down
python3 - "$cfg/settings.json" <<'P'
import json, os, sys
p = sys.argv[1]; s = json.load(open(p)) if os.path.exists(p) else {}
s["approvals"] = "yolo"; json.dump(s, open(p, "w"))
P
up; sleep 1; shot 60-outside; check "it asks" "$(st)" '"pending":{'; st | head -c 700; echo; "$b" ctl deny; sleep 1; check "and stays careful" "$(grep -c yolo "$cfg/agreed-settings.json" 2>/dev/null)" 0
fin

part "Voices"
"$b" voice 2>&1 | head -30
fin

down
part "Opened like an app"
unset BFAZAI_SEEN_IN_CAPTURES
cp -R "$work/bfazai.app" /Applications/bfazai.app; open /Applications/bfazai.app; sleep 5
b=/Applications/bfazai.app/Contents/MacOS/bfazai; st | head -c 900; echo; shot 80-app
check "its log is the user's alone" "$(ls -l "$HOME/Library/Logs/bfazai/bfazai.log" 2>&1)" "-rw-------"; cat "$HOME/Library/Logs/bfazai/bfazai.log" 2>/dev/null
"$b" autostart on 2>&1; "$b" autostart 2>&1; "$b" autostart off 2>&1
pkill -f /Applications/bfazai.app; sleep 1; rm -rf /Applications/bfazai.app
fin

fi

if want tools; then
part "The agent's tools"
mkdir -p "$HOME/.local/bin"; cp "$here/claude" "$HOME/.local/bin/claude"; echo "a file" >"$HOME/note.txt"
export BFAZAI_SEEN_IN_CAPTURES=1; up
plan 'windows {}
screenshot {}
clipboard_set {"text":"Olá clipboard\nline two"}
clipboard_get {}
launch_app {"app":"TextEdit"}
wait {"seconds":4}
windows {}
press_keys {"keys":["super","n"]}
wait {"seconds":2}
type_text {"text":"written by the agent, çé 你好 "}
press_keys {"keys":["super","v"]}
wait {"seconds":1}
elements {}
set_text {"snapshot":"@snapshot@","ref":@role="entry"@,"text":"set through its control"}
elements {"filter":"button"}
annotate {"kind":"circle","x":420,"y":330,"width":160,"height":90}
annotate {"kind":"arrow","x":100,"y":520,"x2":300,"y2":420}
annotate {"kind":"label","x":600,"y":430,"text":"Olá, aqui"}
click {"x":520,"y":440,"label":"Middle"}
wait {"seconds":2}
scroll {"x":520,"y":440,"dy":3}
drag {"x1":300,"y1":300,"x2":420,"y2":320}
launch_app {"app":"nothing-here"}
open_file {"path":"'"$HOME"'/note.txt"}
wait {"seconds":2}
windows {}
run_command {"command":"echo $USER; pwd; (sleep 300 &) ; exit 3"}
run_command {"command":"'"$b"' ctl yolo on; '"$b"' ctl approve; '"$b"' ctl status"}'
"$b" ctl ask "do the plan"
sleep 9; shot 20-textedit; sleep 4; shot 21-marks; sleep 3; shot 22-later
for i in 1 2 3 4 5 6; do until_state waiting 12 || break; st | head -c 600; echo; [ $i = 1 ] && shot 23-question; "$b" ctl approve; sleep 0.7; done
until_state done 20; shot 24-done; cat "$HOME/agent.txt"
check "nothing of a command stays" "$(pgrep -fl 'sleep 300' || echo none)" none
fin

part "A person takes over"
plan 'wait {"seconds":1}
click {"x":520,"y":440,"label":"One"}
wait {"seconds":6}
click {"x":560,"y":460,"label":"Two"}'
"$b" ctl ask "again"; sleep 4; hand move 700 300; hand move 720 320; hand move 760 350; sleep 1
check "it pauses" "$(st)" '"state":"paused"'; shot 30-taken; "$b" ctl resume; until_state done 20; cat "$HOME/agent.txt"
# Answers by keyboard. The person agreed to Yolo mode above.
"$b" ctl yolo off
plan 'run_command {"command":"echo answered"}'
"$b" ctl ask "a question"; until_state waiting 10; sleep 2; hand key 53; until_state done 10 || "$b" ctl deny; cat "$HOME/agent.txt"
check "Esc denies" "$(cat "$HOME/agent.txt")" "denied"; : >"$HOME/agent.txt"; until_state done 10
"$b" ctl ask "a question"; until_state waiting 10; sleep 2; shot 31-question; hand key 36; until_state done 10 || "$b" ctl approve; cat "$HOME/agent.txt"
check "Enter allows" "$(cat "$HOME/agent.txt")" "answered"; until_state done 10
fin

part "The browser"
if [ -d "/Applications/Microsoft Edge.app" ]; then
    "$b" browser install edge 2>&1; mkdir -p "$work/ext"; cp -R "$work/bfazai.app/Contents/Resources/extension" "$work/ext/bfazai"
    printf '<!doctype html><title>Shop</title><h1>Shop</h1><button onclick="this.textContent=\x27bought\x27">Buy</button><input placeholder=Name>' >"$work/shop.html"
    ( cd "$work" && python3 -m http.server 8765 --bind 127.0.0.1 >/dev/null 2>&1 ) & web=$!
    "/Applications/Microsoft Edge.app/Contents/MacOS/Microsoft Edge" --no-first-run --no-default-browser-check --load-extension="$work/ext/bfazai" http://127.0.0.1:8765/shop.html >/dev/null 2>&1 & edge=$!
    # Its first start can take long.
    for i in 1 2 3 4 5 6 7 8; do sleep 6; plan 'browser_tabs {}'; "$b" ctl ask "tabs"; sleep 1; until_state done 10; grep -q 'title="Shop"' "$HOME/agent.txt" && break; done; echo "connected at look $i"
    plan 'browser_tabs {}
browser_snapshot {}
browser_fill {"snapshot_id":"@snapshot@","ref":"@textbox@","text":"Olá"}
browser_snapshot {}
browser_click {"snapshot_id":"@snapshot@","ref":"@button@","label":"Buy"}
browser_snapshot {}'
    "$b" ctl ask "browser"; for i in 1 2 3; do until_state waiting 6 && "$b" ctl approve; done; until_state done 10; shot 70-browser; cat "$HOME/agent.txt"; check "it reads the page" "$(cat "$HOME/agent.txt")" 'button "Buy"'; check "and clicks in it" "$(cat "$HOME/agent.txt")" "bought"
    kill $edge $web 2>/dev/null
else echo "no Edge here"; fi
fin

down
fi

if want pages; then
export BFAZAI_SEEN_IN_CAPTURES=1; up
part "Views of plugins"
( cd "$here/viewer" && zip -qr "$work/viewer.zip" . ); ( cd "$here/pager" && zip -qr "$work/pager.zip" . )
"$b" plugin list; "$b" plugin install --yes "$work/viewer.zip" 2>&1 | tail -3
for m in fullscreen window panel fullscreen; do
    say "view $m"; shot "40-view-$m"; hand windows | grep -i bfazai >"$work/seen"; cat "$work/seen"
    [ $m = fullscreen ] && check "a full screen is there" "$(cat "$work/seen")" "| 0 0 1024 768 |"
done
hand key 40; hand key 53; sleep 1; say "view log"; say "view close"; last 900
fin

part "HTML pages"
down
python3 - "$cfg/settings.json" <<'P'
import json, os, sys
p = sys.argv[1]; s = json.load(open(p)) if os.path.exists(p) else {}
s["allow_html"] = True; json.dump(s, open(p, "w"))
P
rm -f "$cfg/agreed-settings.json"; up
# Deleting the copy is no way around the question; here the person says yes.
check "a missing copy is asked about" "$(st)" 'Keep your settings?'; "$b" ctl approve; sleep 1
"$b" plugin install --yes "$work/pager.zip" 2>&1 | tail -3
kits() { echo "pages: $(pgrep -f com.apple.WebKit.WebContent | wc -l | tr -d ' ')"; }
printf secret | pbcopy
say "page fullscreen"; sleep 3; shot 50-page; kits; say "try tests"; sleep 25; shot 51-tests; say "page log"; last 3000
hand click 200 230; for c in 0 11 8; do hand key $c; done; sleep 1; shot 52-typed
hand click 150 185; sleep 1; echo "clipboard: $(hand clipboard)"; check "a page can't use the clipboard" "$(hand clipboard)" secret
say "page log"; last 1500
say "page panel"; sleep 2; shot 53-panel; say "page window"; sleep 2; shot 54-window
osascript -e 'delay 0.1' ; say "try hang"; for i in 1 2 3; do sleep 4; shot 55-hang-$i; done; kits
v=$(pgrep -f 'web-room|view-room' | head -1); ps -Ao pid,ppid,etime,command | grep -v grep | grep -i 'bfazai\|WebContent' | cut -c1-160; [ -n "$v" ] && sample "$v" 1 -mayDie 2>/dev/null | sed -n '/Call graph/,/Total number/p' | grep blood | head -12 | cut -c1-200
say "page close"; sleep 2; kits; say "page window"; sleep 2; say "try flood"; sleep 5; shot 56-flood; kits
say "page close"; sleep 1; say "page log"; last 900
fin

down
fi

ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i bfazai && bad=1
for f in ~/Library/Logs/DiagnosticReports/bfazai*; do [ -f "$f" ] && cp "$f" "$pics/"; done
exit $bad
