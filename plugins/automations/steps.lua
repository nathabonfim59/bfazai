-- What a step may be: checking it, showing it in words, and running it.
local text = require("text")
local screen = require("screen")
local M = {}

M.MAX_STEPS = 30
local MAX_SECONDS = 600 -- for a whole run

-- Tools a step may call as they are, with their arguments. Pointer tools aren't here: their
-- coordinates belong to a screenshot, so a saved click would land on whatever is there now.
local TOOLS = {
  open_url = { url = "string" },
  browser_open = { url = "string" },
  launch_app = { app = "string" },
  type_text = { text = "string" },
  press_keys = { keys = "keys" },
  clipboard_set = { text = "string" },
  run_command = { command = "string", timeout_seconds = "seconds", shell = "shell" },
}
local INSTEAD = {
  click_element = "use a click step", set_text = "use a fill step", elements = "use a click, fill or wait_for step",
  browser_click = "use a browser_click step", browser_fill = "use a browser_fill step", browser_press = "use a browser_press step",
  browser_select = "use a browser_select step", browser_snapshot = "use a browser_click or wait_for step",
  focus_window = "use a focus step", wait = "use a pause or wait_for step",
}
for t in ("click double_click right_click move drag scroll annotate"):gmatch("%S+") do
  INSTEAD[t] = "it needs coordinates, which would point blindly later. Use a click step with the element's role and name"
end

local FIND = { role = "string", name = "string", match = "string", nth = "integer", timeout = "number" }
local ACT = { consequential = "boolean", detail = "string" }

local function fields(...)
  local out = { kind = "string" }
  for _, t in ipairs({ ... }) do
    for k, v in pairs(t) do out[k] = v end
  end
  return out
end

local KINDS = {
  tool = fields(ACT, { tool = "string", args = "table", window = "string" }),
  focus = fields({ window = "string", timeout = "number" }),
  click = fields(FIND, ACT, { window = "string", action = "string" }),
  fill = fields(FIND, ACT, { window = "string", text = "string" }),
  browser_click = fields(FIND, ACT, { site = "string" }),
  browser_fill = fields(FIND, ACT, { site = "string", text = "string" }),
  browser_press = fields(FIND, ACT, { site = "string", key = "string" }),
  browser_select = fields(FIND, ACT, { site = "string", value = "string" }),
  wait_for = fields(FIND, { window = "string", site = "string" }),
  pause = fields({ seconds = "number" }),
  say = fields({ text = "string" }),
  show = fields({ title = "string", text = "string" }),
  ask = fields({ text = "string" }),
}
local NEEDS = {
  tool = { "tool" }, focus = { "window" }, click = { "window", "role", "name" }, fill = { "window", "role", "name", "text" },
  browser_click = { "site", "role", "name" }, browser_fill = { "site", "role", "name", "text" },
  browser_press = { "site", "role", "name", "key" }, browser_select = { "site", "role", "name", "value" },
  wait_for = {}, pause = { "seconds" }, say = { "text" }, show = { "text" }, ask = { "text" },
}

-- Buttons that do something for good. The agent has to mark them, so that the user is asked.
local FINAL = {}
for w in ("send submit post publish delete remove buy pay purchase order checkout transfer enviar publicar postar excluir apagar "
  .. "deletar remover comprar pagar transferir finalizar"):gmatch("%S+") do FINAL[w] = true end

local function is_final(name)
  for _, w in ipairs(text.words(text.fold(name))) do
    if FINAL[w] then return true end
  end
  return false
end

local function bad(i, why) error("Step " .. i .. ": " .. why, 0) end

local function clean(i, key, v)
  if type(v) ~= "string" then bad(i, key .. " must be text") end
  if #v > 2000 then bad(i, key .. " is longer than 2000 characters") end
  if v:find("[\0-\8\11-\31\127]") or v:find("\xE2\x80[\xAA-\xAE]") or v:find("\xE2\x81[\xA6-\xA9]") then
    bad(i, key .. " has characters that can't be shown")
  end
  return v
end

-- Whether s has {name} placeholders. One that isn't a parameter is an error, not typed as it stands.
local function placeholders(i, s, params)
  local any = false
  for p in s:gmatch("{([%a_][%w_]*)}") do
    if not params[p] then bad(i, "{" .. p .. "} isn't a parameter. Name it in params or in every phrase") end
    any = true
  end
  return any
end

local function check_args(i, s, params)
  local spec = TOOLS[s.tool]
  if not spec then
    if INSTEAD[s.tool] then bad(i, s.tool .. " can't be saved: " .. INSTEAD[s.tool]) end
    bad(i, s.tool .. " can't be used in a saved step. The tools are browser_open, clipboard_set, launch_app, open_url, press_keys, run_command and type_text")
  end
  local args = {}
  for k, v in pairs(s.args or {}) do
    local want = spec[k]
    if v == fazai.json.null then
      -- Some agents write null for what they leave out.
    elseif k == "consequential" or k == "detail" then
      -- The agent writes them inside args for a tool of its own; here they belong to the step.
      if type(v) ~= ACT[k] then bad(i, k .. " must be a " .. ACT[k]) end
      if k == "detail" then placeholders(i, clean(i, k, v), params) end
      if s[k] == nil then s[k] = v end
    elseif k == "x" or k == "y" or k == "output" then
      bad(i, "coordinates can't be saved")
    elseif k == "label" then
      -- Left out: a label could say something else than what the step does.
    elseif not want then
      bad(i, s.tool .. " has no argument " .. tostring(k))
    elseif want == "keys" then
      if type(v) ~= "table" or #v == 0 or #v > 6 then bad(i, "keys must be a list of 1 to 6 key names") end
      args.keys = {}
      for n, key in ipairs(v) do args.keys[n] = clean(i, "keys", key) end
    elseif want == "shell" then
      if v ~= "cmd" and v ~= "powershell" then bad(i, "shell must be cmd or powershell, and only on Windows") end
      args[k] = v
    elseif want == "seconds" then
      if type(v) ~= "number" or v < 1 or v > 300 then bad(i, "timeout_seconds must be 1 to 300") end
      args[k] = math.tointeger(v) or 30
    else
      args[k] = clean(i, k, v)
      local filled = placeholders(i, v, params)
      if filled and k == "command" then
        bad(i, "a command can't have {…}: what is said would become part of a shell line. Use an ask step for it")
      end
      if k == "url" then
        local host = v:match("^https?://([^/?#]+)[/?#]") or v:match("^https?://([^/?#]+)$")
        if not host or host:find("[{}@]") then bad(i, "the address must begin with https:// and a fixed site") end
      end
    end
  end
  for k in pairs(spec) do
    if k ~= "timeout_seconds" and k ~= "shell" and args[k] == nil then bad(i, s.tool .. " needs " .. k) end
  end
  if (s.tool == "type_text" or s.tool == "press_keys") and (s.window or "") == "" then
    bad(i, s.tool .. " needs window: the app, or part of the title, that gets the keys. For a shortcut that works anywhere, window can be *")
  end
  s.args = args
end

-- A clean copy of one step, or an error that says what to change.
local function check(i, given, params)
  if type(given) ~= "table" then bad(i, "a step is an object with a kind") end
  local spec = KINDS[given.kind]
  if not spec then
    bad(i, tostring(given.kind) .. " isn't a kind of step. There are tool, focus, click, fill, browser_click, browser_fill, browser_press, browser_select, wait_for, pause, say, show and ask")
  end
  local s = {}
  for k, v in pairs(given) do
    local want = spec[k]
    if v == fazai.json.null then
      -- Left out.
    elseif not want then
      bad(i, "a " .. given.kind .. " step has no " .. tostring(k))
    elseif want == "string" then
      s[k] = clean(i, k, v)
      if k ~= "kind" and k ~= "tool" then placeholders(i, v, params) end
    elseif want == "integer" then
      s[k] = type(v) == "number" and math.tointeger(v) or bad(i, k .. " must be a whole number")
    elseif type(v) ~= want then
      bad(i, k .. " must be a " .. want)
    else
      s[k] = v
    end
  end
  for _, k in ipairs(NEEDS[s.kind]) do
    if s[k] == nil or s[k] == "" and k ~= "text" and k ~= "value" then bad(i, "a " .. s.kind .. " step needs " .. k) end
  end
  if s.kind == "tool" then check_args(i, s, params) end
  if s.kind == "wait_for" then
    if (s.window == nil) == (s.site == nil) then bad(i, "wait_for needs a window or a site, one of them") end
    if (s.role == nil) ~= (s.name == nil) then bad(i, "an element needs both role and name") end
    if s.site and not s.role then bad(i, "with a site, wait_for needs the role and name of an element") end
  end
  if s.site then
    s.site = s.site:lower():gsub("^https?://", ""):gsub("^www%.", ""):gsub("[/:].*$", "")
    if not s.site:match("^[%w.-]+$") then bad(i, "site is a host such as mail.google.com") end
  end
  if s.window == "*" then
    if s.tool ~= "press_keys" then bad(i, "name the window") end
  elseif s.window and text.fold(s.window) == "" then
    bad(i, "window needs a name")
  end
  if s.match == "exact" then s.match = nil end
  if s.match and s.match ~= "contains" then bad(i, "match is exact or contains") end
  if s.nth and s.nth < 1 then bad(i, "nth begins at 1") end
  if s.timeout and (s.timeout < 1 or s.timeout > 120) then bad(i, "timeout must be 1 to 120 seconds") end
  if s.seconds and (s.seconds < 0.1 or s.seconds > 60) then bad(i, "seconds must be 0.1 to 60") end
  if (s.kind == "say" or s.kind == "ask" or s.kind == "show") and text.trim(s.text) == "" then bad(i, "there is no text") end
  if s.consequential == false then s.consequential = nil end
  if s.consequential and text.trim(s.detail or "") == "" then bad(i, "a consequential step needs detail: exactly what will happen") end
  if (s.kind == "click" or s.kind == "browser_click" or s.kind == "browser_press") and not s.consequential and is_final(s.name) then
    bad(i, "“" .. s.name .. "” looks like it can't be undone. Set consequential to true, with detail")
  end
  return s
end

-- All steps of an automation. A tool can only take lists of texts, so the agent gives the list
-- inside an object.
function M.check(given, params)
  if type(given) == "table" and given.steps then given = given.steps end
  if type(given) ~= "table" or #given == 0 then error("There are no steps", 0) end
  if #given > M.MAX_STEPS then error("At most " .. M.MAX_STEPS .. " steps", 0) end
  local out, acts = {}, false
  for i, s in ipairs(given) do
    out[i] = check(i, s, params)
    if out[i].kind ~= "ask" and out[i].kind ~= "say" and out[i].kind ~= "pause" then acts = true end
  end
  if not acts then error("There is no step that does something", 0) end
  return out
end

local function where(s)
  if s.site then return " on " .. s.site end
  if s.window == "*" then return " in whichever window is in front" end
  if s.window then return " in “" .. s.window .. "”" end
  return ""
end

local function element(s)
  return (s.nth and "number " .. s.nth .. ", " or "") .. s.role .. (s.match and " with “" or " “") .. s.name .. (s.match and "” in its name" or "”")
end

-- One line per step that says everything it will do: it is what the user approves.
function M.describe(s)
  local k, out = s.kind, nil
  if k == "tool" then
    local a = s.args
    if s.tool == "open_url" then out = "Open " .. a.url
    elseif s.tool == "browser_open" then out = "Open " .. a.url .. " in a new browser tab"
    elseif s.tool == "launch_app" then out = "Start the app " .. a.app
    elseif s.tool == "type_text" then out = "Type “" .. a.text .. "”"
    elseif s.tool == "press_keys" then out = "Press " .. table.concat(a.keys, "+")
    elseif s.tool == "clipboard_set" then out = "Copy “" .. a.text .. "” to the clipboard"
    else out = "Run the command" .. (a.shell == "powershell" and " in PowerShell" or "") .. ": " .. a.command
    end
    out = out .. where(s)
  elseif k == "focus" then out = "Go to the window “" .. s.window .. "”"
  elseif k == "click" then out = (s.action and "Do “" .. s.action .. "” on " or "Click ") .. element(s) .. where(s)
  elseif k == "browser_click" then out = "Click " .. element(s) .. where(s)
  elseif k == "fill" or k == "browser_fill" then out = "Write “" .. s.text .. "” into " .. element(s) .. where(s)
  elseif k == "browser_press" then out = "Press " .. s.key .. " on " .. element(s) .. where(s)
  elseif k == "browser_select" then out = "Choose “" .. s.value .. "” in " .. element(s) .. where(s)
  elseif k == "wait_for" then out = "Wait for " .. (s.role and element(s) .. where(s) or "the window “" .. s.window .. "”")
  elseif k == "pause" then out = "Wait " .. s.seconds .. " s"
  elseif k == "say" then out = "Say “" .. s.text .. "”"
  elseif k == "show" then out = "Show “" .. (s.title and s.title .. ": " or "") .. s.text .. "”"
  else out = "Ask the agent: " .. s.text
  end
  if s.consequential then out = out .. " (asks first: " .. s.detail .. ")" end
  return out
end

-- Running.

local function escape_url(s)
  return (s:gsub("[^%w%-_.~]", function(c) return string.format("%%%02X", c:byte()) end))
end

-- A copy of v with every {name} replaced.
local function fill(v, values, key)
  if type(v) == "string" then
    return (v:gsub("{([%a_][%w_]*)}", function(p)
      local x = values[p]
      if x == nil then return nil end
      return key == "url" and escape_url(x) or x
    end))
  end
  if type(v) ~= "table" then return v end
  local out = {}
  for k, x in pairs(v) do out[k] = fill(x, values, k) end
  return out
end
M.fill = fill

-- Nothing gets better by waiting when a whole part of fazai is missing.
local function hopeless(why)
  return why:find("not connected", 1, true) ~= nil or why:find("is unavailable", 1, true) ~= nil or why:find("are unavailable", 1, true) ~= nil
end

-- Calls look until it returns something. A look that fails counts as "not there yet": an app may
-- still be starting and a page still loading. fazai.sleep ends the run when the user cancels.
local function poll(run, step, look)
  local seconds = step.timeout or 10
  local limit = os.time() + seconds
  while true do
    local ok, found, why, final = pcall(look)
    if ok and found then return found end
    if not ok then
      -- A "no", or the user taking over, isn't something to wait out.
      if type(found) == "table" and found.kind ~= "failed" then error(found, 0) end
      why = tostring(found)
      final = hopeless(why)
    end
    if final then error(why, 0) end
    if os.time() >= limit then error(why .. ", after waiting " .. seconds .. " s", 0) end
    if os.time() >= run.deadline then error("the whole automation took longer than " .. math.floor(MAX_SECONDS / 60) .. " minutes", 0) end
    fazai.sleep(1)
  end
end

local function windows() return screen.windows(fazai.call("windows", {})) end

-- The step's window. With several, the one in front counts.
local function window_of(want)
  local like = screen.windows_like(windows(), want)
  if #like == 0 then return nil, "there is no window “" .. want .. "”" end
  for _, w in ipairs(like) do
    if w.focused then return w end
  end
  if #like > 1 then return nil, "there are " .. #like .. " windows “" .. want .. "” and none is in front", true end
  return like[1]
end

-- Puts the window in front, and makes sure that it is, so that nothing lands in another one.
local function go_to(run, step)
  if not step.window or step.window == "*" then return end
  local w = poll(run, step, function() return window_of(step.window) end)
  if w.focused then return end
  fazai.call("focus_window", { id = w.id })
  poll(run, { timeout = 5 }, function()
    for _, x in ipairs(windows()) do
      if x.id == w.id and x.focused then return x end
    end
    return nil, "“" .. step.window .. "” didn't come to the front"
  end)
end

local function find_element(step)
  local args = { max_nodes = 1000 }
  if text.trim(step.name) ~= "" then args.filter = step.name end
  local snap = screen.elements(fazai.call("elements", args))
  local e, why, final = screen.pick(snap.list, step)
  return e and { snapshot = snap.id, ref = e.ref, password = e.password } or nil, why, final
end

-- The page has to be the step's site: the tools act on whichever tab is active.
local function find_on_page(step)
  local active, there, front = 0, {}, {}
  for _, t in ipairs(screen.tabs(fazai.call("browser_tabs", {}))) do
    if t.active then active = active + 1 end
    if screen.on_site(t.host, step.site) then
      there[#there + 1] = t
      if t.active then front[#front + 1] = t end
    end
  end
  if #there == 0 then return nil, "no tab shows " .. step.site end
  -- Each window has an active tab, and only the browser knows which window was used last. So the
  -- tab is brought to the front, once, unless it is the only active one.
  if step.front == nil and (#front ~= 1 or active > 1) then
    local t = #front == 1 and front[1] or #there == 1 and there[1]
    if not t then return nil, #there .. " tabs show " .. step.site .. " and it isn't clear which one", true end
    local ok, why = pcall(fazai.call, "browser_activate", { tab_id = t.id })
    -- Trying again would ask the user again.
    if not ok then return nil, why, true end
    step.front = t.id
  end
  local snap = screen.page(fazai.call("browser_snapshot", {}))
  local e, why, final = screen.pick(snap.list, step)
  return e and { snapshot_id = snap.id, ref = e.ref, password = e.password } or nil, why, final
end

local function act(tool, step, args)
  args.password = nil
  args.consequential = step.consequential
  args.detail = step.detail
  if step.name then args.label = text.clip(text.line(step.name), 60) end
  return fazai.call(tool, args)
end

local function writable(e)
  if e.password then error("it is a password field, which an automation doesn't fill", 0) end
  return e
end

local function in_window(run, s)
  go_to(run, s)
  return poll(run, s, function() return find_element(s) end)
end

local function on_page(run, s)
  return poll(run, s, function() return find_on_page(s) end)
end

local DO = {
  focus = go_to,
  tool = function(run, s)
    go_to(run, s)
    act(s.tool, s, s.args)
  end,
  click = function(run, s)
    local e = in_window(run, s)
    e.action = s.action
    act("click_element", s, e)
  end,
  fill = function(run, s)
    local e = writable(in_window(run, s))
    e.text = s.text
    act("set_text", s, e)
  end,
  browser_click = function(run, s) act("browser_click", s, on_page(run, s)) end,
  browser_fill = function(run, s)
    local e = writable(on_page(run, s))
    e.text = s.text
    act("browser_fill", s, e)
  end,
  browser_press = function(run, s)
    local e = on_page(run, s)
    e.key = s.key
    act("browser_press", s, e)
  end,
  browser_select = function(run, s)
    local e = on_page(run, s)
    e.value = s.value
    act("browser_select", s, e)
  end,
  wait_for = function(run, s)
    if s.site then
      on_page(run, s)
    elseif s.role then
      in_window(run, s)
    else
      poll(run, s, function()
        return screen.windows_like(windows(), s.window)[1], "there is no window “" .. s.window .. "”"
      end)
    end
  end,
  pause = function(_, s) fazai.sleep(s.seconds) end,
  say = function(_, s) fazai.notify(text.clip(s.text, 200)) end,
  show = function(_, s)
    fazai.show {
      id = "message", title = s.title or "", mode = "panel", layout = "stack",
      items = { { kind = "text", text = s.text } },
    }
    -- A panel can't be closed with the keyboard, so it doesn't stay for good.
    fazai.every(120, function()
      if fazai.view() == "message" then fazai.close("message") end
      return false
    end)
  end,
}

-- An error in the words of what failed, without which function of the API passed it on.
local function reason(why)
  why = text.line(tostring(why)):gsub("^[%w_./-]+%.lua:%d+: ", ""):gsub("^fazai%.%w+: ", ""):gsub("^tools: ", "")
  return text.clip((why:gsub("%.$", "")), 300)
end

-- Runs steps from `from` on and stops at the first that fails or that is for the agent. Returns
-- { done = last finished step } with failed = step, why = text, refused = the user said no, or with ask = step.
function M.run(steps, values, from)
  local run = { deadline = os.time() + MAX_SECONDS }
  for i = from, #steps do
    local s = fill(steps[i], values)
    if s.kind == "ask" then return { done = i - 1, ask = i } end
    if os.time() >= run.deadline then
      return { done = i - 1, failed = i, why = "the whole automation took longer than " .. math.floor(MAX_SECONDS / 60) .. " minutes" }
    end
    local ok, why = pcall(DO[s.kind], run, s)
    if not ok then return { done = i - 1, failed = i, why = reason(why), refused = type(why) == "table" and why.kind == "refused" } end
  end
  return { done = #steps }
end

return M
