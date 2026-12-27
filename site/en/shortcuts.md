---
title: Shortcuts
---

# Shortcuts

You need two: one to talk and one to type. They work in every program. Go to your system: [Windows](#windows), [macOS](#macos) or [Linux](#linux).

| | Talk | Type |
|---|---|---|
| **Windows** | Ctrl+Alt+Shift+V | Ctrl+Alt+Shift+Space |
| **macOS** | Control+Option+Shift+V | Control+Option+Shift+Space |
| **Linux** | You make it | You make it |

## Windows

The shortcuts work whenever bfazai is running. To change them:

1. Open bfazai's window from the icon near the clock and go to **Settings**.
2. Scroll down to **Shortcuts** and click **Change…** on the one you want to change.

![Shortcuts in the settings, with the buttons Change and Remove](../../docs/images/shortcuts.webp)

3. Press the new keys, all together. **Esc** keeps the old ones.

![The shortcut to talk waiting for the new keys](../../docs/images/shortcuts-change.webp)

It takes effect right away. Use at least two of Ctrl, Alt, Shift and Win plus another key; or one of them with a function key, such as Ctrl+F9. If another program already uses the combination, bfazai says so and waits for another. **Remove** leaves it without a shortcut.

You can press once to start and again to send, or hold the keys while you speak and let go.

## macOS

It's the same as on [Windows](#windows): **Settings › Shortcuts › Change…**, then press the new keys. The modifiers are Control, Option, Shift and Command.

If the shortcut doesn't respond, check that bfazai is turned on in **System Settings › Privacy & Security**, under **Accessibility** and **Input Monitoring**. Then close the app and open it again.

## Linux

On Wayland, a program can't capture keys on its own: the compositor is in charge of global shortcuts. That's why they live in niri's or sway's configuration and call `bfazai ctl`.

### niri

1. Open `~/.config/niri/config.kdl` and find the `binds { … }` block.
2. Paste this **inside** it:

```
Mod+Alt+Space hotkey-overlay-title="bfazai: talk" { spawn "bfazai" "ctl" "talk"; }
Mod+Alt+Return hotkey-overlay-title="bfazai: type" { spawn "bfazai" "ctl" "type"; }
```

3. Save. niri reloads by itself. To find mistakes, run `niri validate`.

To use other keys, change only the start of the line: `Mod+Alt+Space` can become `Ctrl+Alt+V` or `Mod+F9`, for example.

### sway

1. Paste this at the end of `~/.config/sway/config`:

```
bindsym $mod+Mod1+space exec bfazai ctl talk
bindsym $mod+Mod1+Return exec bfazai ctl type
```

2. Run `swaymsg reload`.

To use other keys, change the part after `bindsym`, for example to `Ctrl+Mod1+v`.

`Mod` is usually the Super key (the Windows one), and `Mod1` is Alt.

### Other compositors

Bind a key to each command: `bfazai ctl talk` and `bfazai ctl type`. The window's **Setup** page has the lines for niri or sway ready to copy.

### Pick free keys

The shortcut works in every program, and the compositor keeps the combination to itself. Avoid ones you use elsewhere, such as Ctrl+C or Alt+Tab. Two modifiers plus another key work best.

## Didn't work?

Run this in a terminal:

```sh
bfazai ctl talk
```

- **The capsule showed up:** bfazai is fine, and the problem is the shortcut. Check whether the combination is already taken and whether you reloaded the configuration.
- **`bfazai is not running`:** start bfazai. To have it start when you log in, run `bfazai autostart on`.
- **It fails only from the shortcut:** the compositor may not find the program. Replace `bfazai` with its full path, which `which bfazai` shows.

## Other commands for keys

```sh
bfazai ctl cancel     # stops the task
bfazai ctl resume     # goes on after a pause
bfazai ctl show hud   # shows the capsule again
```
