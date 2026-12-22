# fazai (Blood)

Speak or type a request and Claude carries it out on your Wayland desktop: it looks at the screen,
clicks, types and runs commands, and stops the moment you touch the mouse or keyboard.

This is fazai rewritten in [Blood](https://github.com/anomalyco/blood). It uses only Blood's `std`
and libc: the Wayland client, keymaps, PNG scaling, font rendering, MCP server and HTTP client are
all in this repository. It reads and writes the same settings and history files as the Go version.

## Use it

```
blood build -o bin/fazai
bin/fazai doctor        # what is missing, and how to fix it
bin/fazai               # the daemon
bin/fazai ctl talk      # start listening, again to send (bind this to a key)
bin/fazai ctl ask "open my inbox"
bin/fazai help
```

Only one fazai runs per user, so stop the Go one first. `packaging/` has a systemd user unit and
niri key bindings.

It needs Claude Code logged in with a subscription, a compositor with `wlr-screencopy`, virtual
pointer and virtual keyboard (niri, sway), membership of the `input` group for takeover, and
[Hex](https://github.com/anomalyco/hex) for voice.

## Not in this version

- The Codex and OpenCode backends, the model list and falling back to another model
- The browser extension and its tools
- Accessibility tools (`elements`, `click_element`, `set_text`)
- The conversations, settings and setup windows, the tray icon, and typing into the capsule
  (`fazai ctl ask`, `settings.json` and `fazai doctor` stand in)
- A window list outside niri, and Windows

## Work on it

```
blood test      # never touches your desktop
blood check && blood lint
```

Tests named `live:` drive a real compositor and run only when `FAZAI_LIVE_WAYLAND` equals
`WAYLAND_DISPLAY` and niri is not around: use a headless or nested sway, never your own session.
`FAZAI_SHEET=/tmp/sheet.png blood test hud/view_tests.blood` draws every state of the capsule.
