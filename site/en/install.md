---
title: Install
---

# Install

There are three steps: an agent you're logged in to, Hex for the voice, and bfazai. At the end, `bfazai doctor` says what is still missing and how to fix it.

## 1. Have an agent you're logged in to

One is enough. bfazai uses the login that is already on your computer.

| Agent | How to log in |
|---|---|
| [Claude Code](https://claude.com/claude-code) (default) | `claude auth login`, with your Claude plan |
| [Codex](https://github.com/openai/codex) | `codex login`, with your ChatGPT plan |
| [OpenCode](https://opencode.ai) | `opencode auth login`. It also needs `curl` |

### Local LLM

You can use a model that runs on your own machine, through OpenCode:

1. Run the model in Ollama, LM Studio, vLLM or another local LLM program. Pick one that can see images, because the agent needs to look at the screen.
2. OpenCode finds Ollama, LM Studio and vLLM by itself when they run on the same machine. For another program or another address, [set up the provider in OpenCode](https://opencode.ai/docs/providers/).
3. In bfazai, open `bfazai window settings`, choose **OpenCode** under **Agent** and turn on **Custom and local models**.
4. Choose your model under **Model**. Its name comes with the provider, as in `ollama/qwen3-vl:8b`.

![List of models with those of Ollama and LM Studio](../../docs/images/settings-local.webp)

The option works for the other agents too. The list shows the usual models and then the ones you set up:

| Agent | Where your models come from |
|---|---|
| OpenCode | the providers in `opencode.json` and what it finds running on the machine |
| Codex | `~/.codex/config.toml` and its profiles, as `provider/model` |
| Claude Code | `~/.claude/settings.json`: `model`, `modelPicker`, `modelOverrides` and the `ANTHROPIC_…_MODEL` variables in `env` |

In a terminal, `bfazai models opencode custom` shows the same list. If the chosen model isn't up, bfazai says so and doesn't switch to another. Local models that control the computer well need a powerful machine.

## 2. Install Hex, to talk

[Hex](https://github.com/anomalyco/hex/releases/latest) transcribes your voice on the computer itself. Install it, open it and leave it running. The first time, it downloads a voice model. The dictation language is chosen in Hex.

Without Hex, you can still type your requests.

## 3. Install bfazai

Go to your system: [Linux](#linux), [macOS](#macos) or [Windows](#windows).

### Linux

It needs glibc 2.34 or later (Debian 12, Ubuntu 22.04) and a Wayland compositor with `wlr-screencopy`, virtual pointer and virtual keyboard, such as **niri** or **sway**. GNOME and KDE don't have these.

On an ARM processor, replace the file name with the one in the [table](#all-files).

::: code-group

```sh [Arch]
curl -fLO https://github.com/nathabonfim59/bfazai/releases/download/v0.6.0/bfazai-0.6.0-1-x86_64.pkg.tar.zst
sudo pacman -U ./bfazai-0.6.0-1-x86_64.pkg.tar.zst
```

```sh [Debian and Ubuntu]
curl -fLO https://github.com/nathabonfim59/bfazai/releases/download/v0.6.0/bfazai_0.6.0-1_amd64.deb
sudo apt install ./bfazai_0.6.0-1_amd64.deb
```

```sh [Fedora]
sudo dnf install https://github.com/nathabonfim59/bfazai/releases/download/v0.6.0/bfazai-0.6.0-1.x86_64.rpm
```

```sh [Others]
curl -fLO https://github.com/nathabonfim59/bfazai/releases/download/v0.6.0/bfazai-0.6.0-linux-x86_64.tar.zst
tar --zstd -xf bfazai-0.6.0-linux-x86_64.tar.zst
sudo cp -r bfazai-0.6.0-linux-x86_64/usr/. /usr/
```

:::

On Arch, download the file first, as above. Given the direct link, `pacman` looks for a package signature file (`.sig`) that the release doesn't have, and stops.

**Let bfazai sense when you move the mouse.** Join the `input` group, then log out and back in:

```sh
sudo usermod -aG input $USER
```

**Make the shortcuts** in your compositor. In niri, paste these inside `binds { … }`, in `~/.config/niri/config.kdl`:

```
Mod+Alt+Space hotkey-overlay-title="bfazai: talk" { spawn "bfazai" "ctl" "talk"; }
Mod+Alt+Return hotkey-overlay-title="bfazai: type" { spawn "bfazai" "ctl" "type"; }
```

Using sway, want other keys, or it didn't work? See [Shortcuts](./shortcuts#linux).

**Want spoken answers?** On Linux you need to [install a voice](./voice).

Now [open it and check](#open-and-check).

### macOS

It needs macOS 15 or later.

1. Download the zip for [Apple silicon](https://github.com/nathabonfim59/bfazai/releases/download/v0.6.0/bfazai-0.6.0-macos-arm64.zip) or [Intel](https://github.com/nathabonfim59/bfazai/releases/download/v0.6.0/bfazai-0.6.0-macos-x86_64.zip) and open it.
2. Drag `bfazai.app` to **Applications** and open the app. macOS will block it, because the app isn't registered with Apple.
3. Go to **System Settings › Privacy & Security** and choose **Open Anyway**.
4. On the same screen, turn bfazai on under **Accessibility**, **Input Monitoring** and **Screen & System Audio Recording**. Then close the app and open it again.

macOS asks for these permissions again with each new version of bfazai.

The shortcuts are ready to use: Control+Option+Shift+V to talk and Control+Option+Shift+Space to type. [See how to change them](./shortcuts#macos). To use this documentation's commands in Terminal, create an alias:

```sh
alias bfazai=/Applications/bfazai.app/Contents/MacOS/bfazai
```

### Windows

1. Download the installer for [x64](https://github.com/nathabonfim59/bfazai/releases/download/v0.6.0/bfazai-0.6.0-windows-x86_64-setup.exe) or [ARM](https://github.com/nathabonfim59/bfazai/releases/download/v0.6.0/bfazai-0.6.0-windows-arm64-setup.exe) and open it.
2. If SmartScreen warns you, choose **More info › Run anyway**.
3. Follow it to the end. It installs for you alone and needs no administrator.

To update, run the installer of the new version. If you would rather not use an installer, take the zip from the [list of files](#all-files), extract it into a folder that will stay and open `bfazaiw.exe`.

The shortcuts are ready to use: Ctrl+Alt+Shift+V to talk and Ctrl+Alt+Shift+Space to type. [See how to change them](./shortcuts#windows). In a terminal, use `bfazai.exe`, which the installer puts in `%LOCALAPPDATA%\Programs\bfazai`.

## 4. Open it and check {#open-and-check}

```sh
bfazai doctor         # what is missing, and how to fix it
bfazai autostart on   # starts when you log in
bfazai                # starts now
```

The window's **Setup** page (`bfazai window setup`) shows the same as `doctor`. When everything is fine:

![bfazai's Setup page with every item green](../../docs/images/setup.webp)

When something is missing, the line in red says what to do:

![bfazai's Setup page with problems and how to fix each one](../../docs/images/setup-problems.webp)

All green? Make your [first request](./use).

## Browser extension

Optional, but worth it: with it the agent reads the page as text, without relying on pictures of the screen.

```sh
bfazai browser install
```

The command shows a folder. Open `chrome://extensions`, turn on **Developer mode**, choose **Load unpacked** and pick that folder. It works in Chrome, Chromium, Edge, Brave and Helium.

## All files

| System | x64 | ARM |
|---|---|---|
| Arch | [.pkg.tar.zst](https://github.com/nathabonfim59/bfazai/releases/download/v0.6.0/bfazai-0.6.0-1-x86_64.pkg.tar.zst) | [.pkg.tar.zst](https://github.com/nathabonfim59/bfazai/releases/download/v0.6.0/bfazai-0.6.0-1-aarch64.pkg.tar.zst) |
| Debian and Ubuntu | [.deb](https://github.com/nathabonfim59/bfazai/releases/download/v0.6.0/bfazai_0.6.0-1_amd64.deb) | [.deb](https://github.com/nathabonfim59/bfazai/releases/download/v0.6.0/bfazai_0.6.0-1_arm64.deb) |
| Fedora | [.rpm](https://github.com/nathabonfim59/bfazai/releases/download/v0.6.0/bfazai-0.6.0-1.x86_64.rpm) | [.rpm](https://github.com/nathabonfim59/bfazai/releases/download/v0.6.0/bfazai-0.6.0-1.aarch64.rpm) |
| Other Linux | [.tar.zst](https://github.com/nathabonfim59/bfazai/releases/download/v0.6.0/bfazai-0.6.0-linux-x86_64.tar.zst) | [.tar.zst](https://github.com/nathabonfim59/bfazai/releases/download/v0.6.0/bfazai-0.6.0-linux-arm64.tar.zst) |
| macOS | [.zip](https://github.com/nathabonfim59/bfazai/releases/download/v0.6.0/bfazai-0.6.0-macos-x86_64.zip) | [.zip](https://github.com/nathabonfim59/bfazai/releases/download/v0.6.0/bfazai-0.6.0-macos-arm64.zip) |
| Windows | [.exe](https://github.com/nathabonfim59/bfazai/releases/download/v0.6.0/bfazai-0.6.0-windows-x86_64-setup.exe), [.zip](https://github.com/nathabonfim59/bfazai/releases/download/v0.6.0/bfazai-0.6.0-windows-x86_64.zip) | [.exe](https://github.com/nathabonfim59/bfazai/releases/download/v0.6.0/bfazai-0.6.0-windows-arm64-setup.exe), [.zip](https://github.com/nathabonfim59/bfazai/releases/download/v0.6.0/bfazai-0.6.0-windows-arm64.zip) |

To check what you downloaded, use [SHA256SUMS](https://github.com/nathabonfim59/bfazai/releases/download/v0.6.0/SHA256SUMS). New versions come out on the [releases page](https://github.com/nathabonfim59/bfazai/releases).
