# Reminders and "tell me when"

**Steps 1, 2 and 3 are built**, as the plugin [Reminders](./plugins.md#reminders). **Step 4, the agent starting by itself, is left out for safety**: a reminder
can only show, speak and open. What follows is the study as it was written before that. What came out differently: the agent has
no `snooze` tool, since the button and the phrase do; the agent's request as an action isn't offered, not even behind a button;
and a panel that opens something by itself only does so with `open_url`, `open_file` and `launch_app`.

A study of 26 December 2026, on bfazai 0.3.0 (6b63452). It asks how a plugin that comes with bfazai
could do *"remind me in five minutes"*, *"tell me when Codex is done"* and *"at six, open the timesheet"*.

**Answer: most of it works with today's plugin functions, if firing means a panel with buttons.** Speaking needs a small core
change. Opening something without a press needs a larger one. Starting the agent while nobody presses anything is the
risky part and should come last, off by default.

Marks: **[ran]** a throwaway plugin did it in `bfazai plugin test`, which has no daemon, screen or agent. **[source]** read in
the code. **[assumed]** neither.

## What is there today

| needed | today |
|---|---|
| Say it, without the agent | `fazai.phrase` with `remind me in {rest}`; what the Lua can't read goes on to the agent with `{ ask = said }` [ran] |
| Keep it over a restart | `fazai.store` [ran] |
| Notice that it is time | `fazai.every` with `os.time()` [ran] |
| Show it | `fazai.show` and `fazai.notify` work from a timer [ran] |
| Open something, or ask the agent | Refused from a timer. Allowed once the user presses a button in the plugin's panel, because `fazai.ask` also runs phrases [ran] |
| Speak it | No. The speaker ignores notices on purpose (`speech/speaker.blood:187`), and speech is off by default |
| Draw on the screen | `annotate` needs a turn and the pixels of a fresh screenshot, and is cleared when the turn ends [source] |
| Know that an agent in ttb is done | `ttb agents --json` has `status`, `pane`, `session_id` and `since_ms`. The ttb plugin already polls it every 5 seconds for its panel |
| Hear from a script | `bfazai plugin send ID TEXT` reaches the `message` event |
| A desktop notification | No code for one on any system |

**fazai has no scheduling either**, on `main` or `plugins-next`. Its plugin functions are the same, with the same limits: `fazai.every`
runs as an event there too. A plugin that needs only today's functions could be used in both. A new permission makes `plugin.json`
invalid in a program that doesn't know it, so new ones have to go into both.

## Recommended design

A plugin `reminders`, in Lua, with four tools (`add`, `list`, `cancel`, `snooze`) and phrases in English and Portuguese. The core gets
a few general functions and no scheduler of its own.

### Times

- *In 15 minutes* is kept as a moment. *At six* and *every weekday at nine* are kept as a local time, and the next moment is worked out
  from it, so they stay right when summer time or the time zone changes.
- One timer compares the saved moments with `os.time()`: every second when something is due within a minute, else every 15. It must
  not use one long `fazai.every`: that clock stops while a Linux or macOS computer sleeps [source, Blood's `std/rt/sys.blood`].
- The timer's work is wrapped in `pcall`, since five failures in a row remove a timer for good (`plugin/serve.blood:368`).
- Limits: 100 reminders, repeats at least 5 minutes apart, at most a year ahead.

### Conditions

Only things a program can tell for certain:

1. **An agent in ttb** is done, waits for you, or is gone. The plugin runs `ttb agents` itself, every 5 seconds, only while something
   waits for it. It remembers pane, `session_id` and `since_ms`, so that a new agent in the same pane isn't taken for the old one. If the
   agent is done already, it says so at once.
2. **A name a script sends**: `make; bfazai plugin send reminders build`. It can only fire a reminder that waits for that name.
3. Later: a file that appears or changes, in a folder the user allows.

A condition that hasn't come after 24 hours ends, and says so. "When this page changes" or "when the download on my screen finishes" is left out: it would
need the agent to look at the screen again and again, unwatched and at the user's cost.

### When it fires

| | what happens | when |
|---|---|---|
| Text, or a small screen saved with it | A **panel** that stays until closed, with *Done*, *10 more minutes* and the action's button. A panel never takes the keyboard; a full screen does | always |
| Speech | The text, once the microphone is closed | step 2 |
| URL, file, app, a saved Canvas screen, an automation | A button; without a press only if the user agreed to that | step 1; step 3 |
| A request to the agent | A button that starts it. The press is the user's, so it is an ordinary, watched request. While another one runs, it says to try again after it | step 1 |
| The same, by itself | See [Safety](#safety) | step 4, if at all |

Drawing at a place on the screen isn't offered: nobody knows what will be there. The panel takes its place, and an agent request can still
use `annotate`. Several that are due together share one panel, since a plugin has only one view.

### Restart, sleep and missed ones

- Due while bfazai or the computer was off: shown at the next start or wake-up, marked with the time it was meant for. All missed
  ones come in one panel.
- **A missed action never runs by itself.** It keeps its button.
- A repeating one that was missed several times shows once and goes on with the next time.
- Before anything acts by itself it is saved as *started*, and acts in a later event, since the store is written only when an event
  ends. One that is still *started* after a crash isn't repeated; it is shown as one that may not have run.
- bfazai can't wake a sleeping computer, and nothing fires while it isn't running. The documentation has to say
  so, and point to start at login.

### By voice

*"My reminders"*, *"cancel reminder two"*, *"cancel all reminders"*, *"ten more minutes"*, *"lembretes"*, *"cancela o lembrete dois"*: phrases, so they are quick and cost nothing.
The answer to a new one repeats what was understood, with the clock time: *"At 15:05: call Ana"*. Patterns must be narrow. `tell me {rest}` would take
requests meant for other plugins.

## Safety

**Who may create one.** Text on a screen or page must never do it, and the agent reads such text, so telling the agent is not enough.

- A phrase in the user's own words creates it without a question and without the agent.
- The agent's `add` tool **always asks**, also in Yolo mode, showing the full text, time, repeats, address or request. That
  isn't possible today: `approval = "always"` is skipped in Yolo mode (`needs_approval`, `brain.blood:878`).
- **There is a gap now.** `fazai.ask` goes through `Brain.ask`, which matches phrases (`brain_plugins.blood:204`). So a Canvas page the agent wrote could send
  *"remind me in…"* and create one as if the user had said it. A phrase needs to know who spoke. When it wasn't the user, it should pass the request on, and the tool asks.
- `plugin send` is open to the agent's own commands and is not asked about (`brain_admin.blood:18`). It may only fire, never create or change.
- What a condition brings along, such as an agent's last message, is shown as data. It is never spoken or added to a request.

**What it may do.** A yes to a reminder is a yes to showing it, not to the steps of its request. Every tool call asks as it does now.

**Acting while nobody watches** (steps 3 and 4) meets rules made for a user who just asked for something:

| today | why it is a problem | needed |
|---|---|---|
| Yolo mode asks nothing | commands would run unseen | such a turn counts as *Consequential* at least, and needs working takeover detection |
| A question takes the keyboard, and Enter allows it after half a second (`hud/hud.blood:372`) | **you are writing, press Enter, and have allowed a command** | such a question takes no keys; only its button or `ctl approve` allows |
| Any touch stops a phrase, or pauses the agent (`brain.blood:352`) | it would stop at once while you work | start only when your hands were still for 3 seconds; after 2 minutes leave the panel |
| Nothing knows on Linux or Windows whether the screen is locked | it would click and type at a lock screen | don't start unless a hand was seen in the last 10 minutes and the screen isn't known to be locked |
| A turn joins the conversation, or ends one older than 3 minutes (`begin_turn`) | your next request would go on with the reminder's | a conversation of its own, which leaves yours alone |

An unanswered question already ends as a no after two minutes, which is right here too.

## Core changes

Sizes are lines of Blood with tests, a rough guess. S and M are as in [parity.md](./parity.md).

| step | change | where | size |
|---|---|---|---|
| 1 | `approval = "lasting"`: asked in Yolo mode too, like `plugin_create` | `plugin/define.blood`, `brain_plugins.blood` | S, 40 |
| 1 | Who spoke: `by = "user"`, `"plugin"` or `"program"`, given to phrases | `brain.blood`, `brain_plugins.blood`, `plugin/manager.blood`, `serve.blood` | S, 100 |
| 1 | A plugin whose process died is started again, with growing pauses, and the user is told. Today it stays down until bfazai starts again (`plugin/manager.blood:605`), and reminders would fail in silence | `plugin/manager.blood` | S, 80 |
| 2 | `fazai.notify(text, { speak = true })` with a permission `speak`; `fazai.speech()` says whether it will be heard, so the answer can say *"your voice is off, I'll show it"*. A switch of its own under **Voice**, the same filter for private text, and it waits for the microphone | `speech/`, `config.blood`, `plugin/room.blood` | M, 250 |
| 3 | `fazai.wake(id)` with a permission `wake`: the plugin asks for a turn, and the daemon runs its handler like a phrase once the rules above allow. If a step would need a question, it stops and the button stays | `brain.blood`, `brain_plugins.blood`, `plugin/` | M, 350 |
| 4 | That handler may return `{ ask = "…" }`, with the rest of the table above | `brain.blood`, `hud/`, `safety/` | M, 400 |

Each also touches `docs/plugins-api.md`, `scripts/bundle.py`'s output, `plugin test` and `plugins/testdata/mock.lua`.

**Not needed:** a scheduler or clock timers in the core, cron rules, or a way for plugins to send each other events. The last would save one `ttb agents` poll, and is
worth it only when a second plugin wants it.

## Size and order

1. **Reminders with a panel**: the three small core changes and about 600 lines of Lua with 150 of tests, close to Automations. M in all. Useful alone, on every system.
2. **Speaking.** M. After this *"talk back to me"* is true.
3. **Opening things by itself.** M. After this *"in five minutes open…"* needs no press.
4. **The agent by itself.** M, and the most testing. Decide after using 1 to 3.

I would build 1 and 2 together: the first request in this study was to be told, not only shown.

## Risks

- **A reminder that doesn't come** is worse than none. Causes: bfazai not running, a crashed plugin, a damaged store (the plugin then doesn't load, `plugin/room.blood:737`), a
  save that failed (only logged today). Each has to be visible.
- **Misheard times.** *Fifteen* and *fifty* sound alike; the answer with the clock time is the only guard.
- **ttb's status** can be late or `unknown` for agents without its hooks. The panel should say what was seen, not more.
- **Texts are private**, but are saved in plain form and are on the screen when they fire, also while it is shared.

## Open questions

1. Should the agent's `add` ask when it is only a text? I say yes: a planted *"your bank called, ring this number"* needs no action to do harm.
2. Is a panel enough when you are away from the computer, or is a sound wanted when speech is off?
3. May *"open … in five minutes"* open without a press as soon as step 3 is there, or only for reminders marked so? I would let a phrase in the user's own words count as that yes.
4. Is 24 hours right for conditions?
5. Should fazai get the same plugin? It would need the same core changes there first, at least the two of step 1 that are about safety.

## Not tried

The prototype never met a real daemon, screen, voice, sleep or ttb event, nor Windows or macOS. To try first: a panel that appears over a full-screen app, a press on its button
followed by a moving hand (which stops a phrase), and a reminder that came due during sleep.
