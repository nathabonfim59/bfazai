# bfazai beside fazai

What fazai (branch `plugins` at bb197c8) does, what bfazai 0.2.0 does, and what is left, on 26 December 2026. A feature counts when it works on Linux, Windows and macOS.

## Can Blood build for Windows and macOS?

Yes, with Blood 0.0.23.

- ttb, a Blood program with windows of its own and no C, released 0.2.5 for Windows and macOS on x86-64 and arm64 with it. Its checks run on GitHub's Windows and macOS machines.
- Windows: compiled to objects on Linux, linked on a Windows machine (`scripts/windows-objects.sh` and `scripts/windows-link.ps1` in ttb). macOS: built on a Mac.
- bfazai's code compiles to objects for both. The Windows program was linked and run on a real Windows Server 2025, in a development and an optimised build. Nothing was run on macOS.
- Calls through a COM table compile for Windows (`@indirect`). They run: UI Automation, WebView2, the file dialog and the voice use them.

What doesn't exist there, from the unresolved symbols:

| | missing |
|---|---|
| Windows | `poll`, `fcntl`, `accept4`, `sendmsg`, `recvmsg`, `memfd_create`, `ftruncate`, `pread`, `pwrite`, `posix_spawn*`, `waitpid`, `kill`, `getuid`, `statfs`, `umask`, `stpncpy` |
| macOS | `accept4`, `memfd_create`. Others exist but differ: flag values, `SO_PEERCRED`, `statfs`, `/proc` |

`@target(os: "windows")` on a foreign function and `std.os.target()` keep each system's calls apart.

## The list

"Part" means some of it is there. Size: S is days of one person's work at most, M one to two weeks, L more. The lines are those of fazai's Go code without tests, for scale; bfazai has 15,439 in all.

| feature | bfazai on Linux | Windows | macOS | size | fazai's lines |
|---|---|---|---|---|---|
| **Base** | | | | | |
| Processes, pipes, socket, one wait for all | yes | yes | no | M | winsys 3,764 |
| Screenshots, mouse, keys, windows | yes; window list on niri, sway and through `wlr-foreign-toplevel` | yes | no | L | win32 2,991, macos 2,872 |
| Elements by name | yes | yes | no | L | uia 1,608, ax 2,692 |
| Takeover, Esc | yes | part: made, only programs' input could be tried, which it rightly ignores | no | M | takeover 2,267 |
| Agents: Claude, Codex, OpenCode | yes | part: Claude's command line with a stand-in; Codex and OpenCode made, not run | no | M | agent 13,833 |
| Capsule, markers, prompt, tray | yes | yes | no | L | winhud 28,747 with the windows and screens, cocoa 6,355 |
| Browser extension | yes | yes | no | S | extension 8,910 |
| Shortcuts, start at login, packages | yes: binds to copy, `autostart` and a switch for the systemd unit | yes | no | M | |
| **Safety** | | | | | |
| A command can't approve, ask or use the tools | yes | yes | no | M | proctree 491, ownproc 539, ipc 850 |
| What a command leaves running is ended | yes | yes | no | M | fazai-keeper |
| Settings changed from outside are asked about | yes, at the next start | yes | no | S | |
| A command can't stand in for the browser | yes | yes | no | S | |
| **Windows** | | | | | |
| Conversations, Settings, Plugins, Setup, light and dark | yes | yes | no | M | |
| Answers by keyboard | yes | yes | no | S | |
| Read the whole reply, select, copy | yes | yes | no | S | |
| Screen readers | yes, read only as in fazai | yes | no | M | |
| **Plugins** | | | | | |
| Lua | yes, 5.1 with parts of newer ones | yes | no | L | lua 8,766 |
| Permissions, folders, secrets, settings, zip, `plugin` commands | yes | yes | no | L | plugin 11,252 |
| Views, panels, full screens; PNG, JPEG, WebP, GIF, SVG | yes | yes | no | L | stage 3,578, canvas 1,478 |
| Browser, ttb, gallery, canvas, automations, notes | yes | yes | no | S once the rest is there: they are Lua | plugins 3,808 |
| HTML pages (off by default) | yes, with `webkitgtk-6.0` and `gtk4-layer-shell` | yes | no | L | webview 3,598 |
| **Speech** (off by default) | | | | | |
| What is said, and when | yes | yes | no | S | speech 1,330 |
| The system's voice | yes | part: made, not heard, as the test machine has no sound | no | M | system 1,980 |
| The local voice | yes, with `fazai-voice` installed | part: made, `fazai-voice` wasn't there to try | no | S | local 1,064, and `fazai-voice` in Rust |

HTML pages are in `stage/`: `pages.blood` has the rules, the same for every engine, and `web.blood` with `gtk.blood` is the process that shows one, which opens GTK 4 and WebKitGTK 6 while it runs. bfazai itself still needs only libc. A test page couldn't reach the network, this computer's own ports, files, the clipboard, other windows or another address.

Speech is in `speech/`. Only `ssip.blood` and `speechd.blood` know Linux's system voice; another system brings its own `System` with the same functions (SAPI on Windows, AVSpeechSynthesizer on macOS). Both engines were tried for real, into a sound file: speech-dispatcher 0.12 with eSpeak in English and Portuguese, and Phonon 31M through `fazai-voice`. Falling silent in the middle of a sentence was tested against stand-ins only. bfazai's package doesn't install `fazai-voice` yet.

Smaller differences that are left on Linux:

- Settings apply at once; fazai has a Save button.


## Decided

- **Lua.** Blood's `pkg/lua` is 5.1 and fazai's plugins are written for a subset of 5.5. `plugin/source.blood` and `plugin/prelude.lua` make up for most of it: fazai's own tests of its plugins pass, with four lines changed. `//`, `goto`, `global` and `<const>` still don't work.
- **Pictures, zip.** From `pkg/image`, `pkg/svg` and `pkg/zip`.
- **https for plugins.** `pkg/tls` says it isn't for production. `curl` is used for OpenCode's model list already.
- **HTML pages on Linux** are drawn by WebKitGTK in a process of their own, found by name at run time. Windows has WebView2 and macOS WebKit, not tried yet.
- **SVG** comes from `pkg/svg`, which has no text, radial gradients, `<style>`, filters, masks, clip paths, dashes or images inside. fazai draws those.
- **The local voice** is a Rust program that fazai starts. bfazai starts the same one.

## Order

Everything on Linux first, tested. Then Windows, on spot machines of AWS. Then macOS and the rest on GitHub's machines, with as few pushes as possible: objects are made on Linux, so nothing is pushed to find out whether it compiles.
