---
title: Spoken answers
---

# Spoken answers

bfazai can read the steps and the answer aloud. This is off by default, is separate from Hex (which listens to you) and works without the internet.

On **Windows** and **macOS** it uses the system's voices: go straight to [Turn it on](#turn-it-on). On **Linux** you need to install a voice first.

## Install a voice on Linux

There are two parts: `speech-dispatcher`, which plays the speech, and a synthesizer, which is the voice.

| Synthesizer | English | How it sounds |
|---|---|---|
| **RHVoice** | Yes, the Slt voice among others | More natural. Prefer this one |
| **eSpeak NG** | Yes | Robotic, but almost every distribution has it |

::: code-group

```sh [Arch, with RHVoice]
sudo pacman -S speech-dispatcher rhvoice \
  rhvoice-language-english rhvoice-voice-slt
```

```sh [Ubuntu 24.04, with RHVoice]
sudo apt install speech-dispatcher speech-dispatcher-rhvoice \
  rhvoice-english
```

```sh [Debian, with eSpeak]
sudo apt install speech-dispatcher speech-dispatcher-espeak-ng
```

```sh [Fedora, with eSpeak]
sudo dnf install speech-dispatcher speech-dispatcher-espeak-ng
```

:::

bfazai speaks English and Brazilian Portuguese. For Portuguese with RHVoice, add `rhvoice-language-brazilian-portuguese` and `rhvoice-voice-leticia-f123` on Arch, or `rhvoice-brazilian-portuguese` on Ubuntu.

bfazai also accepts voices from Pico, Flite and Festival through `speech-dispatcher`. **Voices from other modules are left out**, including Piper connected through a generic module: bfazai can't tell whether they work without sending the text to the internet.

## Check it

```sh
bfazai voice list
```

With RHVoice's voices for both languages installed, it looks like this:

```
System voices
  en      Slt                            rhvoice/Slt
  pt-BR   Letícia-F123                   rhvoice/Letícia-F123
```

| If you see | Do this |
|---|---|
| `speech-dispatcher isn't installed` | Install `speech-dispatcher` |
| `speech-dispatcher has no voice bfazai can use` | Install RHVoice or eSpeak NG |
| Nothing changes after installing | Click **Look again** in the voice settings. If that isn't enough, log out and back in, so that `speech-dispatcher` restarts |

## Turn it on

Open `bfazai window settings` and go to **Voice**:

![Voice settings: engine, a voice for each language, speed and volume](../../docs/images/voice.webp)

1. Choose what to read: the steps, the first sentence of the answer or the whole answer.
2. For the engine, choose **System voice**.
3. Choose a voice for each language and click **Test** to hear it. Adjust the speed and the volume.

The other option, **Local model**, speaks only English and needs the `fazai-voice` program, which doesn't come with bfazai's package yet.

Code, tables, links and anything that looks like a password are never read. The voice falls silent when you speak, or when you move the mouse during a task.
