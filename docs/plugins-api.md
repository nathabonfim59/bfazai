# Plugin reference

The functions of plugins are in a table called `fazai`, so that a plugin can be for both programs.

What a plugin contains and everything it can call. For installing and using plugins, see [Plugins](./plugins.md).

A plugin is a folder, or a `.zip` of one, with a `plugin.json` and Lua code. The files may be at the root of the zip or inside one folder.

## plugin.json

```json
{
  "id": "video-maker",
  "name": "Video maker",
  "version": "1.0.0",
  "api": 1,
  "description": "Makes short videos from a prompt",
  "author": "Ana",
  "main": "main.lua",
  "permissions": {
    "http": ["api.example.com"],
    "commands": ["ffmpeg -i"],
    "secrets": ["VIDEO_API_KEY"],
    "write": ["~/Videos/fazai"],
    "tools": ["open_url", "screenshot"],
    "ui": true
  },
  "settings": [
    { "key": "pictures", "type": "paths", "label": "Pictures to start from", "access": "read", "default": ["~/Pictures"] },
    { "key": "seconds", "type": "slider", "label": "Length", "min": 1, "max": 10, "default": 5, "unit": "s" }
  ]
}
```

- `id`: 2 to 32 of `a-z`, `0-9` and `-`, starting with a letter. `api` is `1`. `main` defaults to `main.lua`. Unknown fields are an error.
- Nothing is allowed unless `permissions` names it. The user sees the whole list in plain words before the plugin is turned on. An update that asks for more is turned off until the user agrees again.
- `settings` are what the user can change, see [Settings](#settings).
- `"folders": true` offers the user to add folders to a plugin that lists none, because it asks for them with `fazai.allow`.

| Permission | Allows |
| --- | --- |
| `http` | Requests to these exact hosts, over https. `*.example.com` allows its subdomains. A host may have a port. `http://localhost:PORT` and `http://127.0.0.1:PORT` can be listed for programs on this computer. A redirect to a host that isn't listed is refused. |
| `commands` | Running these programs. Each entry is the start of a command, split at spaces: `ffmpeg -i` allows `{"ffmpeg","-i",…}` only. No shell is involved, and shells, `sudo` and interpreters (`sh`, `bash`, `python`, `node`, …) can't be listed. For anything else, call the `run_command` tool, which asks the user. |
| `secrets` | Reading these values, which the user sets with `bfazai plugin secret <id> <NAME>`. |
| `read`, `write` | Files under these folders. `write` includes `read`. Links that lead out are refused. Write the paths with `/`: that works on every system. A full path such as `/mnt/films` or `D:/Films` gives nothing on a system that doesn't have it. `.` and `..`, the root of a disk and the whole home folder aren't accepted, nor are places of keys, passwords and browser profiles, or a folder that holds one, such as `~/.config`. The settings of another program, such as `~/.config/app`, are accepted, and the user is told. What the user agrees to is where the folder is at that time: if it leads somewhere else later, it gives an error until they agree again. The plugin's own data folder is always allowed. The user can switch any of them off, so handle the error. For folders the user should choose, use a [setting](#settings) of type `paths` instead. |
| `tools` | Calling these bfazai tools with `fazai.call`. `"*"` allows all of them, those of other plugins too. `plugin:notes` allows the tools of the plugin `notes`. Approvals and takeover work as for the agent. |
| `ui` | Showing views. |
| `html` | Showing its own HTML pages, with `ui`. The user also has to turn on *Custom HTML screens* in the settings; it is off by default. |
| `speak` | Having `fazai.notify` read aloud, when the user turned that on. |
| `wake` | Opening apps, links and files later, with [`fazai.wake`](#opening-something-later). |
| `ask` | Starting a request to the agent with `fazai.ask`, after the user did something in this plugin's view. |

The plugins that come with bfazai use this same file, the same permissions and the same functions as any other. The one exception is `browser`, whose tools are part of bfazai itself.

## Settings

A plugin declares its settings in `plugin.json`, and the user changes them in bfazai's settings or with `bfazai plugin settings`. bfazai draws the control, checks the value and keeps it. The plugin reads it:

```json
"settings": [
  { "key": "photos", "type": "paths", "label": "Photos", "hint": "Where to look for pictures",
    "access": "read", "default": ["~/Pictures"] },
  { "key": "order", "type": "choice", "label": "Order", "default": "name",
    "choices": [{ "value": "name", "label": "Name" }, { "value": "newest", "label": "Newest first" }] },
  { "key": "count", "type": "slider", "label": "Pictures at a time", "min": 1, "max": 12, "default": 6 },
  { "key": "pause", "type": "number", "label": "Change every", "min": 5, "default": 30, "unit": "s" },
  { "key": "titles", "type": "toggle", "label": "Show the names", "default": true },
  { "key": "heading", "type": "text", "label": "Heading", "default": "Photos" }
]
```

```lua
local function wall()
  local found = {}
  for _, folder in ipairs(fazai.settings.get("photos")) do
    -- One of them may be gone, or empty.
    local ok, list = pcall(fazai.list, folder)
    for _, f in ipairs(ok and list or {}) do
      if f.name:lower():find("%.png$") or f.name:lower():find("%.jpe?g$") then
        found[#found + 1] = { path = folder .. "/" .. f.name, name = f.name, modified = f.modified }
      end
    end
  end
  if fazai.settings.get("order") == "newest" then
    table.sort(found, function(a, b) return a.modified > b.modified end)
  end
  local items = {}
  for i = 1, math.min(#found, fazai.settings.get("count")) do
    items[i] = { kind = "image", path = found[i].path, title = fazai.settings.get("titles") and found[i].name or nil }
  end
  if #items == 0 then items[1] = { kind = "text", text = "No pictures. Choose folders in the settings of this plugin" } end
  fazai.show { id = "wall", title = fazai.settings.get("heading"), layout = "grid", items = items }
end

fazai.phrase { match = "show my photo wall", run = wall }
fazai.on("settings", function() if fazai.view() then wall() end end)
```

| `type` | Value in Lua | Its own fields |
| --- | --- | --- |
| `toggle` | true or false | |
| `number` | a number | `min`, `max`, `step` (1 if left out), `unit` |
| `slider` | a number | the same; `min` and `max` are needed |
| `text` | one line, 500 characters at most | |
| `choice` | the `value` of one of them | `choices`: 2 to 20 of `{ "value", "label" }` |
| `paths` | a list of full paths | `access`, `files` |

- `key` is 1 to 32 of `a-z`, `0-9` and `_`. `label` is needed; `hint` is a short line below it. `number`, `slider` and `choice` need a `default`; without one a toggle is off, a text or list is empty. A number is a whole number of steps from `min`, or from 0. At most 24 settings.
- `fazai.settings.get(key)` gives the present value, always one that fits, and raises for a key that isn't declared. It works everywhere, also while `main.lua` loads; but read a setting when you use it, since it can change. There is no way to change one from Lua. For what the plugin itself remembers, use `fazai.store`.
- A change doesn't load the plugin again. It sends the event `settings` with the `key`, and phrases from a `match` function are asked for again.
- Values stay when the plugin is updated or turned off. One that no longer fits what you declare counts as the default. New or changed settings don't turn the plugin off, except what is said next about paths.

### Paths are permissions

A setting of type `paths` is a list of folders, or of files with `"files": true`. `access` is what the plugin may do with what is in it: `"read"`, which is the default, `"write"`, which includes reading and deleting, or `"none"`, when the plugin only needs the words.

- The list is the access: a folder with all that is in it, a file alone. Don't repeat the paths in `permissions`. When the user takes a path out, the access ends at once, also for a call that is under way, unless another folder the plugin may use holds it.
- The `default` paths are permissions like any other: the user sees them before turning the plugin on, and an update with new ones, or with more `access`, is turned off until the user agrees. They count in the 64 entries permissions can have. A default folder that isn't there yet is fine.
- What the user adds is checked as a folder of `fazai.allow` is, and must be there. If it later leads somewhere else, it gives no access until the user takes it out and adds it again. A path that is gone stays in the list, so handle errors for each one.
- A list has 50 paths at most.

## The language

Lua 5.1, run inside bfazai, with `utf8` and the escapes `\x41`, `\u{e9}` and `\z` of newer versions added. The libraries are `string` (with patterns), `table`, `math`, `utf8`, and from `os` only `time`, `date` and `clock`. `require("name")` loads `name.lua` from the plugin; `require("lib.name")` loads `lib/name.lua`.

What surprises people:

- There is one kind of number: `7 / 2` is `3.5`; write `math.floor(7 / 2)` where a newer Lua has `7 // 2`. There are no operators for bits, no `goto`, no attributes (`<const>`, `<close>`) and no `global`. It is `unpack`, not `table.unpack`.
- Plugins for fazai written with those have to be changed to run here. A plugin written for this Lua also runs in fazai if it keeps to `math.floor`, never assigns to the variable of a `for` loop, and starts with `local unpack = unpack or table.unpack` when it needs that.
- `string.lower`, `upper` and the classes of patterns (`%a`, `%w`) only know the letters a to z; `("É"):lower()` is still `É`. The phrases of `fazai.phrase` ignore accents by themselves. To compare other text, replace the accented letters you expect with `gsub`, or list both spellings.

Not there: `io`, `load`, `loadstring`, `loadfile`, `dofile`, `debug`, `package`, `string.pack`, coroutines, the rest of `os`, and bytecode.

One plugin runs one thing at a time. A call may take 50 million steps and 64 MB; loading a plugin may take 5 seconds and can't use `fazai.http`, `fazai.run` or `fazai.call`.

## Registering

These run while `main.lua` loads.

### fazai.tool(def)

Adds a tool the agent can use, whichever agent is selected.

```lua
fazai.tool {
  name = "make",                      -- the agent sees video_maker_make
  description = "Make a short video from a prompt. Returns the file's path.",
  params = {
    prompt = { type = "string", description = "What to show", required = true },
    seconds = { type = "integer", description = "Length, 1 to 10" },
  },
  title = "Making a video",           -- what the capsule shows; or function(args) return "…" end
  approval = "always",                -- "always", "lasting", "consequential" or "never" (default)
  detail = function(args) return args.prompt end, -- shown when asking; required with an approval
  run = function(args)
    return "Saved to …"               -- text for the agent, or nil, or { text = "…", image = "path.png" }
  end,
}
```

- The agent sees the plugin's id with `_` for `-`, then `_`, then `name`. `name` is `a-z`, `0-9` and `_`. A name that starts with the prefix already isn't given it twice. The whole name, with the prefix, has 48 characters at most.
- `type` is `string`, `number`, `integer`, `boolean`, `array` (of strings), or `object` (any JSON, a list too). A `string` can have `choices = { "a", "b" }`: anything else is refused. The arguments of one call may be 3 MB.
- `approval = "always"` asks each time, as `run_command` does. `"lasting"` does too, and also in yolo mode: for what stays or acts later. `"consequential"` follows the user's approval setting.
- `title` can also be read aloud, when the user turned that on: one line, 60 characters at most, without anything that looks like a password, an address or a long number. Don't put private text in it; `detail` is never read aloud.
- `error("text")` tells the agent what went wrong.
- With `needs = "html"` the tool is listed only while HTML pages can be shown.
- `image` is a PNG or JPEG the plugin may read, so the agent can look at it. bfazai scales it down like a screenshot.

### fazai.phrase(def)

Something the user can say or type that runs right away, without an agent and without tokens.

```lua
fazai.phrase {
  match = { "next", "next one", "próximo" },
  when = "view",                      -- only while this plugin has a view open; default: always
  run = function(captures, text, by)
    return "Done"                     -- shown in the capsule; nil shows nothing
  end,
}
fazai.phrase {
  match = "open project {name}",
  run = function(c) return { ask = "Open the project " .. c.name .. " in my editor" } end,
}
```

- The whole request has to match. Upper case, accents, punctuation and extra spaces don't matter. `{name}` stands for one or more words, kept as the user said them. `~` and `~/x` count as words, so a path can be captured.
- **What no phrase matches goes to the agent, and uses the user's quota.** List the ways people say a thing, in each language you support, and see what matches with `bfazai plugin test`.
- A phrase needs at least one word outside `{…}`. One that is only `{text}` is refused, since it would take every request.
- `by` is who said it: `"user"`, `"plugin"` for `fazai.ask`, which a page the agent wrote can reach too, or `"program"` for `bfazai ctl ask`. Do what needs the user's own words only for `"user"`, and return `{ ask = text }` otherwise.
- `language = "pt"` says which language a phrase is in, for `fazai.language()`.
- Returning `{ ask = "…" }` hands the turn to the agent with that text.
- Phrases with `when = "view"` win over others, and among them those of the plugin whose view was opened last, or drawn again by a tool or phrase. Otherwise, between plugins, the ones that come with bfazai win, then the order of the ids.
- `match` can be a function that returns a list of strings, called again after every call into the plugin. Use it when the phrases depend on stored data.

### fazai.context(fn)

`fn(request)` returns text that is added to the agent's copy of every request, or nil. It has 1 second and can't use `fazai.http`, `fazai.run` or `fazai.call`. At most 8 KB.

### fazai.guidance(text)

Text for the agent's instructions, at most 2 KB: when to use this plugin's tools.

### fazai.on(event, fn)

| Event | Argument |
| --- | --- |
| `turn_started` | `{ request = "…" }` |
| `turn_done` | `{ request = "…", reply = "…", cancelled = false }` |
| `turn_failed` | `{ request = "…", error = "…" }` |
| `step_done` | `{ tool = "click", title = "Clicking “Send”", ok = true }` |
| `message` | `{ text = "…" }` from another program on this computer, see below. What `fn` returns is the answer. |
| `view` | `{ view = "main", kind = "key", key = "right" }`, `kind = "select"` with `index`, `kind = "press"` with `item`, `kind = "message"` with `data`, or `kind = "closed"`, see [Views](#views) |
| `settings` | `{ key = "count" }`: the user changed this [setting](#settings). |
| `wake` | `{ id = "…" }`: what [`fazai.wake`](#opening-something-later) asked for may run now. |
| `wake_missed` | `{ id = "…", why = "…" }`: it didn't run, or not to its end. |
| `html_changed` | `{ available = true }`: HTML pages can or can't be shown from now on. For plugins with the `html` permission. |

Events run after the fact, with 10 seconds, and can't use `fazai.call`, except `wake`.

### fazai.every(seconds, fn)

Runs `fn` again and again while the plugin is on, at least 1 second apart, with the rules of an event. Returning `false` stops it. It can also be called later, from a tool or an event, for example to follow a long job and update a panel. At most 8 at a time.

The clock behind it stops while the computer sleeps. For a time of the day, compare `os.time()` in a short timer. A timer that fails 5 times in a row is taken away. When the plugin's process ends by itself, bfazai starts it again after a pause, and `main.lua` runs from the start.

### Opening something later

`fazai.call` needs a tool or a phrase, so a timer can't use it. With the permission `wake` it can ask for a moment in which it may open something:

```lua
fazai.every(15, function()
  if os.time() >= due then fazai.wake("timesheet") return false end
end)
fazai.on("wake", function(e)
  fazai.call("open_url", { url = "https://example.com/timesheet" })
end)
fazai.on("wake_missed", function(e) fazai.notify("Not opened: " .. e.why) end)
```

- The handler has 30 seconds and can only use `open_url`, `open_file` and `launch_app`, which `permissions.tools` has to name. What it returns is ignored: it can't start the agent.
- bfazai waits until nothing else runs and the user's hands were still for 3 seconds. After 2 minutes it gives up. It never runs when nobody touched the computer for 10 minutes, when takeover can't be detected, or when the screen is known to be locked, which it isn't on Linux.
- Nothing asks the user. A step that would need a yes is refused, and yolo mode counts as *consequential*.
- When the user touches the computer it stops, and `wake_missed` says `stopped`.
- `fazai.wake` can't be used while the plugin loads. At most 8 wait at a time. The id has 200 characters at most.
- The store is written when an event ends, and `wake` is a later event. So save that you are about to open something before `fazai.wake`; if it is still so after a restart, it may have been opened.

### Messages from other programs

An application, an extension's helper or a script can talk to a plugin that handles `message`:

```
bfazai plugin send video-maker '{"done": "clip.mp4"}'
```

It prints what the handler returned. The text, 1 MB at most, is data from outside: check it before using it. For the other direction, a plugin can call the program with `fazai.run`, or with `fazai.http` on `localhost`.

## Calling

Unless it says otherwise, a function that fails raises an error; use `pcall` to handle it.

| Function | |
| --- | --- |
| `fazai.call(tool, args)` | Runs a [bfazai tool](#tools-for-fazai-call) and returns its text. Only from a tool or a phrase. If it fails, it raises a table `{ kind, message }`, which `tostring` and `..` turn into the message: `kind` is `refused` (the user said no or didn't answer), `stopped` (the user took over or cancelled) or `failed`. After a refusal every later `fazai.call` of the same run is refused too. A plugin can't use its own tools this way, also not through another plugin, nor `plugin_create`. What a phrase draws with `annotate` disappears when its turn ends. A picture in the result is left out. |
| `fazai.allow(path)`, `fazai.allow(path, "write")` | Asks the user to let this plugin read a folder, or with `"write"` read, change and delete what is in it, from now on. See [Folders the user names](#folders-the-user-names). |
| `fazai.language()` | The user's language, such as `en` or `pt`: that of the last phrase of this plugin that names its `language`, else the one in bfazai's settings, else the system's. |
| `fazai.run(argv, opts)` | Runs a program: `fazai.run({"ffmpeg","-i",a,b}, { timeout = 60, stdin = "…", cwd = "~/Videos" })`. Returns `{ code, stdout, stderr }`, `truncated = true` when more than 8 MB came out, and `ended = "name, name"` when programs it started still ran at its end. Those [end with it](./tools.md#what-a-command-leaves-behind); to open something that stays, call `launch_app`, `open_url` or `open_file`; a code other than 0 is not an error. `cwd` is a folder the plugin may read, its data folder by default. `timeout` is 30 seconds by default, 600 at most. |
| `fazai.which(name)` | The path of a program named in `commands`, or nil. |
| `fazai.http(req)` | `{ url, method, headers, body, json, form, timeout, save_to }`. Returns `{ status, headers, body }`, headers in lower case. `json` is encoded and sent; `save_to` writes the answer to a file and returns `path` instead of `body`. Bodies are 8 MB at most, 512 MB with `save_to`. |
| `fazai.secret(name)` | The value, or nil when the user hasn't set it. In whatever the plugin returns, logs, notifies or raises, bfazai replaces a value of 4 characters or more with `•••`, also in the answer to `bfazai plugin send`. |
| `fazai.read(path)`, `fazai.write(path, text)` | A whole file, 8 MB at most. `write` makes missing folders. A path that isn't absolute is in the plugin's data folder; `~/` works. So a path the user says, such as `decks/french`, needs a base: put `~/` in front yourself when it starts with neither `/` nor `~`, nor a drive such as `C:`. Programs are never written: folders of `PATH`, bfazai's own, the code of linked plugins and [what runs by itself](./plugins.md#folders) are refused, whatever the permissions. |
| `fazai.edit(path, old, new)` | Replaces `old`, which has to be in the file exactly once. |
| `fazai.list(path)` | `{ { name, dir, size, modified }, … }` sorted by name. `size` is in bytes, `modified` in seconds since 1970, as `os.time()`. |
| `fazai.stat(path)` | `{ name, dir, size, modified }` of one file or folder, or nil when it doesn't exist. |
| `fazai.exists(path)`, `fazai.remove(path)` | `remove` deletes one file, or an empty folder. |
| `fazai.store.get(key)`, `.set(key, value)`, `.keys()` | Small values kept between runs, 1 MB in all. Setting nil deletes. |
| `fazai.settings.get(key)` | The value of a [setting](#settings) the plugin declares. |
| `fazai.json.encode(v)`, `.decode(s)` | `fazai.json.null` stands for null, An empty table is written as `{}`. For an empty list write `fazai.json.array()`, or `fazai.json.array(t)` to mark a table that may be empty: then it is `[]`. This also counts for `fazai.post` and `fazai.store`. |
| `fazai.show(view)`, `fazai.close(id)` | See below. |
| `fazai.view()` | The id of this plugin's open view, or nil. |
| `fazai.post(id, data)` | Sends any JSON value, 1 MB at most, to the open [HTML page](#html-pages) with that id. Without one it does nothing and raises no error: the user may have closed it a moment ago. |
| `fazai.html()` | Whether HTML pages can be shown now: true, or false and the reason. |
| `fazai.ask(text)` | Starts a request to the agent as if the user had said `text`. Only while handling a `key`, `select`, `press` or `message` event of this plugin's view, and only when nothing else is running; returns whether it started. A phrase of the plugin works too: that is how a button can use a tool. From `message` events, once in 10 seconds. |
| `fazai.notify(text, opts)` | A line in the capsule, at most 200 characters. With `{ speak = true, language = "en" }` it is read aloud too, if the user turned on *Read reminders and plugins aloud*; `language` is `en` or `pt`, and is guessed when left out. Only the first sentence is read, nothing that looks like a password or a path, and not while the user talks. |
| `fazai.speech()` | Whether that would be heard: true, or false and the reason. |
| `fazai.wake(id)` | See [Opening something later](#opening-something-later). |
| `fazai.sleep(seconds)` | Waits, 60 at most. |
| `fazai.log(...)` | Writes to bfazai's log, marked with the plugin's id. |
| `fazai.id`, `fazai.tool_name("make")` | This plugin's id, and a tool's name as the agent sees it (`video_maker_make`). |
| `fazai.data_dir`, `fazai.plugin_dir`, `fazai.home`, `fazai.os` | Folders, and `linux`, `darwin` or `windows`. The folders have `\` in them on Windows, where `/` works too. |

### Folders the user names

`permissions.read` and `write` are for folders you know beforehand. When the user names one, ask for it with `fazai.allow`, in a tool or a phrase:

```lua
local ok, res = pcall(fazai.allow, path, "write")   -- without "write": only to read
if not ok then
  if res.kind == "missing" then return "There is no such folder" end
  error(res, 0)
elseif not res then
  return "I can't save there without your permission"
end
```

- It returns true, also when the plugin may already do that, or `false, "refused"` when the user said no or didn't answer.
- Otherwise it raises `{ kind, message }`, as `fazai.call` does. `missing`: there is no such file or folder. `off_limits`: no plugin gets it, and the user wasn't asked: the home folder itself, system folders, hidden folders in the home folder, and places with keys, passwords or browser profiles, also through links; for writing also the folders of `PATH` and what runs by itself. `stopped`: the user took over or cancelled. `failed`: anything else.
- For a file it is about the folder it is in. To save a file that doesn't exist yet, ask for its folder.
- Leave to read is never leave to write: that is a question of its own. Both are asked in yolo mode too, once for each folder, and count until the user takes them back in the settings or with `bfazai plugin folder <id> remove <folder>`.
- For a folder of `permissions` that the user switched off, it asks too, and a yes switches it back on.
- A program in a folder the plugin may write to can't be run with `fazai.run`.
- `fazai.run` looks for programs only in folders of `PATH` that no other user of the computer can write to, apart from administrators. On Windows this goes by the permissions of the folder and of the program, and what can't be read isn't used. Program Files, your own folders, Store programs, scoop and winget pass. A folder made directly in `C:\` often doesn't: Windows lets every user change what is in it.

### Tools for fazai.call

The tools of bfazai, by the name to put in `permissions.tools`. Arguments in `[ ]` can be left out. Every tool that acts also takes `label`, a few words for the user, and `consequential` with `detail` for what can't be undone. Coordinates are those of the last `screenshot`. The agent's own list of tools describes each one.

| Tool | Arguments |
| --- | --- |
| `screenshot` | [height, output, width, x, y] |
| `click` | x, y [output] |
| `double_click` | x, y [output] |
| `right_click` | x, y [output] |
| `move` | x, y [output] |
| `drag` | x1, x2, y1, y2 [output] |
| `scroll` | x, y [dx, dy, output] |
| `type_text` | text [output, x, y] |
| `press_keys` | keys [output, x, y] |
| `windows` |  |
| `focus_window` | id |
| `elements` | [filter, max_nodes, pid] |
| `click_element` | ref, snapshot [action] |
| `set_text` | ref, snapshot, text |
| `launch_app` | app |
| `open_url` | url |
| `open_file` | path |
| `clipboard_get` |  |
| `clipboard_set` | text |
| `annotate` | kind, x, y [color, height, output, text, ttl_seconds, width, x2, y2] |
| `clear_annotations` | [id] |
| `wait` | seconds |
| `run_command` | command [timeout_seconds] |
| `browser_tabs` |  |
| `browser_activate` | tab_id |
| `browser_open` | url |
| `browser_close` | tab_id |
| `browser_navigate` | tab_id, url |
| `browser_snapshot` |  |
| `browser_click` | ref, snapshot_id |
| `browser_fill` | ref, snapshot_id, text |
| `browser_select` | ref, snapshot_id, value |
| `browser_press` | key, ref, snapshot_id |
| `browser_scroll` | direction, pixels, ref, snapshot_id |
| `browser_text` | [ref, snapshot_id] |
| `browser_screenshot` |  |
| `browser_wait` | tab_id [selector, timeout_ms, url] |

`run_command` always asks the user. `shell` exists on Windows only: `"cmd"`, the default, or `"powershell"`, which is [turned off for now](./windows.md#screens-input-and-apps) and then gives an error.

## HTML pages

When the built-in blocks aren't enough, a view can be a page of your own:

```lua
fazai.show { id = "board", title = "Board", mode = "fullscreen", html = fazai.read(fazai.plugin_dir .. "/board.html"), assets = "web" }

fazai.on("view", function(e)
  if e.kind == "message" and e.data.want == "clips" then
    local r = fazai.http { url = "https://api.example.com/clips", headers = { Authorization = "Bearer " .. fazai.secret("VIDEO_API_KEY") } }
    fazai.post("board", { clips = fazai.json.decode(r.body) })
  end
end)
```

```html
<script>
  fazai.onmessage = (data) => { /* { clips: [...] } */ }
  fazai.send({ want: "clips" })
</script>
```

- The page has scripts, styles, canvas, WebGL, audio and video, but no network, no storage that lasts and no links out. It asks its plugin with `fazai.send`, and the plugin does the work under its own permissions and answers with `fazai.post(id, data)`. Secrets stay in the plugin.
- A page can't write to the clipboard or read it, not even in a click. The user can copy and paste in it with the keys. Don't offer a Copy button: a copy from a script does nothing, even when `document.execCommand("copy")` returns `true`. Show the text where it can be selected instead, so the user can select it and press Ctrl+C, or Cmd+C on macOS.
- `assets` is a folder inside the plugin or, when it isn't there, inside its data folder. The page loads files from it with relative addresses.
- `html` is 2 MB at most and takes the place of `layout` and `items`. A message is 1 MB at most, in either direction.
- The keys are the page's: listen for `keydown` in the page. The plugin gets no `key` events while a page is open. Esc always closes it and never reaches the page. In a `panel` a page gets no keys at all. bfazai's capsule stays above the page.
- Changing the title or `hint` with the same `html` keeps the page as it is; other `html` loads it anew. Until the page sets `fazai.onmessage`, up to 100 messages wait for it. The simplest order is that the page asks for its data when it is ready.
- Pages are off until the user turns on *Custom HTML screens* in bfazai's settings window. `fazai.html()` returns true when they can be shown now, or false and the reason. Offer a view made of blocks when it is false.
- When the user turns the setting off, the page closes and the plugin gets `closed` and then `html_changed`.
- On Linux it needs WebKitGTK 6 (`webkitgtk-6.0`), and on Windows the WebView2 Runtime, which most computers have. macOS uses the WebKit it comes with.

## Views

A view is a screen described as data. bfazai draws it and hides it from the agent's screenshots.

```lua
fazai.show {
  id = "main",                        -- the same id updates it in place
  title = "Designs",
  subtitle = "2 of 12",
  hint = "Say “next”, “back” or “close”",
  mode = "fullscreen",                -- or "window", "panel"
  layout = "slides",                  -- or "grid", "stack"
  index = 2,
  items = {
    { kind = "image", path = "~/Designs/a.png", title = "Home", caption = "First idea" },
    { kind = "heading", text = "Notes" },
    { kind = "text", text = "…", tone = "accent" },   -- tone: accent, ok or warn
    { kind = "code", text = "…" },
    { kind = "stat", title = "Clips", text = "12" },
    { kind = "divider" },
  },
}
```

To build your own screen, put items inside `row`, `column` and `card`, at most 6 deep:

```lua
{ kind = "row", items = {
  { kind = "image", path = "a.png", weight = 3 },
  { kind = "column", weight = 1, items = {
    { kind = "card", title = "Render", items = {
      { kind = "progress", value = 0.4 },          -- 0 to 1; -1 while the amount is unknown
      { kind = "text", text = "2 of 5 clips" },
    } },
    { kind = "button", id = "approve", text = "Approve", tone = "accent" },
  } },
} }
```

`weight` is the share of the width in a row. Pressing a button, or a card that has an `id`, sends a `view` event with `kind = "press"` and `item` set to that id. These work in every mode and layout; in `slides` and `grid`, one top-level item is one slide or cell.

- A picture that is missing or can't be read becomes a line of text that says so; the rest is shown. `fazai.show` returns a list of these problems, empty when there are none.
- `preload = { "b.png" }` names up to 4 pictures likely to come next, so they appear at once.
- `key`, `select` and `press` events have `columns`, how many columns a grid has now, to move up and down in it.
- At most 500 items, counting nested ones, and 256 KB of text. Images are PNG, JPEG, WebP, GIF or SVG from a folder the plugin may read. A GIF shows its first frame, and on Windows and macOS so does an animated WebP. An SVG runs no scripts and loads nothing from outside its file, and its text, radial gradients, `<style>`, filters, masks and clip paths are left out, so give shapes their colours as attributes.
- `key` events: `key` is `left`, `right`, `up`, `down`, `space`, `enter`, or one printable character as typed, such as `k`, `K` or `7`. Nothing else arrives: not Tab, Home, Page Up or function keys, and nothing with Ctrl, Alt or Super. Holding a key repeats only the arrows. Space and enter press a button that has the focus instead. A `stack` or `grid` without an `index` also scrolls with up and down.
- A `panel` never gets keys. In an HTML page they go to the page.
- Esc always closes a view.
- `closed` comes when the user closed the view, with Esc or the window's button, and when an HTML page closes because its setting was turned off. It doesn't come after your own `fazai.close`, when another view replaces this one, or when the plugin is turned off or loaded again.
- A wrong `kind`, an option an item doesn't have, or a `text` where none is drawn raises an error that names the item, also where views can't be drawn.
- One plugin has at most one view open; showing another id replaces it.
- Views are drawn on Linux, Windows and macOS. With `bfazai --headless` there is no screen, and `fazai.show` raises an error.

## Writing and testing

`bfazai plugin new my-plugin` starts one, `check` looks for mistakes, `test` tries it, and `install --link` uses the folder where it is.

A linked plugin is loaded again within a few seconds of a change to any of its files. That ends its calls, timers and view, and `main.lua` runs from the start; the store and the data folder stay. While the user is being asked something, or a tool of `fazai.call` runs, it waits for the end. A change that asks for more permissions turns it off until you turn it on again.

### bfazai plugin test

```
bfazai plugin test my-plugin             # the steps in its test.txt, else from stdin
bfazai plugin test my-plugin other.txt   # a file of the plugin, or on disk
bfazai plugin test my-plugin -           # from stdin; in a terminal, type them
```

It runs the plugin without a daemon, a screen or an agent, and prints what it answered, showed, asked and sent. It exits with 1 when something was wrong.

```
# test.txt
file ~/decks/french/a.txt maison = casa\nchat = gato
answer yes
say study the cards in ~/decks/french
expect question: Let Study read ~/decks/french
expect heading maison
key right
expect 2 of 2
```

| Step | |
| --- | --- |
| `say <request>` | What the user says or types. When no phrase matches, it says that this would go to the agent, with what `fazai.context` adds. |
| `tool <name> [json]` | The agent uses one of the plugin's tools. |
| `press <id>`, `select <number>`, `key <name>` | The user presses a button or card, clicks an item, or presses a key. `key escape` closes the view. |
| `close` | The user closes the view. |
| `page <json>` | The open HTML page calls `fazai.send`. The page itself doesn't run. |
| `message <text>` | As `bfazai plugin send`. |
| `event <name> [json]` | `turn_started`, `turn_done`, `turn_failed` or `step_done`. `say` already sends the first two for a phrase. |
| `wait <seconds>` | Lets `fazai.every` run; time is real. |
| `restart` | Loads the plugin again, with its store and data. |
| `speech on`, `speech off` | Whether what the plugin says is read aloud, off at first. |
| `away on`, `away off` | Whether nobody is at the computer, so that `fazai.wake` runs nothing; off at first. |
| `html on`, `html off` | The setting for HTML pages, off at first. |
| `language <code>` | The user's language. |
| `answer yes`, `answer no` | To the next question; several words answer several. Without one the answer is no. |
| `result <tool> [text]` | What the next `fazai.call` of that tool returns. Without one it is refused. |
| `fails <tool> <text>` | The next `fazai.call` of that tool fails with this text. |
| `file <path> [text]` | Makes a file. `\n` is a new line; a path with spaces goes in quotes. |
| `copy <path in the plugin> <path>` | Copies a file or folder of the plugin, such as a picture. |
| `secret <NAME> <value>` | Sets a secret. |
| `setting <key> <value>` | The user changes a [setting](#settings): `on` or `off`, a number, a text (`""` for none) or the `value` of a choice. For a list, `add <path>` or `remove <path>`. Without a value it goes back to the default. |
| `folder off <path>`, `folder on <path>` | The user switches off a folder of `permissions`, or back on. `folder add <path>` lets the plugin read one more, `folder write <path>` also change it, and `folder remove <path>` takes it back. |
| `expect <text>`, `refute <text>` | The last step's output has, or doesn't have, this text. Line ends and extra spaces don't count. |
| `help` | This list. |

- `answer`, `result`, `fails`, `file`, `setting`, `folder` and `secret` come before the step that needs them. An answer or result that nothing asked for is a problem.
- An error is a problem unless an `expect` after the step names it.
- Everything is temporary, the home folder too, so make the files you need. Nothing outside it is read or written, whatever `permissions` or `answer` say.
- `fazai.call` never acts: the call is printed, its argument names are checked, and the script gives the result.
- **`fazai.http` and `fazai.run` are real**, within the plugin's permissions: a request that costs money costs money. Programs run without your home folder and desktop in their environment, but otherwise can do what they always can. Before testing a plugin of somebody else, look at its permissions with `bfazai plugin check`.
- A grid has 3 columns, or fewer with fewer items.
