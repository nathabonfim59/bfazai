---
title: Security and privacy
---

# Security and privacy

bfazai acts as you on the computer. These are the protections it has, and how far they go.

## Touch it and it stops

Touch the mouse or the keyboard and it stops at once:

![Paused capsule: “You moved the mouse”, with Cancel and Continue](../../docs/images/capsule-paused.webp)

Choose **Continue** to go on. On Linux this depends on the [`input` group](./install#linux). By default, if bfazai can't sense your hand, it doesn't act.

## When it asks

In **Settings › Ask before**:

| Option | What it does |
|---|---|
| Important steps | Asks at important steps. This is the default |
| Every change | Asks before every change |
| Commands only | Asks only before commands |
| Yolo | Asks for almost nothing, not even commands |

Outside Yolo, commands always need your yes. `bfazai ctl yolo off` takes you back to the default.

![Settings page with the Ask before options](../../docs/images/settings.webp)

## What leaves the computer

- **Your voice stays.** Hex transcribes on the machine itself.
- **The text of the request goes** to the agent you chose. With a [local LLM](./install#local-llm), the model runs on your machine too.
- **The screen goes as a still image** when the agent needs to look. Whatever is visible goes with it, so close what is private.
- **Pages and files it reads** to do the task go to the agent too.

No screenshot is written to disk. The history keeps only the text and a summary of the steps.

## What it doesn't guarantee

- **It isn't a sandbox.** A command you approve runs with your permissions.
- **Pages and documents can try to trick the agent** with hidden instructions. Read the question before you allow it.
- **Windows, macOS and ARM have seen little use.** See [what was tested on each system](https://github.com/nathabonfim59/bfazai/blob/main/docs/parity.md).
