# bfazai (Blood)

> [!WARNING]
> **Very much experimental.** This is just an experiment, and it runs on Linux only for now. It
> controls your mouse and keyboard and can run commands, so expect rough edges and keep an eye on it.

Speak or type a request and Claude, Codex or OpenCode carries it out on your Wayland desktop: it looks at the screen,
clicks, types and runs commands, and stops the moment you touch the mouse or keyboard.

<img src="docs/images/capsule.webp" width="500" alt="The capsule in four moments: hearing “Open my inbox and read”, opening the inbox, asking before it runs a command, and giving the answer">

The capsule at the top of the screen, in four moments of `bfazai daemon --demo`, which plays a scripted turn.

This is fazai rewritten in [Blood](https://blood-lang.org). It uses only Blood's `std`
and libc: the Wayland client, keymaps, PNG scaling, font rendering, MCP server and HTTP client are
all in this repository.

## Use it

```
blood build -o bin/bfazai
bin/bfazai doctor        # what is missing, and how to fix it
bin/bfazai autostart on  # start at login, through systemd
bin/bfazai               # the daemon
bin/bfazai ctl talk      # start listening, again to send (bind this to a key)
bin/bfazai ctl ask "open my inbox"
bin/bfazai window        # conversations, settings and setup
bin/bfazai browser install   # connect the browser extension
bin/bfazai help
```

Only one bfazai runs per user. `scripts/package.sh` builds an Arch package and a plain archive into
`dist/`. `packaging/` has a systemd user unit and niri key bindings.

It needs one of the agents below, a compositor with `wlr-screencopy`, virtual
pointer and virtual keyboard (niri, sway), membership of the `input` group for takeover, and
[Hex](https://github.com/anomalyco/hex) for voice.

## The capsule

When bfazai asks before a step, the capsule takes the keyboard: Enter allows the step and Esc
doesn't. Enter counts only when your own hand pressed it, half a second after all of the question was
on screen. Without the `input` group bfazai can't see your hand, and only the button and `bfazai ctl
approve` allow. A long question scrolls with the arrows, Page Down and the button that stands in
Allow's place until its end was shown.
Click another window to get the keyboard back, and answer with the mouse or `bfazai ctl approve` instead.

An answer stays while the pointer is on it, and a long one until you close it. Scroll it, make it
taller, select words with the mouse, and copy them with Ctrl+C or the button.

## The window

`bfazai window` shows past conversations, the settings, and what is missing from the setup;
`bfazai window settings` opens one page. What the daemon does shows there while it happens. Words can
be selected and copied, and every step opened in full. These pictures use made-up conversations.

![The Conversations page: past requests on the left, the steps and answers of one on the right](docs/images/conversations.webp)

![The Settings page: agent, model and effort, when to ask first, and the follow-up window](docs/images/settings.webp)

## Screen readers

While something on the desktop listens (AT-SPI's `IsEnabled`), the capsule and the window tell it
their text, buttons and state, and a question is announced with the keys that answer it. A reader can't
press the buttons: any program could do that the same way, the agent included. The keyboard does
everything.

## Agents

Choose the agent in the window's settings, or with `agent` in `settings.json`. Each one gets only
bfazai's tools, in a private home that is deleted afterwards.

| Agent | Needs |
|---|---|
| Claude (default) | Claude Code, logged in with a subscription |
| Codex | `codex`, logged in |
| OpenCode | `opencode`, logged in, and `curl` for the list of models that can see |

OpenCode gets a copy of one login without the token that renews it, so a login that has expired, or
expires within the hour, is refused: use `opencode` once to renew it.

## Settings and history

They are in `~/.config/bfazai/settings.json` and `~/.local/state/bfazai/history`. Until bfazai has
settings of its own it uses fazai's, **including `"approvals": "yolo"`**. `bfazai ctl yolo off` asks again.

With `BFAZAI_TRACE_DIR` set to a directory, the daemon writes there when each step began and ended,
never what was said or seen.

The window follows your desktop's light or dark look. **Theme** in its settings picks one for good; the
capsule is always dark.

## Screenshots

A screenshot is at most 1280 pixels on its long edge, below Claude's limits: 8000 pixels, or 3000
with more than 20 images in the conversation, and 10 MB each. If Claude still can't read one, it is
dropped, the turn goes on, and the capsule says so.

## Not in this version

- A window list on compositors without niri's or sway's socket or `wlr-foreign-toplevel`
- Anything but Linux

## Work on it

```
blood test      # never touches your desktop
blood check && blood lint
```

Tests named `live:` drive a real compositor and run only when `BFAZAI_LIVE_WAYLAND` equals
`WAYLAND_DISPLAY` and niri is not around: use a headless or nested sway, never your own session.
`BFAZAI_SHEET=/tmp/sheet.png blood test hud/view_tests.blood` draws every state of the capsule;
`BFAZAI_WINDOW_SHEETS=/tmp blood test hud/pages_tests.blood` draws every page of the window.

## License

[MIT](LICENSE)
