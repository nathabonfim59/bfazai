# bfazai beside fazai

What fazai (branch `plugins` at bb197c8) does, what bfazai 0.2.0 does, and what is left, on 26 December 2026. A feature counts when it works on Linux, Windows and macOS.

## Can Blood build for Windows and macOS?

Yes, with Blood 0.0.23.

- ttb, a Blood program with windows of its own and no C, released 0.2.5 for Windows and macOS on x86-64 and arm64 with it. Its checks run on GitHub's Windows and macOS machines.
- Windows: compiled to objects on Linux, linked on a Windows machine (`scripts/windows-objects.sh` and `scripts/windows-link.ps1` in ttb). macOS: built on a Mac.
- bfazai's code compiles to objects for both. It was not linked or run on either.
- Calls through a COM table compile for Windows (`@indirect`). They were not run.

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
| Processes, pipes, socket, one wait for all | yes | no | no | M | winsys 3,764 |
| Screenshots, mouse, keys, windows | yes; window list on niri only | no | no | L | win32 2,991, macos 2,872 |
| Elements by name | yes | no | no | L | uia 1,608, ax 2,692 |
| Takeover, Esc | yes | no | no | M | takeover 2,267 |
| Agents: Claude, Codex, OpenCode | yes | no | no | M | agent 13,833 |
| Capsule, markers, prompt, tray | yes | no | no | L | winhud 28,747 with the windows and screens, cocoa 6,355 |
| Browser extension | yes, older than fazai's | no | no | S | extension 8,910 |
| Shortcuts, start at login, packages | binds to copy, systemd unit | no | no | M | |
| **Safety** | | | | | |
| A command can't approve, ask or use the tools | no: the socket checks the user only | no | no | M | proctree 491, ownproc 539, ipc 850 |
| What a command leaves running is ended | part: its process group | no | no | M | fazai-keeper |
| Settings changed from outside are asked about | no | no | no | S | |
| A command can't stand in for the browser | no | no | no | S | |
| **Windows** | | | | | |
| Conversations, Settings, Setup, light and dark | yes | no | no | M | |
| Plugins | no | no | no | M | ui/plugins 3,116 |
| Answers by keyboard | no: buttons and `ctl` | no | no | S | |
| Read the whole reply, select, copy | no | no | no | S | |
| Screen readers | no | no | no | M | |
| **Plugins** | | | | | |
| Lua subset | no | no | no | L | lua 8,766 |
| Permissions, folders, secrets, settings, zip, `plugin` commands | no | no | no | L | plugin 11,252 |
| Views, panels, full screens; PNG, JPEG, WebP, GIF, SVG | no | no | no | L | stage 3,578, canvas 1,478 |
| Browser, ttb, gallery, canvas, automations, notes | no | no | no | S once the rest is there: they are Lua | plugins 3,808 |
| HTML pages (off by default) | no | no | no | L | webview 3,598 |
| **Speech** (off by default) | | | | | |
| What is said, and when | no | no | no | S | speech 1,330 |
| The system's voice | no | no | no | M | system 1,980 |
| The local voice | no | no | no | M | local 1,064, and `fazai-voice` in Rust |

`speak_replies` is read from the settings and does nothing yet.

## Where the rules get in the way

- **Lua.** Blood's `pkg/lua` is Lua 5.1: no integers, `goto`, `utf8` or `global`. fazai's plugins are written for a subset of 5.5, so it can't run them as they are. Written here.
- **Pictures, zip.** `pkg/image`, `pkg/svg` and `pkg/zip` are plain Blood without C and without permissions, but "std only" excludes them. ttb uses such packages.
- **https for plugins.** `pkg/tls` says it isn't for production. `curl` is used for OpenCode's model list already.
- **HTML pages on Linux** need WebKitGTK, a C library with GTK. It would have to stay in a process of its own, loaded only when pages are on. Windows has WebView2 and macOS WebKit. Not tried yet on any of them.
- **The local voice** is a Rust program that fazai starts. bfazai can start the same one.

## Order

1. A build for the three on GitHub's machines, with the tests that need no desktop.
2. `sys/` for Windows and macOS: processes, socket, waiting, folders.
3. Safety on the three, before anything new can act.
4. Screen, input, windows, elements, takeover on Windows and macOS.
5. The capsule and the windows there.
6. Lua and permissions, then views, then the plugins that come with fazai. The rules for plugin folders are taken from fazai once its fixes are merged there; at bb197c8 `parity-system` still had 16 commits to go.
7. Speech.
8. HTML pages.
