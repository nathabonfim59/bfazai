-- The plugins' own logic against mock.lua, run by plugin/lua_tests.blood.
local root = "plugins"
local json = mock.json

local failed = 0
local function test(name, f)
  local ok, err = pcall(f)
  if not ok then
    failed = failed + 1
    print("FAIL " .. name .. "\n" .. tostring(err))
  end
end
local function eq(got, want)
  if got ~= want then error("got  " .. tostring(got) .. "\nwant " .. tostring(want), 2) end
end
local function has(s, part)
  if not tostring(s):find(part, 1, true) then error("“" .. part .. "” isn't in:\n" .. tostring(s), 2) end
end
local function lacks(s, part)
  if tostring(s):find(part, 1, true) then error("“" .. part .. "” is in:\n" .. tostring(s), 2) end
end
local function fails(part, f, ...)
  local ok, err = pcall(f, ...)
  if ok then error("it should have failed with “" .. part .. "”", 2) end
  has(err, part)
  if tostring(err):find("%.lua:%d+:") then error("the message shows a place in the code: " .. tostring(err), 2) end
end
local function last(h) return h.calls[#h.calls] end
local function argv(c) return table.concat(c.argv, " ") end

-- text.lua

local text = modules["gallery/text.lua"]()
test("numbers", function()
  for said, n in pairs({
    ["3"] = 3, ["three"] = 3, ["the third one"] = 3, ["number twelve"] = 12, ["twenty-three"] = 23, ["a hundred and two"] = 102,
    ["two hundred forty five"] = 245, ["3rd"] = 3, ["vinte e três"] = 23, ["a terceira"] = 3, ["cento e dois"] = 102,
    ["número quatorze"] = 14, ["duzentas e uma"] = 201, ["segunda"] = 2, ["imagem 7"] = 7, ["one"] = 1, ["number one"] = 1, ["3ª"] = 3,
  }) do eq(text.number(said), n) end
  for _, said in ipairs({ "my inbox", "two three", "gmail", "", "and", "twenty twelve", "3 dogs", "one hundred hundred", "e" }) do eq(text.number(said), nil) end
end)
test("fold and clip", function()
  eq(text.fold("  Não, É   Você’s!"), "nao e voces")
  eq(text.clip("ação longa", 4), "açã…")
  eq(text.line("a\nb\u{202e}c"), "a bc")
end)

-- ttb

local AGENTS = [[{"agents":[
{"pane":3,"agent":"claude","status":"waiting","message":"","prompt":"Allow Bash: rm -r build?","handled":false,"title":"Fix login","workspace":1,"cwd":"/home/ana/Work/api","session_id":"x","launch":"claude","for_secs":125,"since_ms":1},
{"pane":7,"agent":"codex","status":"working","message":"","prompt":"","handled":false,"title":"","workspace":1,"cwd":"/home/ana/Work/site","session_id":"","launch":"codex","for_secs":4000,"since_ms":1}],
"diagnostics":[{"agent":"codex","hooks":"missing"}]}]]
local function ttb()
  local h = mock.load(root .. "/ttb")
  h.out = {
    ["pane ls"] = [[{"panes":[{"pane":3,"workspace":1,"tab":2,"orphan":false,"title":"zsh","cwd":"/home/ana/Work/api","pid":1,"rows":24,"cols":80,"live":true}]}]],
    ["agents --json"] = AGENTS,
    ["ls --json"] = [[{"workspaces":[{"id":1,"name":"main","active_tab":2,"attached":true,"clients":["window"],"holder":"window","tabs":[{"id":2}],"groups":[]}]}]],
    ["tab ls"] = [[{"workspace":1,"tabs":[{"id":2,"name":"","label":"api","agent":null,"group":null,"panes":[3],"hibernated":false}]}]],
    ["capture"] = [[{"pane":3,"bytes":5,"text":"hello"}]],
    ["send"] = [[{"pane":3,"sent":null,"enter":true,"keys":1}]],
    ["exec"] = [[{"pane":3,"exit":2,"output":"boom\n"}]],
    ["wait"] = [[{"pane":3,"status":"waiting","matched":true,"stale":true,"message":"","session_id":""}]],
    ["split"] = [[{"pane":9}]], ["tab new"] = [[{"tab":4,"pane":9}]],
    ["worktree new"] = [[{"path":"/home/ana/api/.ttb/worktrees/fix","branch":"fix","base":"origin/main","tab":4,"pane":9,"setup":false,"port":20000,"copied":0,"command":"claude"}]],
  }
  h.code = {}
  function h.program(a)
    local line = table.concat(a, " ", 2)
    for k, v in pairs(h.out) do
      if line:sub(1, #k) == k then return { code = h.code[k] or 0, stdout = v, stderr = h.err or "" } end
    end
    return { code = 1, stdout = "", stderr = h.err or "ttb: ?\n" }
  end
  return h
end

test("ttb: lists", function()
  local h = ttb()
  local s = h.use("agents")
  has(s, "%3 claude: waiting for 2 min, in ~/Work/api, title: Fix login")
  has(s, "asks: Allow Bash: rm -r build?")
  has(s, "codex is read from its screen")
  has(h.use("workspaces"), "tab @2 api: %3")
  has(h.use("panes"), "%3 workspace 1, tab @2, in ~/Work/api")
  eq(argv(h.calls[#h.calls]), "ttb pane ls --json")
end)
test("ttb: asks with the exact pane and text", function()
  local h = ttb()
  h.use("agents")
  local r, asked = h.use("send", { pane = "3", text = "--json", enter = true })
  eq(asked, "Type into pane %3 (claude in ~/Work/api):\n--json\nThen press Enter")
  eq(argv(last(h)), "ttb send %3 --stdin --json --enter")
  eq(last(h).opts.stdin, "--json")
  has(r, "pressed Enter")
  h.use("send", { pane = "%3", text = "a\nb" })
  has(argv(last(h)), "--paste")
  local _, line = h.use("run", { pane = "%3", line = "make test" })
  has(line, ":\nmake test")
  eq(argv(last(h)), "ttb exec %3 --timeout 60 --json -- make test")
  local _, keys = h.use("keys", { pane = "%3", keys = { "C-c", "enter" } })
  has(keys, "Press C-c, enter in pane %3")
  eq(argv(last(h)), "ttb send %3 --json --key C-c --key enter")
  for _, n in ipairs({ "send", "keys", "run", "open", "start_agent" }) do eq(h.tools[n].approval, "always") end
end)
test("ttb: refuses what could mislead", function()
  local h = ttb()
  fails("A pane is written", h.use, "read", { pane = "--help" })
  fails("control characters", h.use, "send", { pane = "%3", text = "ls\r" })
  fails("control characters", h.use, "send", { pane = "%3", text = "\27[A" })
  fails("change how it reads", h.use, "send", { pane = "%3", text = "a\u{202e}b" })
  fails("one line", h.use, "run", { pane = "%3", line = "a\nb" })
  fails("doesn't know the key", h.use, "keys", { pane = "%3", keys = { "--stdin" } })
  fails("not a name", h.use, "open", { where = "tab", workspace = "-m" })
  fails("is not a state", h.use, "wait", { pane = "%3", states = { "asleep" } })
  eq(#h.calls, 0)
end)
test("ttb: opens and starts", function()
  local h = ttb()
  local r, asked = h.use("open", { where = "below", pane = "%3", folder = "~/Work" })
  has(asked, "Open a pane below pane %3\nFolder: /home/ana/Work")
  eq(argv(last(h)), "ttb split %3 --v --json --cwd /home/ana/Work")
  eq(r, "Opened pane %9.")
  r = h.use("open", { where = "tab", workspace = "main" })
  eq(r, "Opened pane %9 in tab @4.")
  local _, detail = h.use("start_agent", { repo = "~/api", name = "fix", agent = "claude", task = "Fix\nit" })
  has(detail, "Task: Fix it")
  has(detail, ".ttb/setup")
  eq(argv(last(h)), "ttb worktree new fix --repo /home/ana/api --agent claude --json --task Fix it")
  fails("only to claude", h.use, "start_agent", { repo = "~/api", name = "fix", agent = "aider", task = "x" })
end)
test("ttb: says what is wrong", function()
  local h = ttb()
  h.missing = true
  fails("ttb isn't installed", h.use, "agents")
  h.missing = false
  h.out, h.err = {}, "ttb: no server is running (start one with `ttb server start`)\n"
  fails("ttb isn't running. Open ttb first.", h.use, "workspaces")
  eq(argv(last(h)), "ttb pane ls --json") -- the one that never starts a server
end)
test("ttb: exit codes", function()
  local h = ttb()
  h.code.exec = 2
  has(h.use("run", { pane = "%3", line = "x" }), "Exit code 2\nboom")
  h.out.exec, h.code.exec, h.err = "", 124, "ttb: still running after 60s; it was left running\n"
  has(h.use("run", { pane = "%3", line = "x" }), "Still running after 60 s")
  h.code.exec, h.err = 1, "ttb: %3 is busy: `ttb wait %3 --until free` first\n"
  fails("%3 is busy", h.use, "run", { pane = "%3", line = "x" })
  h.out.wait, h.code.wait = [[{"pane":3,"status":"working","matched":false,"stale":true,"timed_out":true,"message":"","session_id":""}]], 124
  has(h.use("wait", { pane = "%3", timeout = 5000 }), "Not yet after 300 s. %3 is working")
  eq(last(h).opts.timeout, 315)
end)
test("ttb: phrases", function()
  local h = ttb()
  eq(h.say("What are my agents doing?"), "claude in api is waiting for you: Allow Bash: rm -r build?\ncodex in site is working (1 h 6 min)")
  eq(h.say("quais agentes precisam de mim"), "claude em api está esperando você: Allow Bash: rm -r build?")
  eq(h.say("list my workspaces"), "main: 1 tab")
  h.say("follow my agents")
  eq(h.view.mode, "panel")
  eq(h.view.items[1].tone, "warn")
  eq(#h.timers, 1)
  h.out["agents --json"] = AGENTS:gsub('"working"', '"waiting"')
  h.tick()
  eq(h.notified[1], "codex in site is waiting for you")
  h.tick()
  eq(#h.notified, 1)
  h.say("follow my agents")
  h.tick()
  eq(#h.timers, 1)
  h.say("stop following my agents")
  h.tick()
  eq(h.view, nil)
  eq(#h.timers, 0)
end)

-- notes

test("notes: limits, context and approval", function()
  local h = mock.load(root .. "/notes")
  eq(h.context(), nil)
  local r, asked = h.use("add", { app = "Gmail", note = "Sign as Ana" })
  eq(asked, "Remember for Gmail, in every later request:\nSign as Ana")
  eq(r, "Saved for Gmail: Sign as Ana")
  has(h.context(), "Gmail:\n  1. Sign as Ana")
  fails("already has that note", h.use, "add", { app = "gmail", note = "sign as ana!" })
  fails("longer than 200", h.use, "add", { app = "Gmail", note = ("x"):rep(201) })
  for i = 2, 5 do h.use("add", { app = "gmail", note = "Note " .. i }) end
  fails("already has 5 notes", h.use, "add", { app = "GMAIL", note = "one more" })
  for i = 2, 10 do h.use("add", { app = "App " .. i, note = "Line\nbreak" }) end
  fails("already notes for 10 apps", h.use, "add", { app = "App 11", note = "x" })
  has(h.context(), "Line break")
  assert(#h.context() < 8192)
  local _, bye = h.use("remove", { app = "Gmail", number = 2 })
  eq(bye, "Forget for Gmail:\nNote 2")
  lacks(h.use("list"), "Note 2")
  eq(h.tools.add.approval, "always")
end)
test("notes: by voice", function()
  local h = mock.load(root .. "/notes")
  eq(h.say("No Gmail sempre assine como Ana"), "Anotado para Gmail: Sempre assine como Ana")
  eq(h.say("add a note for Slack saying write in English"), "Saved for Slack: Write in English")
  eq(h.say("in the email I sent to Bruno always look for typos").ask, "in the email I sent to Bruno always look for typos")
  h.say("my notes")
  eq(h.view.items[1].text, "Gmail")
  eq(h.say("apague a nota um do gmail"), "Nota apagada do Gmail")
  eq(h.view.items[1].text, "Slack")
  eq(h.say("forget the notes for my trip").ask, "forget the notes for my trip")
  h.say("forget the notes for slack")
  eq(h.view, nil)
  has(h.say("minhas notas"), "Você não tem notas")
end)

-- automations

local MUSIC = {
  name = "Search music", phrases = { "search music for {query}", "tocar a banda {query}" },
  steps = { steps = {
    { kind = "tool", tool = "open_url", args = { url = "https://www.youtube.com/results?search_query={query}" } },
    { kind = "browser_click", site = "youtube.com", role = "link", name = "{query}", match = "contains", nth = 1 },
    { kind = "say", text = "Playing {query}" },
  } },
}
local TABS = '2 tabs\ntab 5 window 1 active=true title="a \\"b\\" url=" url="https://www.youtube.com/results"\ntab 6 window 1 active=false title="x" url="https://mail.google.com/"'
local PAGE = 'snapshot snap-d1-1\ninteractive:\n  @e1 button "Send" [disabled]\n    @e2 link "Daft Punk - \\u0041 mix" href="https://x/[disabled]"\n  @e3 link "Daft Punk live"\n  @e4 textbox "Password" [password]\ncontext:\n  heading "Daft Punk"'
local WINDOWS = '- 1: "Notes (draft): a" (org.gnome.TextEditor) on DP-1 workspace 1, rect (0,0) 10x10\n- 2: "Inbox" (firefox) on DP-1 workspace 1, focused\n'
local ELEMENTS = 'Snapshot: s1\nApp: x\nElements (bounds…):\n- ref=0 parent=-1 depth=0 role="frame" name="Notes"\n- ref=3 parent=0 depth=1 role="push button" name="Save \\"it\\"" states=[enabled, visible] actions=[click] bounds=(1,2 3x4)\n- ref=4 parent=0 depth=1 role="push button" name="Close" states=[disabled] actions=[click]\n- ref=5 parent=0 depth=1 role="push button" name="Row"\n- ref=6 parent=0 depth=1 role="push button" name="Row"\nUse snapshot "s1"…\n'
local function automations()
  local h = mock.load(root .. "/automations")
  h.focus = "2"
  h.answers = {
    open_url = "Opened.", browser_tabs = TABS, browser_snapshot = PAGE, browser_click = "Clicked.", browser_fill = "ok", browser_activate = "ok",
    windows = function()
      if h.focus == "1" then return (WINDOWS:gsub(", focused", ""):gsub("10x10", "10x10, focused")) end
      return WINDOWS
    end,
    focus_window = function(a) h.focus = a.id return "Focused." end,
    elements = ELEMENTS, click_element = "Performed.", set_text = "Set.", type_text = "Typed.", run_command = "ok", press_keys = "ok",
  }
  return h
end
local function tools_called(h)
  local out = {}
  for _, c in ipairs(h.calls) do out[#out + 1] = c.tool end
  return table.concat(out, " ")
end
local function one(step, name) return { name = name or "test flow", steps = { steps = { step } } } end

test("automations: save shows every step and runs by voice", function()
  local h = automations()
  local r, asked = h.use("save", MUSIC)
  has(asked, "Save an automation\nSearch music\nWhen you say: “search music for {query}”, “tocar a banda {query}”")
  has(asked, "1. Open https://www.youtube.com/results?search_query={query}")
  has(asked, "2. Click number 1, link with “{query}” in its name on youtube.com")
  has(r, "Saved.")
  eq(h.say("Search music for Daft Punk"), "Playing Daft Punk")
  eq(tools_called(h), "open_url browser_tabs browser_snapshot browser_click")
  eq(h.calls[1].args.url, "https://www.youtube.com/results?search_query=Daft%20Punk")
  eq(h.calls[4].args.ref, "@e2")
  eq(h.calls[4].args.snapshot_id, "snap-d1-1")
  h.calls = {}
  eq(h.say("rodar search music com daft punk"), "Playing daft punk")
  has(h.say("run search music"), "This needs query. Say “search music for {query}”")
  local _, taken = h.say("run the tests")
  eq(taken, false)
end)
test("automations: windows and elements", function()
  local h = automations()
  local _, asked = h.use("save", one({ kind = "click", window = "Notes", role = "push button", name = 'Save "it"', consequential = true, detail = "Saves the file" }))
  has(asked, "(asks first: Saves the file)")
  eq(h.say("run test flow"), "Done: test flow")
  eq(tools_called(h), "windows focus_window windows elements click_element")
  local a = last(h).args
  eq(a.ref, 3) eq(a.snapshot, "s1") eq(a.consequential, true) eq(a.detail, "Saves the file") eq(a.password, nil)
  h.use("edit", { name = "test flow", steps = { steps = { { kind = "click", window = "Notes", role = "push button", name = "Row" } } } })
  fails("is there 2 times", h.say, "run test flow")
  h.use("edit", { name = "test flow", steps = { steps = { { kind = "click", window = "Notes", role = "push button", name = "Row", nth = 2 } } } })
  h.say("run test flow")
  eq(last(h).args.ref, 6)
  h.slept = 0
  h.use("edit", { name = "test flow", steps = { steps = { { kind = "click", window = "Notes", role = "push button", name = "Close", timeout = 3 } } } })
  fails("“Close” is disabled, after waiting 3 s", h.say, "run test flow")
  eq(h.slept, 3)
end)
test("automations: what can't be saved", function()
  local h = automations()
  local function no(why, step) fails(why, h.use, "save", one(step)) end
  no("coordinates", { kind = "tool", tool = "click", args = { x = 1, y = 2 } })
  no("coordinates", { kind = "tool", tool = "type_text", window = "x", args = { text = "a", x = 1 } })
  no("isn't a kind", { kind = "loop" })
  no("has no sneaky", { kind = "pause", seconds = 1, sneaky = "x" })
  no("has no argument", { kind = "tool", tool = "run_command", args = { command = "ls", env = "x" } })
  no("can't be used in a saved step", { kind = "tool", tool = "browser_close", args = { tab_id = 3 } })
  no("needs window", { kind = "tool", tool = "type_text", args = { text = "a" } })
  no("name the window", { kind = "tool", tool = "type_text", window = "*", args = { text = "a" } })
  no("fixed site", { kind = "tool", tool = "open_url", args = { url = "javascript:alert(1)" } })
  no("isn't a parameter", { kind = "say", text = "{who}" })
  no("looks like it can't be undone", { kind = "browser_click", site = "mail.google.com", role = "button", name = "Send" })
  no("looks like it can't be undone", { kind = "click", window = "x", role = "button", name = "Excluir tudo" })
  no("needs detail", { kind = "click", window = "x", role = "button", name = "Send", consequential = true })
  no("no step that does something", { kind = "ask", text = "do it all" })
  no("can't be shown", { kind = "focus", window = "a\u{202e}b" })
  fails("a command can't have", h.use, "save", { name = "test flow", params = { "x" }, steps = { steps = { { kind = "tool", tool = "run_command", args = { command = "ls {x}" } } } } })
  fails("fixed site", h.use, "save", { name = "test flow", params = { "x" }, steps = { steps = { { kind = "tool", tool = "open_url", args = { url = "https://{x}.com/" } } } } })
  eq(h.store.automations, nil)
end)
test("automations: general phrases are refused", function()
  local h = automations()
  local function no(why, phrase) fails(why, h.use, "save", { name = "music thing", phrases = { phrase }, steps = MUSIC.steps, params = { "query" } }) end
  for _, p in ipairs({ "open {query}", "search for {query}", "abre o {query}", "me mostra {query}", "please do {query}", "music {query}" }) do no("too general", p) end
  no("begin with a word", "{query} youtube please")
  no("word between", "search music {query} {b}")
  no("doesn't say {query}", "search music now please")
  fails("too general", h.use, "save", { name = "it", steps = MUSIC.steps, params = { "query" } })
  h.use("save", MUSIC)
  no("already belongs to “Search music”", "Search MUSIC for {query}")
  fails("already an automation", h.use, "save", MUSIC)
  eq(h.tools.save.approval, "always")
end)
test("automations: a failed step goes to the agent", function()
  local h = automations()
  h.answers.browser_click = function() error("The user declined", 0) end
  h.use("save", MUSIC)
  fails("Stopped at step 2 of 3: The user declined. Say “let the agent finish”", h.say, "search music for daft punk")
  local ask = h.say("let the agent finish").ask
  has(ask, "Done:\n1. Open https://www.youtube.com/results?search_query=daft%20punk")
  has(ask, "Failed:\n2. Click")
  has(ask, "Not done yet:\n3. Say")
  local _, taken = h.say("let the agent finish")
  eq(taken, false)
  fails("stopped at step 2 of 3", h.use, "run", { name = "search music", values = { query = "daft punk" } })
  fails("needs a value for query", h.use, "run", { name = "search music" })
end)
test("automations: a step for the agent", function()
  local h = automations()
  h.use("save", { name = "morning mail", steps = { steps = {
    { kind = "tool", tool = "open_url", args = { url = "https://mail.google.com/" } }, { kind = "ask", text = "Sum up what is new" }, { kind = "say", text = "ok then" },
  } } })
  local ask = h.say("run morning mail").ask
  has(ask, "Sum up what is new")
  has(ask, "from 3")
  has(h.use("run", { name = "morning mail", from = 3 }), "Finished morning mail.")
  eq(h.notified[1], "ok then")
end)
test("automations: values can't press Enter, passwords aren't filled, tabs are checked", function()
  local h = automations()
  h.use("save", { name = "write down", phrases = { "jot down {what}" }, steps = { steps = { { kind = "tool", tool = "type_text", window = "firefox", args = { text = "{what}" } } } } })
  h.use("run", { name = "write down", values = { what = "a\nrm -rf" } })
  eq(last(h).args.text, "a rm -rf")
  h.use("save", one({ kind = "browser_fill", site = "youtube.com", role = "textbox", name = "Password", text = "x" }))
  fails("password field", h.say, "run test flow")
  h.calls = {}
  h.use("edit", { name = "test flow", steps = { steps = { { kind = "browser_click", site = "mail.google.com", role = "link", name = "Daft Punk live" } } } })
  eq(h.say("run test flow"), "Done: test flow")
  eq(tools_called(h), "browser_tabs browser_activate browser_snapshot browser_click")
  eq(h.calls[2].args.tab_id, 6)
  local asked = 0
  h.answers.browser_activate = function() asked = asked + 1 error("The user declined", 0) end
  fails("declined", h.say, "run test flow")
  eq(asked, 1)
  h.slept = 0
  h.answers.browser_tabs = function() error("Browser extension is not connected", 0) end
  fails("not connected", h.say, "run test flow")
  eq(h.slept, 0)
end)
test("automations: edit, show, list and delete", function()
  local h = automations()
  h.use("save", MUSIC)
  h.use("save", one({ kind = "show", title = "Hi", text = "there" }))
  has(h.use("list"), "Search music: 3 steps, said as")
  local shown = h.use("show", { name = "search music" })
  local back = json.decode(shown:match("\n\n({.*})$"))
  eq(#back.steps, 3)
  local _, asked = h.use("edit", { name = "search music", new_name = "Find music", phrases = { "find me songs by {query}" } })
  has(asked, "Change the automation Search music to\nFind music\nWhen you say: “find me songs by {query}”")
  h.say("my automations")
  eq(h.view.items[1].title, "Find music")
  h.on.view({ view = "list", kind = "select", index = 2 })
  eq(h.asked[1], "run test flow")
  eq(h.view, nil)
  eq(h.say(h.asked[1]), "Done: test flow")
  eq(h.view.items[1].text, "there")
  h.tick()
  eq(h.view, nil)
  eq(#h.timers, 0)
  h.say("minhas automações")
  h.on.view({ view = "list", kind = "key", key = "right" }) eq(h.view.index, 2)
  h.on.view({ view = "list", kind = "key", key = "enter" }) eq(h.asked[2], "run test flow")
  local _, bye = h.use("delete", { name = "find music" })
  has(bye, "Delete the automation\nFind music")
  lacks(h.use("list"), "Find music")
  h.no_views = true
  eq(h.say("my automations"), "test flow")
end)

return failed
