---
title: Use
---

# Use

Press the shortcut, speak, and press it again to send. On Linux the shortcut is the one you made in your compositor; on Windows and macOS it's ready to use. See [Shortcuts](./shortcuts).

## Your first request

Start with something small:

- “Open Hacker News in a new tab”
- “Turn the volume down a bit”
- “Remind me to read this article at 6 pm”

The capsule shows what it understood while you speak:

![Capsule listening: “Get the open PRs and build me a screen for them”](../../docs/images/en/capsule-listening.webp)

And each step it takes:

![Capsule at the step “Opening Pull requests”](../../docs/images/capsule-acting.webp)

At the end, the answer. Keep the mouse over it and it won't go away. You can select and copy the text.

![Capsule with the answer about 13 open PRs](../../docs/images/en/capsule-done.webp)

Press the shortcut during a task and it stops and listens. Use that to correct its course: “no, in the other repository”.

## When it asks

Before running a command, bfazai shows the whole command. **Enter** allows it and **Esc** refuses.

![Capsule asking whether it may run “gh pr merge 91 --squash”](../../docs/images/en/capsule-approval.webp)

How often it asks is up to you, in [Security and privacy](./security).

## Ask for a screen

The agent can build a screen for you to decide at your own pace. This one was a real request, made in Portuguese: *“Get PBVEX's open PRs and make a full-screen artifact for me to see”*. You choose with the buttons, send, and it goes on with your decisions.

![Screen in Portuguese with 13 PRs, the recommendation for each and buttons to merge, wait, close and open](../../docs/images/canvas-prs.webp)

For HTML screens like this one, turn on **Custom HTML screens** in the settings. On Linux they need `webkitgtk-6.0` and `gtk4-layer-shell`.

## The window

`bfazai window` opens your conversations, the settings, the plugins and what is missing from the setup.

![Conversations page: requests on the left, steps and answers on the right, with a conversation in Portuguese](../../docs/images/conversations.webp)

In **Settings** you choose the agent, the model and when it should ask:

![Settings page: agent, model, effort and when to ask](../../docs/images/settings.webp)

- **Conversation language** sets the language you talk in: Portuguese, English or automatic.
- **Interface language** changes the language of the window, the capsule and the tray menu. Automatic follows the system.
- **Voice** turns on [spoken answers](./voice).

## From the terminal

```sh
bfazai ctl talk            # starts listening; again, sends
bfazai ctl type            # type a request into the capsule
bfazai ctl ask "open my inbox"
bfazai ctl cancel          # stops the task
bfazai ctl resume          # goes on after a pause
bfazai window settings     # opens a page of the window
bfazai help                # every command
```
