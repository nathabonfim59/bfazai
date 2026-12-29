# bfazai (Blood)

<p align="center">
  <a href="https://nathabonfim59.github.io/bfazai/"><img src="site/public/og-en.png" width="800" alt="bfazai: control your computer by voice. Free and open source, for Windows, macOS and Linux"></a>
</p>

<h3 align="center"><a href="https://nathabonfim59.github.io/bfazai/">See it at work: nathabonfim59.github.io/bfazai</a></h3>
<p align="center">What it does and how to install it, in English and Portuguese</p>

Speak or type a request and Claude, Codex or OpenCode carries it out on your desktop (Wayland, Windows or macOS): it looks at the screen,
clicks, types and runs commands, and stops the moment you touch the mouse or keyboard.

<img src="docs/images/capsule.webp" width="500" alt="The capsule in four moments: hearing “Open my inbox and read”, opening the inbox, asking before it runs a command, and giving the answer">

The capsule at the top of the screen, in four moments of `bfazai daemon --demo`, which plays a scripted turn.

This is fazai rewritten in [Blood](https://blood-lang.org). It uses only Blood's `std`,
its packages and libc: the Wayland client, keymaps, PNG scaling, font rendering, MCP server and HTTP client are
all in this repository.

## Install it

**[nathabonfim59.github.io/bfazai/en](https://nathabonfim59.github.io/bfazai/en/install)** has the steps for each system, also
[in Portuguese](https://nathabonfim59.github.io/bfazai/instalar). In short:

1. Log in to one [agent](#agents): Claude Code, Codex or OpenCode.
2. Install [Hex](https://github.com/anomalyco/hex/releases/latest) and leave it running, to talk. Without it you can type.
3. Install bfazai from the [latest release](https://github.com/nathabonfim59/bfazai/releases/latest). It has packages for x64 and ARM.
4. Run `bfazai doctor`. It says what is missing, and how to fix it.

**Arch.** Download first: given the link, `pacman` looks for a package signature that the release doesn't have.

```
curl -fLO https://github.com/nathabonfim59/bfazai/releases/download/v0.7.0/bfazai-0.7.0-1-x86_64.pkg.tar.zst
sudo pacman -U ./bfazai-0.7.0-1-x86_64.pkg.tar.zst
```

**Debian 12, Ubuntu 22.04 or later**

```
curl -fLO https://github.com/nathabonfim59/bfazai/releases/download/v0.7.0/bfazai_0.7.0-1_amd64.deb
sudo apt install ./bfazai_0.7.0-1_amd64.deb
```

**Fedora**

```
sudo dnf install https://github.com/nathabonfim59/bfazai/releases/download/v0.7.0/bfazai-0.7.0-1.x86_64.rpm
```

**Other Linux** with glibc 2.34 or later: the `linux` archive, whose `usr` folder goes over yours.

On every Linux, run `sudo usermod -aG input $USER` and log in again, so that bfazai can tell when you touch the mouse. Then
bind `bfazai ctl talk` and `bfazai ctl type` to keys in your compositor; `packaging/` has them for niri.

**macOS 15 or later.** Unzip the app, `arm64` for Apple silicon and `x86_64` for Intel, and move it to Applications. Apple
doesn't know its developer, so the first time allow it in System Settings, Privacy & Security, Open Anyway. Then turn on
Accessibility, Input Monitoring and Screen Recording for it there. macOS asks for them again after each update.

**Windows.** Run the `setup.exe`, `x86_64` for most computers and `arm64` for ARM. SmartScreen doesn't know it either: More
info, Run anyway. It installs for you alone, without an administrator, into `%LOCALAPPDATA%\Programs\bfazai`; running a newer
one updates it, and removing it keeps your settings and conversations unless you say otherwise. Or unzip the `zip` into a
folder that stays, and start `bfazaiw.exe`. `bfazai.exe` is for a terminal.

![The Setup page: every check is green, and the shortcuts are below](docs/images/setup.webp)

## Use it

```
bfazai autostart on      # start at login
bfazai                   # the daemon
bfazai ctl talk          # start listening, again to send; interrupts a task (bind this to a key)
bfazai ctl ask "open my inbox"
bfazai window            # conversations, settings, plugins and setup
bfazai browser install   # connect the browser extension
bfazai voice list        # the voices that can read aloud
bfazai help
```

Only one bfazai runs per user. `packaging/` has a systemd user unit and
niri key bindings.

It needs one of the agents below. On Linux it also needs a compositor with `wlr-screencopy`, virtual
pointer and virtual keyboard (niri, sway), membership of the `input` group for takeover, and
[Hex](https://github.com/anomalyco/hex) for voice. macOS asks for three permissions: Accessibility, Input
Monitoring and Screen Recording; `bfazai doctor` says which are missing. Shortcuts to talk and to type are in the
settings on Windows and macOS, and in the compositor on Linux.

## The capsule

Talk while bfazai works, and it stops at once, falls silent and listens. What you say goes on in the same
conversation, so you can send it another way. A question that was open counts as a no. If you say nothing, or
cancel, the task stays stopped. While Hex isn't installed the task isn't touched. Typed requests still wait for
the task to end.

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
`bfazai window settings` opens one page. There is one window: opening it again brings it to the front. What the daemon does shows there while it happens. Words can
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

### Custom and local models

Turn on **Custom and local models** in the settings (`custom_models` in `settings.json`) and the list of models also has
those you set up in the agent itself. `bfazai models opencode custom` prints the same list.

| Agent | Your own models come from |
|---|---|
| Claude | `~/.claude/settings.json`: `model`, `modelPicker`, `modelOverrides` and the `ANTHROPIC_…_MODEL` names under `env` |
| Codex | `~/.codex/config.toml` and its profiles: every `model` with a `model_provider` other than OpenAI, as `provider/model` |
| OpenCode | the providers in your `opencode.json`, and what it finds by itself in Ollama, LM Studio and vLLM, as `provider/model` |

![The list of models with three from Ollama and LM Studio](docs/images/settings-local.webp)

Choose one that sees pictures: bfazai can't check that for these. Only the chosen model's provider and its key go into
the agent's private home. If the model can't be reached, bfazai says so and doesn't go on with another one. With Codex you can
also type `ollama/NAME` or `lmstudio/NAME`. Claude Code may use an API key only when its settings name another server.

## Plugins

A plugin adds tools for the agent, phrases that run right away without it, and screens of its own. Seven come with
bfazai: the browser, [ttb](https://github.com/nathabonfim59/ttb), a gallery to review files by voice, screens the
agent makes, automations, notes for apps and reminders. Others are installed from a zip, or made by saying *"make a plugin out
of this"*. They are written in Lua, run in a process of their own, and can do only what you agreed to.

![The Plugins page with the seven that come with bfazai](docs/images/plugins.webp)

[docs/plugins.md](docs/plugins.md) is the guide and [docs/plugins-api.md](docs/plugins-api.md) the reference.

Plugins can show HTML pages too, once you turn on **Custom HTML screens**. On Linux they need `webkitgtk-6.0` and
`gtk4-layer-shell`, which are loaded only by the process that shows a page.

## Settings and history

On Linux they are in `~/.config/bfazai/settings.json` and `~/.local/state/bfazai/history`, on macOS in
`~/Library/Application Support/bfazai`. Until bfazai has
settings of its own it uses fazai's. If those have Yolo mode on, it asks before it keeps that. `bfazai ctl yolo off` asks again.

If something other than bfazai edits `settings.json` so that it asks less, needs no takeover detection,
allows HTML pages, uses another agent or model, or turns custom models on or off, bfazai asks you at its next start, and that part has no
effect until you say yes. What you agreed to is kept in `agreed-settings.json`, on Linux in `~/.local/state/bfazai`. When
that copy is missing or damaged, bfazai asks whether to keep such settings, and until then its defaults count;
the agent and model stay as they are in `settings.json`. This catches an edit, not a program that rewrites both files.

## Commands

What a command starts ends with it, also when it went to the background or ended bfazai's own process that
watches it, and the agent is told what was ended. Apps and pages it should leave open are opened with the tools for that.

A command that calls bfazai is not you. It can't approve, deny, ask, talk, type, resume, start a new
conversation, use the agent's tools or stand in for the browser. When it wants Yolo mode or weaker
settings, the capsule asks you, in Yolo mode too, and says that a command asked. Cancelling, showing,
reading the status and turning Yolo mode off stay free. While a command runs, a caller that bfazai can't
place, such as one in a sandbox or run by root, counts as the command's.

This is no sandbox: a command runs as you, and one that sets out to escape, or hands its work to
`systemd-run`, can.

With `BFAZAI_TRACE_DIR` set to a directory, the daemon writes there when each step began and ended,
never what was said or seen.

The window follows your desktop's light or dark look. **Theme** in its settings picks one for good; the
capsule is always dark.

## Language

**Conversation language** in the settings is the language you and the agent speak: English, Portuguese,
or **Automatic**, the default, where the agent answers in the language you speak. A chosen language is
part of the agent's instructions from the next request on, picks the voice that reads the answers, and is what
plugins take for your language. In the settings file it is `language`: `en`, `pt-BR` or empty.

**Interface language** is the language of the window, the capsule and the tray's menu: **Automatic**, the default, which
follows the system, English or Portuguese. It changes at once. In the settings file it is `interface_language`: `en`, `pt-BR` or empty.
Commands, your requests, the agent's answers and the words of plugins you installed are never translated. The steps read aloud, the
terminal commands and a few rare errors are in English.

The words are in `words.blood`, one `English|Portuguese` per line; a text without a line stays in English.

Dictation isn't changed by either: Hex's local API takes no language for a recording, so set that in Hex.

## Speaking aloud

bfazai can read the capsule's steps and the answer aloud: its first sentence, or all of it when you choose
**Whole answer**. Code, tables and links' addresses are left out. It is off until you
turn it on under **Voice** in the settings and choose one of two engines, which both work on this
computer alone:

- **System voice**: the voices of speech-dispatcher, Windows or macOS, in English and Portuguese. A voice that bfazai
  can't tell to be offline is left out.
- **Local model**: Phonon 31M, English only. It is 65 MB, downloaded from huggingface.co with `curl`
  only when you press Download, and checked before it is used. It needs the `fazai-voice` program,
  which fazai's package installs; bfazai looks beside itself, in `../lib/bfazai`, in
  `/usr/lib/fazai` and in `PATH`. A model that fazai downloaded is used too.

Text it types, commands, and names that look like secrets, addresses, paths or numbers are never read.
An approval is read as one of a few fixed questions. The voice falls silent before the microphone
opens, and when you take over, cancel, press Esc, close the capsule or start anew; what was still to be read is
dropped with it. Using the mouse after the task is over doesn't stop an answer.

`bfazai voice list`, `download`, `remove` and `test "text"` do the same from a terminal. In the
settings file the names are `speak_steps`, `speak_replies`, `speak_whole`, `speak_plugins` (reminders and
plugins), `speak_engine` (`local` or `system`),
`speak_voice_en`, `speak_voice_pt`, `speak_speed` and `speak_volume` (percent).

## Screenshots

A screenshot is at most 1280 pixels on its long edge, below Claude's limits: 8000 pixels, or 3000
with more than 20 images in the conversation, and 10 MB each. If Claude still can't read one, it is
dropped, the turn goes on, and the capsule says so.

## Not in this version

- A window list on compositors without niri's or sway's socket or `wlr-foreign-toplevel`
- An installer for Windows and an app for macOS that are signed

## Work on it

```
blood build -o bin/bfazai
blood test      # never touches your desktop
blood check && blood lint
```

A tag like `v0.7.0` builds every package on GitHub, starts each one and makes a draft release
(`.github/workflows/release.yml`). A push to the branch `packages` does it without a release. The version is in
`core.blood`, `package.blood` and `extension/manifest.json`.

Tests named `live:` drive a real compositor and run only when `BFAZAI_LIVE_WAYLAND` equals
`WAYLAND_DISPLAY` and niri is not around: use a headless or nested sway, never your own session.
`BFAZAI_SHEET=/tmp/sheet.png blood test hud/view_tests.blood` draws every state of the capsule;
`BFAZAI_WINDOW_SHEETS=/tmp blood test hud/pages_tests.blood` draws every page of the window
(with `BFAZAI_SHEET_LANG=pt` both are in Portuguese),
and the same with `speech/page_tests.blood` every state of its Voice settings. No test makes a sound,
downloads anything or talks to your speech-dispatcher.

The website is in `site/`: `npm ci && npm run dev` there. A push to `main` puts it online.

## License

[MIT](LICENSE)
