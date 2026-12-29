# Plugins

Plugins run on Linux, Windows and macOS. [parity.md](./parity.md) says what was tried where.

A plugin adds something to bfazai: tools for the agent, phrases that run right away, and screens of its own. Plugins work the same with Claude Code, Codex and OpenCode.

![The Plugins page of the window, with the seven plugins that come with bfazai](./images/plugins.webp)

bfazai comes with seven. You can install others from a zip, or make your own, by hand or by asking for one.

## The ones that come with bfazai

| plugin | what it does |
|---|---|
| [Browser](#browser) | reads and acts in the active browser tab |
| [ttb](#ttb) | works with your coding agents and terminals in ttb |
| [Gallery](#gallery) | shows the files of a folder full screen, to review by voice |
| [Canvas](#canvas) | shows a screen the agent makes for you |
| [Automations](#automations) | runs saved steps again without the agent |
| [Notes for apps](#notes-for-apps) | remembers how you want things done in an app |
| [Reminders](#reminders) | reminds you at a time, or when an agent in ttb is done |

They are ordinary plugins. They use the same functions and permissions as any other, so you can copy the source of one, from [`plugins/`](../plugins), as a starting point. The one exception is Browser, whose tools are part of bfazai itself.

Say a phrase as your whole request. Upper case, accents and punctuation don't matter. A phrase runs without the agent and uses no tokens. A longer request that only contains the phrase goes to the agent as usual.

### Browser

bfazai's browser extension as a plugin. Turn it off and the agent no longer has the `browser_*` tools.

### ttb

[ttb](https://github.com/nathabonfim59/ttb) is a terminal workbench for coding agents. This plugin needs the `ttb` command.

| say | |
|---|---|
| “what are my agents doing” / “o que meus agentes estão fazendo” | each agent, its folder, and what it asks |
| “which agents need me” / “quais agentes precisam de mim” | only those that wait for you |
| “go to the agent that needs me” / “mostra o agente que precisa de mim” | brings the one that has waited longest to the front in ttb |
| “follow my agents” / “acompanhar meus agentes” | a panel that stays up to date, and a line in the capsule when one starts to wait for you |
| “stop following my agents” / “parar de acompanhar os agentes” | closes the panel |
| “list my workspaces” / “liste meus workspaces” | the workspaces with their number of tabs |

For the rest, ask in your own words: *“Have Codex fix the login redirect in its own worktree”*, *“Tell the agent in the api folder yes”*. The agent can read panes and wait for them. Typing, pressing keys, running a line, opening a pane and starting an agent ask you every time, with the pane and the exact text. Closing panes or tabs asks every time too, and says what is in them. It can't stop ttb's server or remove a workspace or worktree.

With ttb 0.3.2 or newer it also arranges: *“Put the api tabs in a blue group”*, *“Move this pane into its own tab”*, *“Bring back the tab I closed”*. It makes, colors, moves, folds and removes groups, renames, moves and reopens tabs, and moves, swaps and resizes panes. This follows your approval setting. Bringing a tab to the front never asks.

It works on the other machines that ttb knows as well: *“What are my agents on devbox doing?”* It asks once for each machine, also in yolo mode, and that holds until bfazai starts again. From then on it can read the terminals there, and what it asks names the machine. Starting an agent in a worktree works on this machine only. Plugins don't get the address of your SSH agent (`SSH_AUTH_SOCK`): a machine whose key is only there needs `IdentityAgent` in `~/.ssh/config`.

### Gallery

Shows the files of a folder, or a list of files, in a screen of its own.

| say | |
|---|---|
| “show me the files in downloads” / “mostra os arquivos em downloads” | all of them side by side |
| “show me the images in pictures/checkout” / “mostra as imagens em imagens/checkout” | only the images |
| “show me the latest files in downloads” / “mostra os últimos arquivos em downloads” | the newest first |

These run without the agent. It understands the usual folders by name, a folder inside one of them, and a full path. For anything finer, ask: *“Show me the PDFs and Markdown in Documents, with subfolders, newest first”*.

One file is shown large, beside its name, size, date, your notes and buttons. Images, text, Markdown and code are shown as they are. A video, a PDF or an archive is a card with its details. **Open in its app** opens any of them in the app you normally use, and closes the gallery. While it is open:

| say | |
|---|---|
| “next”, “back”, “first”, “last” / “próximo”, “voltar”, “primeiro”, “último” | move |
| “go to seven” / “vá para o sete” | go to a file by number or title |
| “show all” / “mostrar todos” | the overview; click a file to open it |
| “this one” / “esse” | back to one file |
| “open it” / “abrir no aplicativo” | opens the file in its default app |
| “I like this one”, “reject this one” / “gostei desse”, “rejeita esse” | your verdict |
| “note make the title bigger” / “anota deixar o título maior” | a note on this file |
| “summary” / “resumo” | what you decided |
| “close” / “fechar” | close it |

The arrow keys and the mouse work too, and Esc closes it. *“Open the gallery”* brings the last review back.

The agent knows which file is in front of you, so *“make this one's title bigger”* works. It also gets your notes and verdicts. It can look at a PNG or JPEG; of other files it gets the path.

- It reads Documents, Downloads, Desktop, Pictures, Videos, Music and Designs in your home folder, or their Portuguese names. In its [settings](#settings) you choose which: take out the ones it shouldn't see, or add *~/Work/designs* and say *“show me the files in designs”*. For any other folder it asks you once and remembers the answer.
- There you also choose whether it opens with the overview or one file, the order, and how many levels of subfolders it includes.
- It shows 300 files at a time and the first 400 lines of a text. When something is left out, the screen says so.

### Canvas

Lets the agent make a screen for you: *“Show me these three designs side by side with their pros and cons”*. It arranges images, texts, figures, progress and buttons. Pressing a button sends your choice to the agent.

![A page the agent made: 13 pull requests, what it recommends for each, and buttons to merge, wait or close](./images/canvas-prs.webp)

| say | |
|---|---|
| “save this screen as pricing” / “salva essa tela como preços” | keeps it |
| “open screen pricing” / “abre a tela preços” | shows it again, without the agent |
| “my screens” / “minhas telas” | the names of the saved ones |
| “delete screen pricing” / “apaga a tela preços” | deletes one |
| “close” / “fechar” | closes it |

A saved screen shows what it showed when it was made. It doesn't fetch anything new.

With [HTML screens](#html-screens) on, the agent can also write a page of its own, for a chart, a prototype or something you can try.

### Automations

When the agent did something you'll want again, say *“save this as an automation”*. It writes down the steps and you see every one of them before they are saved. After that, saying the phrase runs the steps without the agent.

| say | |
|---|---|
| “run weekly report” / “rodar relatório semanal” | runs the automation with that name |
| “run search music with Daft Punk” / “rodar buscar música com Daft Punk” | the same, for one that needs a word from you |
| “my automations” / “minhas automações” | shows them all; click one to run it |
| “let the agent finish” / “deixa o agente terminar” | after a step failed, hands the rest to the agent |

An automation can have phrases of its own, such as “search music for {query}”. A phrase that is too general, such as “open {name}”, is refused, because it would take ordinary requests.

A step can open an address or an app, bring a window to the front, click or fill something by its name, press keys, type, wait for a window or an element, pause, say or show something, or run a command. One step can be left to the agent, when it needs judgement.

- It looks for the window and the button before it acts. When it doesn't find them within the time limit, 10 seconds unless the step says otherwise, it stops and tells you which step failed.
- Clicks at a position on the screen can't be saved, because they would land on whatever is there later.
- When you say no to a step, it stops there. It isn't handed to the agent.
- Approvals work as always. Commands ask every time, and steps that send, delete or buy follow your **Ask before** setting.
- It doesn't fill password fields. Typed text is saved as you see it, so don't put a secret into a step.

### Notes for apps

Tell bfazai once how you want things done in an app or on a site.

| say | |
|---|---|
| “in Gmail always sign as Ana” / “no Gmail sempre assine como Ana” | saves a note |
| “add a note for Slack saying write in English” / “adicione uma nota para o Slack dizendo escreva em inglês” | the same in other words |
| “my notes” / “minhas notas” | shows them |
| “remove note one for Gmail” / “apague a nota um do Gmail” | removes one |
| “forget the notes for Gmail” / “esqueça as notas do Gmail” | removes all of an app |

The notes go to the agent with every request, and it decides which ones apply. You can keep notes for 10 apps, 5 for each, 200 characters at most. They are preferences: a note never skips an approval. The agent can also save one when you ask it to, and you see the note first.

### Reminders

Tells you something later, in a small panel that stays until you put it away.

<img src="images/reminder.webp" width="640" alt="Typing “remind me in 8 seconds to call Ana” into the capsule, its answer “In 8 seconds: Call Ana”, and the panel 8 seconds later with the buttons Done and 10 more minutes">

| say | |
|---|---|
| “remind me in five minutes to call Ana” / “me lembra em cinco minutos de ligar para a Ana” | a time from now |
| “remind me tomorrow at 9 to pay rent” / “me lembra amanhã às 9 de pagar a conta” | a time of the day |
| “remind me every weekday at 9 to stand up” / “me lembra todo dia às 8 de tomar o remédio” | again and again, at least 5 minutes apart |
| “tell me in 15 minutes”, “set a timer for ten minutes” / “timer de dez minutos” | only that it is time |
| “in five minutes open example.com” / “daqui a cinco minutos abre example.com” | opens an address, or a file by its path, then |
| “tell me when Codex is done” / “me avisa quando o Codex terminar” | waits for an agent in ttb, for a day at most |
| “my reminders” / “meus lembretes” | the list, with their numbers |
| “cancel reminder two”, “cancel all reminders” / “cancela o lembrete dois” | |
| “done”, “ten more minutes” / “feito”, “mais dez minutos” | while the panel is open |

- The answer repeats the time it understood. *“At 3”* is the next 3 o'clock, and *“tomorrow at 3”* is in the afternoon.
- What the phrases can't read goes to the agent, which can set one too: also to open an app, or for when a script runs `bfazai plugin send reminders NAME`. **The agent's reminders ask you every time, in yolo mode too**, because it also reads pages and screens, which must never set one.
- To hear them, turn on **Read reminders and plugins aloud** under **Voice**.
- Asking for something to be opened at a time is your yes to opening it then, [if you are there](#what-turning-one-on-means). Otherwise the panel says why it wasn't opened and keeps the button.

  <img src="images/reminder-opens.webp" width="640" alt="example.com in Firefox, opened by a reminder, with the reminder's panel in the corner saying Opened">
- **Nothing comes while bfazai isn't running or the computer sleeps.** What was missed is shown afterwards with its time, and opens nothing by itself. Let bfazai start with your computer if you rely on this.
- bfazai can't start the agent at a time, or watch the screen, a page or a download for you.
- The texts are kept in the plugin's store, unencrypted.

## Installing one

```
bfazai plugin install video-maker.zip
```

bfazai shows what the plugin asks for and asks whether to turn it on. Until you say yes it does nothing.

```
bfazai plugin list
bfazai plugin info video-maker
bfazai plugin on video-maker
bfazai plugin off video-maker
bfazai plugin remove video-maker
```

The ones that come with bfazai can be turned off, but not removed.

You can do all of this but the install without a terminal too: on the **Plugins** page of bfazai's window.

## What turning one on means

A plugin can do nothing outside itself unless its list says so. The list is in plain words: which sites it reaches, which commands it runs, which folders it reads or changes, which of bfazai's tools it uses. Turning it on means yes to that whole list.

- What is on the list happens **without asking again**. If the list says it runs `ffmpeg -i`, it can run that at any time while it is on.
- bfazai's own tools still ask as they do for the agent. A plugin that clicks **Send** follows your approval setting, and `run_command` asks every time. Yolo mode turns these questions off, except those about something that stays: installing a plugin, letting one read another folder, and a reminder that the agent sets.
- A plugin with *“Open apps, links and files by itself at a later time”* on its list can do that without you asking just then. It only opens things: it can't click, type, run commands or start the agent. It waits until your hands were still for 3 seconds, and does nothing when nobody touched the computer for 10 minutes, when takeover can't be detected, or, on Windows and macOS, when the screen is locked. A step that would need your yes isn't done. Touching anything stops it.
- When you touch the mouse or keyboard, or press Esc, what the plugin is doing for your request stops.
- A plugin's tools can also ask first, and then you see what they are about to do. The text in that question comes from the plugin. The last line, with the tool's name and what it was given, comes from bfazai.
- Every plugin that is on can see what you ask bfazai and what it answers.
- An update that asks for more is turned off until you agree again.

Only install plugins from people you trust. The list limits what one can reach, not what it does with it: a plugin that may read a folder and reach a site can send that folder to that site.

## Settings

A plugin can have settings of its own. You find them [with the plugin](#installing-one) in bfazai's window, or in a terminal:

```
bfazai plugin settings gallery                              # all of them, with what each accepts
bfazai plugin settings gallery sort newest
bfazai plugin settings gallery sort --reset                 # back to the default
bfazai plugin settings gallery folders add ~/Work/designs
bfazai plugin settings gallery folders remove ~/Downloads
```

A change counts at once. Your settings stay when a plugin is updated or turned off, and go when you remove it.

**A list of folders or files is also what the plugin may use.** Putting a folder in it lets the plugin use everything inside. Taking it out ends that, unless another folder you allow contains it. bfazai refuses folders that keep keys or passwords, and the others [no plugin gets](#folders).

## Folders

You can switch off any folder a plugin asks for and leave the rest on. It then can't reach that folder in any way, and this stays when the plugin is updated. Two things to know: a command you allowed the plugin to run can still read what any program of yours can, and a folder you add yourself inside one that is off does count.

A plugin can ask to read a folder that isn't on its list, for example when you say *“show me the files in ~/Work/designs”*. Some ask to change files too: that is a separate question, which says **read AND CHANGE**. You see the folder's name, and a yes counts from then on, for every file in it. It is asked in yolo mode too. The same goes for a [command that asks bfazai for more](../README.md#commands), and for a `plugins.json` that something else changed. A plugin can never ask for your whole home folder, for system folders or hidden ones, or for places where keys, passwords and browser profiles are kept.

Turning a plugin on agrees to the folders on its list. If one of them leads somewhere else than its name says, the question tells where. If other programs keep their settings in one, such as `~/.config/app`, it says that too, since there may be passwords among them. Places of keys, passwords and browser profiles, bfazai's own folders, your whole home folder and the root of a disk can't be on the list: such a plugin can't be installed, and nothing you answer changes that.

What you agree to is the folder itself, not its name. If the name leads somewhere else later, through a link or a drive letter for example, it gives nothing until you agree again: switch the folder off and on, or turn the plugin off and on. A folder that isn't there yet is agreed to as the one bfazai makes there. The same goes for another folder put in its place. The plugins that come with bfazai are on without a question, so bfazai asks at its start when one of their folders leads somewhere else than its name says. After a no that folder is switched off. On disks that don't number their files for good, such as USB sticks with FAT and network disks, bfazai can only go by the path, and nothing notices another folder with the same path. A single file is the one with that name in that same folder, since programs replace a file each time they save it. A link in its place gives nothing. bfazai looks at where a folder really is when you agree and each time the plugin uses it, so another way of writing a private folder doesn't open it. A hard link is the one exception: it is the same file under a second name, and nothing tells the two apart. Opening a file in its app, and showing a picture in a plugin's screen, go by the path until the last moment, so another program of yours that exchanges the file right then can still change what you see.

Some files a plugin never writes, also in a folder it may change, because they run without you starting them: programs in the folders of `PATH`, bfazai's own program and what belongs to it, `.desktop` files, the profile and modules of PowerShell, the startup files of shells, and folders such as `~/.config/autostart`, `~/Library/LaunchAgents` and the Start menu of Windows.

**Letting a plugin change a project includes what your tools run there**, such as `.git/hooks`, an `.envrc`, a `Makefile` or the tasks of an editor. bfazai doesn't hold those back, since they are part of the project. Give a plugin that writes only the folder it needs.

Type and read these paths as your system writes them: `~\Work` on Windows, `~/Work` elsewhere. Windows takes both.

```
bfazai plugin folder video-maker                       # its folders, and which are on
bfazai plugin folder video-maker off ~/Videos/clips    # one it asks for; on switches it back on
bfazai plugin folder video-maker add ~/Work/clips      # to read; --write also lets it change and delete
bfazai plugin folder video-maker remove ~/Work/clips
```

If a plugin needs a folder that is off, it can ask you again, and a yes switches it back on.

## Secrets

A plugin that needs an API key names it in its list. You set the value:

```
bfazai plugin secret video-maker VIDEO_API_KEY
```

A plugin can't see another plugin's secrets. When a value turns up in what a plugin says or answers, you and the agent see `•••` instead. The agent never needs the value, so don't say it or type it in a request.

## Making one

### By voice

Work something out with the agent first. When it does what you want, say *“make a plugin out of this”*. The agent writes the plugin, and you are asked, with everything it wants to be allowed, before it is installed.

### By hand

A plugin is a folder with two files: `plugin.json`, which says what it is and what it needs, and `main.lua`, which says what it does. `bfazai plugin new my-plugin` starts one. The language is Lua 5.1 with parts of the newer ones. Plugins written for fazai run in bfazai too, with [a few exceptions](./plugins-api.md#the-language).

```
bfazai plugin check my-plugin
bfazai plugin test my-plugin
bfazai plugin install --link my-plugin
bfazai plugin pack my-plugin
```

`check` says what is wrong with it. `test` tries it without a screen or an agent, with steps you type or keep in its `test.txt`: see [testing](./plugins-api.md#bfazai-plugin-test). `--link` uses the folder where it is, and loads it again when you change a file. `pack` makes the zip to share.

The [plugin reference](./plugins-api.md) has everything it can use.

## HTML screens

Plugins and the agent can also show pages they wrote in HTML. This is off by default. Turn on **Custom HTML screens** in Settings. On Linux it needs WebKitGTK 6 and gtk4-layer-shell, on Arch the packages `webkitgtk-6.0` and `gtk4-layer-shell`. On Windows it needs the WebView2 Runtime, which most computers have. On macOS there is nothing to install. Without them everything else keeps working, and plugins can use bfazai's own blocks.

A page comes from the agent or from a plugin, not from bfazai, and it can draw anything, also something that looks like bfazai. So:

- **Approvals only ever appear in bfazai's capsule.** A page that asks you to approve something, or for a password, isn't bfazai.
- A page can't use the network, open links, read your files or keep anything. It can only load files from its plugin's own folders and exchange messages with its plugin, which has the permissions you gave it and no more.
- Esc always closes a page.
- A page can start a request to the agent only if its plugin may, and once in 10 seconds.

## Example: a video service

Say you make videos with a service that has an API: you send a prompt, wait a few minutes and download the result. This plugin does that. It adds a tool for the agent, follows the job in a panel, and has one phrase to save the video.

The service here is made up. For a real one, change the address and the names of the fields.

`plugin.json`:

```json
{
  "id": "video-maker",
  "name": "Video maker",
  "version": "1.0.0",
  "api": 1,
  "description": "Makes short videos from a prompt",
  "permissions": {
    "http": ["api.example.com"],
    "secrets": ["VIDEO_API_KEY"],
    "write": ["~/Videos/clips"],
    "ui": true
  }
}
```

`main.lua`:

```lua
local API = "https://api.example.com/v1/videos"

local function request(req)
  local key = fazai.secret("VIDEO_API_KEY")
  if not key then error("Set VIDEO_API_KEY first, with bfazai plugin secret", 0) end
  req.headers = { Authorization = "Bearer " .. key }
  local r = fazai.http(req)
  if r.status >= 300 then error("The video service answered " .. r.status, 0) end
  return r
end

local function panel(job, text, tone)
  fazai.show {
    id = "job",
    mode = "panel",
    layout = "stack",
    title = "Video",
    hint = job.url and "Say “save the video”" or nil,
    items = {
      { kind = "text", text = job.prompt },
      { kind = "text", text = text, tone = tone },
    },
  }
end

-- Asks the service every 3 seconds, until the job is over.
local function follow()
  fazai.every(3, function()
    local job = fazai.store.get("job")
    if not job or job.url then return false end
    local now = fazai.json.decode(request({ url = API .. "/" .. job.id }).body)
    if now.status == "done" then
      -- The address has to be on a site that plugin.json lists.
      job.url = now.url
      fazai.store.set("job", job)
      panel(job, "Ready", "ok")
      fazai.notify("Your video is ready")
      return false
    elseif now.status == "failed" then
      fazai.store.set("job", nil)
      panel(job, "It failed: " .. tostring(now.error), "warn")
      return false
    end
    panel(job, (now.progress or 0) .. "%", "accent")
  end)
end

fazai.tool {
  name = "make",
  title = "Starting a video",
  description = "Make a short video from a prompt. It costs money. Returns at once: the user sees the progress in a panel.",
  params = {
    prompt = { type = "string", description = "What the video shows", required = true },
    seconds = { type = "integer", description = "Length, 1 to 10. 5 if left out" },
  },
  approval = "always",
  detail = function(args)
    return "Make a video of " .. (args.seconds or 5) .. " seconds:\n" .. args.prompt
  end,
  run = function(args)
    local r = request {
      url = API,
      json = { prompt = args.prompt, seconds = args.seconds or 5 },
    }
    local job = { id = fazai.json.decode(r.body).id, prompt = args.prompt }
    fazai.store.set("job", job)
    panel(job, "Started", "accent")
    follow()
    return "Started. The user will see when it is ready."
  end,
}

fazai.phrase {
  match = { "save the video", "salvar o vídeo", "salva o vídeo" },
  run = function()
    local job = fazai.store.get("job")
    if not job then return "There is no video yet" end
    if not job.url then return "The video isn't ready yet" end
    local name = os.date("%Y-%m-%d %H.%M.%S") .. ".mp4"
    request { url = job.url, save_to = "~/Videos/clips/" .. name, timeout = 300 }
    fazai.store.set("job", nil)
    fazai.close("job")
    return "Saved to Videos/clips/" .. name
  end,
}

-- A job that was running when bfazai stopped is followed again.
if fazai.store.get("job") then follow() end
```

Then:

1. Put both files in a folder and zip it.
2. `bfazai plugin install video-maker.zip`, and answer yes
3. `bfazai plugin secret video-maker VIDEO_API_KEY`
4. Say *“make a video of a paper boat in the rain”*.

## Example: another program talks to a plugin

Any program on your computer can send a plugin a text and get an answer. Here a render script tells bfazai when it is done, and you can ask for the list later.

`plugin.json`:

```json
{
  "id": "renders",
  "name": "Renders",
  "version": "1.0.0",
  "api": 1,
  "description": "Tells you when a render is done"
}
```

`main.lua`:

```lua
fazai.on("message", function(e)
  -- What comes from outside is checked before it is used.
  local ok, m = pcall(fazai.json.decode, e.text)
  if not ok or type(m) ~= "table" or type(m.file) ~= "string" then
    return "error: send {\"file\": \"name\"}"
  end
  local done = fazai.store.get("done") or {}
  table.insert(done, 1, m.file)
  done[21] = nil
  fazai.store.set("done", done)
  fazai.notify("Render done: " .. m.file)
  return "ok"
end)

fazai.phrase {
  match = { "which renders are done", "quais renders terminaram" },
  run = function()
    local done = fazai.store.get("done")
    return done and table.concat(done, "\n") or "None yet"
  end,
}
```

The last line of the render script:

```
bfazai plugin send renders '{"file": "scene-12.mp4"}'
```

It prints `ok`.

## Example: a page of its own

A board with the videos of the same service. The page draws and the Lua code calls the API, so the key never gets to the page. Without HTML screens it shows a plain list.

`plugin.json`:

```json
{
  "id": "video-board",
  "name": "Video board",
  "version": "1.0.0",
  "api": 1,
  "description": "Shows your videos on a board",
  "permissions": {
    "http": ["api.example.com"],
    "secrets": ["VIDEO_API_KEY"],
    "ui": true,
    "html": true,
    "ask": true
  }
}
```

`main.lua`:

```lua
local function videos()
  local key = fazai.secret("VIDEO_API_KEY")
  if not key then error("Set VIDEO_API_KEY first, with bfazai plugin secret", 0) end
  local r = fazai.http {
    url = "https://api.example.com/v1/videos",
    headers = { Authorization = "Bearer " .. key },
  }
  if r.status ~= 200 then error("The video service answered " .. r.status, 0) end
  return fazai.json.decode(r.body).videos
end

fazai.phrase {
  match = { "open the video board", "abrir o quadro de vídeos" },
  run = function()
    if fazai.html() then
      fazai.show { id = "board", title = "Videos", html = fazai.read(fazai.plugin_dir .. "/board.html") }
      return
    end
    local items = {}
    for i, v in ipairs(videos()) do
      items[i] = { kind = "text", title = v.prompt, text = v.status }
    end
    fazai.show { id = "board", title = "Videos", layout = "stack", items = items }
  end,
}

fazai.on("view", function(e)
  if e.kind ~= "message" then return end
  if e.data.want == "videos" then
    local ok, list = pcall(videos)
    fazai.post("board", ok and { videos = list } or { error = tostring(list) })
  elseif type(e.data.again) == "string" then
    fazai.ask("Make this video again: " .. e.data.again)
  end
end)
```

`board.html`:

```html
<!doctype html>
<style>
  body { font: 16px system-ui; margin: 48px; color: #eee; background: #16161a }
  main { display: grid; grid-template-columns: repeat(auto-fill, minmax(240px, 1fr)); gap: 16px }
  article { padding: 16px; border-radius: 12px; background: #24242b }
</style>
<button id="refresh">Refresh</button>
<main></main>
<script>
  const main = document.querySelector("main")
  const refresh = () => fazai.send({ want: "videos" })

  fazai.onmessage = (data) => {
    if (data.error) return main.replaceChildren(data.error)
    main.replaceChildren(...data.videos.map((video) => {
      const card = document.createElement("article")
      const again = document.createElement("button")
      again.textContent = "Make again"
      again.onclick = () => fazai.send({ again: video.prompt })
      card.append(video.prompt, document.createElement("br"), video.status, document.createElement("br"), again)
      return card
    }))
  }
  document.querySelector("#refresh").onclick = refresh
  refresh()
</script>
```

## Limits

- **Nothing listens in the background.** A plugin only hears what you say after you press your talk key, as with any request. There is no wake word.
- One plugin does one thing at a time.
