# bfazai beside fazai

What fazai (branch `plugins` at bb197c8) does, what bfazai 0.5.0 does, and what is left, on 26 December 2026. A feature counts when it works on Linux, Windows and macOS.

## Can Blood build for Windows and macOS?

Yes, with Blood 0.0.23.

- ttb, a Blood program with windows of its own and no C, released 0.2.5 for Windows and macOS on x86-64 and arm64 with it. Its checks run on GitHub's Windows and macOS machines.
- Windows: compiled to objects on Linux, linked on a Windows machine (`scripts/windows-objects.sh` and `scripts/windows-link.ps1` in ttb). macOS: built on a Mac.
- bfazai's code compiles to objects for both. The Windows program was linked and run on a real Windows Server 2025, in a development and an optimised build. The macOS program was built and run on GitHub's macOS 15 machines (arm64), by `scripts/macos/check.sh` and `look.sh`; no Mac that somebody uses has run it yet.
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
| Processes, pipes, socket, one wait for all | yes | yes | yes | M | winsys 3,764 |
| Screenshots, mouse, keys, windows | yes; window list on niri, sway and through `wlr-foreign-toplevel` | yes | yes | L | win32 2,991, macos 2,872 |
| Elements by name | yes | yes | yes | L | uia 1,608, ax 2,692 |
| Takeover, Esc | yes | part: made, only programs' input could be tried, which it rightly ignores | yes, with a stand-in's mouse and keys, which macOS can't tell from a hand's | M | takeover 2,267 |
| Agents: Claude, Codex, OpenCode | yes | part: Claude's command line with a stand-in; Codex and OpenCode made, not run | part: Claude's command line with a stand-in; Codex and OpenCode made, not run | M | agent 13,833 |
| Capsule, markers, prompt, tray | yes | yes | yes | L | winhud 28,747 with the windows and screens, cocoa 6,355 |
| Browser extension | yes | yes | yes, tried in Edge | S | extension 8,910 |
| Shortcuts, start at login, packages | yes: binds to copy, `autostart` and a switch for the systemd unit | yes: a zip, and an installer that `scripts/windows-setup.sh` makes, unsigned | yes: `scripts/macos/app.sh` makes the app, with an ad-hoc signature | M | |
| **Safety** | | | | | |
| A command can't approve, ask or use the tools | yes | yes | yes | M | proctree 491, ownproc 539, ipc 850 |
| What a command leaves running is ended | yes | yes | yes | M | fazai-keeper |
| Settings changed from outside are asked about | yes, at the next start | yes | yes | S | |
| A command can't stand in for the browser | yes | yes | yes | S | |
| **Windows** | | | | | |
| Conversations, Settings, Plugins, Setup, light and dark | yes | yes | yes | M | |
| Answers by keyboard | yes | yes | yes | S | |
| Read the whole reply, select, copy | yes | yes | yes | S | |
| Screen readers | yes, read only as in fazai | yes | part: made, not tried with VoiceOver | M | |
| **Plugins** | | | | | |
| Lua | yes, 5.1 with parts of newer ones | yes | yes | L | lua 8,766 |
| Permissions, folders, secrets, settings, zip, `plugin` commands | yes | yes | yes | L | plugin 11,252 |
| Views, panels, full screens; PNG, JPEG, WebP, GIF, SVG | yes | yes | yes | L | stage 3,578, canvas 1,478 |
| Browser, ttb, gallery, canvas, automations, notes, and reminders, which fazai doesn't have | yes | yes | part: their tests pass; the app itself showed two test plugins, not these | S once the rest is there: they are Lua | plugins 3,808 |
| HTML pages (off by default) | yes, with `webkitgtk-6.0` and `gtk4-layer-shell` | yes | yes | L | webview 3,598 |
| **Speech** (off by default) | | | | | |
| What is said, and when | yes | yes | yes | S | speech 1,330 |
| The system's voice | yes | part: made, not heard, as the test machine has no sound | yes: ran to the end and fell silent, not listened to | M | system 1,980 |
| The local voice | yes, with `fazai-voice` installed | part: made, `fazai-voice` wasn't there to try | part: made, `fazai-voice` wasn't there to try | S | local 1,064, and `fazai-voice` in Rust |

HTML pages are in `stage/`: `pages.blood` has the rules, the same for every engine, and `web.blood` with `gtk.blood` is the process that shows one, which opens GTK 4 and WebKitGTK 6 while it runs. bfazai itself still needs only libc. A test page couldn't reach the network, this computer's own ports, files, the clipboard, other windows or another address.

Speech is in `speech/`. Only `ssip.blood` and `speechd.blood` know Linux's system voice; another system brings its own `System` with the same functions (SAPI on Windows, AVSpeechSynthesizer on macOS). Both engines were tried for real, into a sound file: speech-dispatcher 0.12 with eSpeak in English and Portuguese, and Phonon 31M through `fazai-voice`. Falling silent in the middle of a sentence was tested against stand-ins only. bfazai's package doesn't install `fazai-voice` yet.

Smaller differences that are left on Linux:

- Settings apply at once; fazai has a Save button.
- `language` is the language of the conversation, chosen from a list. In fazai it is a hint typed for Hex, which never reaches Hex: up to 3.9.1 its local API takes no language.
- bfazai's window, capsule and tray are in English or Portuguese (`interface_language`), by default in the system's language.
- bfazai can read all of an answer, and talking interrupts a running task; fazai reads the first sentence, and ignores the shortcut then.


## Decided

- **Lua.** Blood's `pkg/lua` is 5.1 and fazai's plugins are written for a subset of 5.5. `plugin/source.blood` and `plugin/prelude.lua` make up for most of it: fazai's own tests of its plugins pass, with four lines changed. `//`, `goto`, `global` and `<const>` still don't work.
- **Pictures, zip.** From `pkg/image`, `pkg/svg` and `pkg/zip`.
- **https for plugins.** `pkg/tls` says it isn't for production. `curl` is used for OpenCode's model list already.
- **HTML pages on Linux** are drawn by WebKitGTK in a process of their own, found by name at run time. Windows has WebView2 and macOS WebKit; on both the test page got no further than on Linux.
- **SVG** comes from `pkg/svg`, which has no text, radial gradients, `<style>`, filters, masks, clip paths, dashes or images inside. fazai draws those.
- **The local voice** is a Rust program that fazai starts. bfazai starts the same one.

## Not proven

What was made, but not seen to work where it says:

- **Linux:** the portal's file chooser, a real screen reader, two plugins' panels at once, and HTML pages with the installed package. `fazai.wake` can't know whether the screen is locked, so it goes only by when a hand was last seen.
- **Windows and macOS:** following the system's language for the interface; it compiles there, and choosing one in the settings doesn't depend on it.
- **Everywhere:** reminders with the voice, over a full-screen app, with a sleep in between, with a press by a real hand, and with an agent in ttb that ends. On Linux the running app was tried in a headless sway: typing one, its panel, the buttons, opening a page by itself, and a restart.
- **Linux on ARM:** the running app in a real session; the tests pass there and the package installs.
- **Windows:** on ARM more than starting, sound, the real Hex, several monitors, Codex and OpenCode, takeover by a real hand, a click on the tray's icon by a hand, clicking and filling in the browser. After those checks the loops of our own windows, the notice of a page that hangs and how a missing copy of the settings is asked about changed, and so did what happens when a command ends its own keeper: that was only compiled for Windows.
- **macOS:** sound by ear, `fazai-voice`, the real Hex, the real Claude, Codex and OpenCode, the bundled plugins in the running app, VoiceOver, several or finer screens, more than starting on Intel, the permission questions answered by a person, and the app signed with a certificate.

## Differences on macOS

- A process whose parent ends is handed to launchd, so the keeper knows it by its mark or by who started it. One whose mark can't be read and whose parent came and went between two looks can stay. In a check that tried this 20 times none did.
- For the same reason a program without parents that began after a command counts as the command's while one runs, also one in a terminal opened since.
- Takeover detection can't be turned off, as in fazai.
- Text that an input method is still composing isn't drawn inside bfazai's fields.

## How it is tested

- Every push to `main` and every pull request: `ci.yml` runs `blood check` and `blood test` on Linux, x86-64 and arm64.
- Every release: `release.yml` starts each package on a system of its kind and processor, Intel Macs and ARM Windows too, and asks the daemon for its state there. That shows that it starts, not that all of it works.
- The installer for Windows: `release.yml` runs `scripts/windows-setup-try.ps1`, which installs it, updates it while bfazai runs and removes it, on x86-64 and arm64.
- Windows: a spot machine of AWS, with `scripts/windows-objects.sh`, `windows-link.ps1` and by hand.
- macOS: a push to the branch `mac` runs `.github/workflows/mac.yml`: one build, then the app, tools and pages groups beside the tests in two parts. Compile first on Linux: `blood build --dev --target macos-arm64 --emit ir`.
