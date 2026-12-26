-- A stand-in for fazai's plugin host, for run.lua: enough of the plugin
-- reference to run the plugins' own logic. 
local M = {}

local json = {}
json.null = setmetatable({}, { __name = "null" })
local arrays = setmetatable({}, { __mode = "k" })
function json.array(t) arrays[t] = true return t end

local function enc(v, out)
  if v == nil or v == json.null then out[#out + 1] = "null"
  elseif type(v) == "table" then
    if #v > 0 or arrays[v] then
      out[#out + 1] = "["
      for i, x in ipairs(v) do
        if i > 1 then out[#out + 1] = "," end
        enc(x, out)
      end
      out[#out + 1] = "]"
    else
      local keys = {}
      for k in pairs(v) do keys[#keys + 1] = k end
      table.sort(keys)
      out[#out + 1] = "{"
      for i, k in ipairs(keys) do
        assert(type(k) == "string", "mixed table")
        if i > 1 then out[#out + 1] = "," end
        enc(k, out)
        out[#out + 1] = ":"
        enc(v[k], out)
      end
      out[#out + 1] = "}"
    end
  elseif type(v) == "string" then
    out[#out + 1] = '"' .. v:gsub('[%c"\\]', function(c) return string.format("\\u%04x", c:byte()) end) .. '"'
  else out[#out + 1] = tostring(v) end
end
function json.encode(v) local out = {} enc(v, out) return table.concat(out) end

function json.decode(s)
  local at = 1
  local value
  local function skip() at = s:find("%S", at) or #s + 1 end
  local function str()
    local out = {}
    at = at + 1
    while true do
      local stop = s:find('["\\]', at) or error("json: ends early")
      out[#out + 1] = s:sub(at, stop - 1)
      if s:sub(stop, stop) == '"' then at = stop + 1 return table.concat(out) end
      local c = s:sub(stop + 1, stop + 1)
      if c == "u" then
        out[#out + 1] = utf8.char(tonumber(s:sub(stop + 2, stop + 5), 16))
        at = stop + 6
      else
        out[#out + 1] = ({ n = "\n", t = "\t", r = "\r", b = "\b", f = "\f" })[c] or c
        at = stop + 2
      end
    end
  end
  function value()
    skip()
    local c = s:sub(at, at)
    if c == '"' then return str() end
    if c == "[" or c == "{" then
      local t, close = {}, c == "[" and "]" or "}"
      if c == "[" then json.array(t) end
      at = at + 1
      skip()
      if s:sub(at, at) == close then at = at + 1 return t end
      while true do
        if c == "[" then t[#t + 1] = value() else
          skip()
          local k = str()
          skip()
          assert(s:sub(at, at) == ":", "json")
          at = at + 1
          t[k] = value()
        end
        skip()
        local d = s:sub(at, at)
        at = at + 1
        if d == close then return t end
        assert(d == ",", "json")
      end
    end
    for w, v in pairs({ ["true"] = true, ["false"] = false, null = json.null }) do
      if s:sub(at, at + #w - 1) == w then at = at + #w return v end
    end
    local n = s:match("^-?[%d.eE+-]+", at) or error("json: unexpected text")
    at = at + #n
    return tonumber(n)
  end
  local v = value()
  skip()
  assert(at > #s, "json: something after the value")
  return v
end
M.json = json

local function words(s)
  local accents = { ["á"] = "a", ["ã"] = "a", ["â"] = "a", ["à"] = "a", ["é"] = "e", ["ê"] = "e", ["í"] = "i", ["ó"] = "o", ["õ"] = "o", ["ô"] = "o", ["ú"] = "u", ["ç"] = "c", ["’"] = "", ["É"] = "e", ["Ú"] = "u" }
  local out = {}
  s = s:gsub("[\xC2-\xF4][\x80-\xBF]+", accents):gsub("'", "")
  for w in s:gmatch("[%w\x80-\xFF]+") do out[#out + 1] = w end
  return out
end

-- Loads the plugin in dir and returns what drives it.
function M.load(dir)
  local h = { tools = {}, phrases = {}, on = {}, timers = {}, store = {}, notified = {}, calls = {}, view = nil, asked = {}, slept = 0, clock = 1000 }
  local fazai = { home = "/home/ana", os = "linux", data_dir = "/data", plugin_dir = dir, json = json }

  function fazai.tool(d)
    assert(d.name:match("^[a-z0-9_]+$") and d.description and d.run)
    assert(d.approval == nil or d.approval == "never" or d.detail, d.name .. " needs detail")
    h.tools[d.name] = d
  end
  function fazai.phrase(d) assert(d.match and d.run) h.phrases[#h.phrases + 1] = d end
  function fazai.context(f) h.context = f end
  function fazai.guidance(s) assert(#s <= 2048) h.guidance = s end
  function fazai.on(e, f) h.on[e] = f end
  function fazai.every(s, f) assert(s >= 1) h.timers[#h.timers + 1] = f end
  function fazai.call(tool, args)
    h.calls[#h.calls + 1] = { tool = tool, args = args }
    local f = h.answers[tool] or error("no answer for " .. tool)
    if type(f) == "function" then return f(args) end
    return f
  end
  function fazai.run(argv, opts)
    h.calls[#h.calls + 1] = { argv = argv, opts = opts or {} }
    return h.program(argv, opts or {})
  end
  function fazai.which(n) return not h.missing and "/bin/" .. n or nil end
  fazai.id = "test"
  function fazai.tool_name(n) return "test_" .. n end
  function fazai.exists(p)
    if not p:find("^/home/ana/Pictures/") then error(p .. " is outside the folders this plugin may read", 0) end
    return not (h.gone and h.gone[p])
  end
  function fazai.list(p) return (h.folders or {})[p] or error(p .. " is outside the folders this plugin may read", 0) end
  local function copy(v) return v ~= nil and json.decode(json.encode(v)) or nil end
  fazai.store = {
    get = function(k) return copy(h.store[k]) end,
    set = function(k, v) h.store[k] = copy(v) end,
  }
  function fazai.show(v)
    if h.no_views then error("no views here", 0) end
    assert(#v.items <= 500 and (v.index or 1) <= math.max(1, #v.items))
    h.view = copy(v)
  end
  function fazai.close(id) if h.view and h.view.id == id then h.view = nil end end
  function fazai.view() return h.view and h.view.id end
  function fazai.ask(s) h.asked[#h.asked + 1] = s return true end
  function fazai.notify(s) assert(utf8.len(s) <= 201) h.notified[#h.notified + 1] = s end
  function fazai.sleep(s) h.slept = h.slept + s h.clock = h.clock + s end
  function fazai.log() end

  local clock = { time = function() return math.floor(h.clock) end, date = os.date, clock = os.clock }
  local loaded, need = {}, nil
  local function run(name) return assert(modules[dir:match("[^/]+$") .. "/" .. name .. ".lua"], name)(fazai, need, clock) end
  function need(name)
    if loaded[name] == nil then loaded[name] = run(name) end
    return loaded[name]
  end
  run("main")

  -- Says something: returns the answer and true, or nil and false when no phrase takes it.
  function h.say(said)
    local w = words(said)
    -- What is captured keeps its accents.
    local raw = {}
    for x in said:gsub("[?!.,]", " "):gmatch("%S+") do raw[#raw + 1] = x end
    if #raw ~= #w then raw = w end
    local function try(pattern)
      local p, caps = {}, {}
      for a, b in (pattern .. "{}"):gmatch("(.-){([%w_]*)}") do
        for _, x in ipairs(words(a)) do p[#p + 1] = x:lower() end
        if b ~= "" then p[#p + 1] = { b } end
      end
      local function go(i, j)
        if i > #p then return j > #w end
        if type(p[i]) == "table" then
          for k = j + 1, #w + 1 do
            if go(i + 1, k) then caps[p[i][1]] = table.concat(raw, " ", j, k - 1) return true end
          end
          return false
        end
        return w[j] ~= nil and w[j]:lower() == p[i] and go(i + 1, j + 1)
      end
      return go(1, 1) and caps
    end
    for _, view in ipairs({ true, false }) do
      for _, d in ipairs(h.phrases) do
        if (d.when == "view") == view and (not view or h.view) then
          local list = d.match
          if type(list) == "function" then list = list() end
          if type(list) == "string" then list = { list } end
          for _, m in ipairs(list) do
            local caps = try(m)
            if caps then return d.run(caps, said), true end
          end
        end
      end
    end
    return nil, false
  end

  -- Calls a tool as the agent would, and returns its answer and what was asked for approval.
  function h.use(name, args)
    local d = h.tools[name] or error("no tool " .. name)
    args = args or {}
    for k in pairs(args) do assert(d.params and d.params[k], name .. " has no parameter " .. k) end
    for k, p in pairs(d.params or {}) do assert(not p.required or args[k] ~= nil, k .. " is required") end
    if type(d.title) == "function" then assert(type(d.title(copy(args))) == "string") end
    local asked = d.detail and d.detail(copy(args))
    return d.run(copy(args)), asked
  end

  -- Lets seconds pass for fazai.every: one round of each timer.
  function h.tick()
    local keep = {}
    local now = h.timers
    h.timers = {}
    for _, f in ipairs(now) do if f() ~= false then keep[#keep + 1] = f end end
    for _, f in ipairs(h.timers) do keep[#keep + 1] = f end
    h.timers = keep
  end
  h.answers = {}
  return h
end

return M
