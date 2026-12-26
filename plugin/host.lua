-- The `fazai` table a plugin sees. The host checks everything; this keeps the functions a plugin gives,
-- which can't leave Lua, and says null and empty lists in a way that can.
local H = {}
for _, n in ipairs(_host_names) do H[n], _G["_" .. n] = _G["_" .. n], nil end
_host_names = nil

local type, pairs, ipairs, error, pcall, tostring, setmetatable, getmetatable = type, pairs, ipairs, error, pcall, tostring, setmetatable, getmetatable
local null, List = setmetatable({}, { __metatable = "null", __tostring = function() return "null" end }), {}
local NULL, LIST = { ["\0"] = "null" }, { ["\0"] = "list" }

-- v with its nulls and empty lists marked; a table without any is itself.
local function pack(v, depth)
  if type(v) ~= "table" then return v end
  if v == null then return NULL end
  if next(v) == nil then return getmetatable(v) == List and LIST or v end
  if depth > 100 then error("json: the table is nested too deeply, or contains itself", 0) end
  local out
  for k, x in pairs(v) do
    local y = pack(x, depth + 1)
    if y ~= x then
      if not out then
        out = {}
        for a, b in pairs(v) do out[a] = b end
      end
      out[k] = y
    end
  end
  return out or v
end

-- The other way: the host says where they are.
local function unpacked(v, marks)
  for _, m in ipairs(marks or {}) do
    local there = m.null and null or setmetatable({}, List)
    local n = #m.path
    if n == 0 then return there end
    local t = v
    for i = 1, n - 1 do t = t[m.path[i]] end
    t[m.path[n]] = there
  end
  return v
end

local Fault = {}
Fault.__index = Fault
local function said(e)
  if type(e) == "table" then e = rawget(e, "message") end
  return tostring(e)
end
Fault.__tostring = said
Fault.__concat = function(a, b) return said(a) .. said(b) end
local function fault(kind, message) error(setmetatable({ kind = kind, message = message }, Fault), 0) end

local tools, phrases, timers, handlers, context = {}, {}, {}, {}, nil

fazai = { store = {}, settings = {}, json = {} }
for _, n in ipairs { "guidance", "tool_name", "language", "run", "which", "http", "secret", "read", "write", "edit", "list", "stat", "exists", "remove", "show", "close", "view", "html", "ask", "notify", "speech", "wake", "sleep", "log" } do fazai[n] = H[n] end
for n, v in pairs(H.about()) do fazai[n] = v end

function fazai.tool(t)
  local id = H.tool(t)
  tools[id] = { run = t.run, title = t.title, detail = t.detail }
end
function fazai.phrase(t)
  local id = H.phrase(t)
  phrases[id] = { run = t.run, match = t.match }
end
function fazai.context(f)
  H.context(f)
  context = f
end
function fazai.on(name, f)
  H.on(name, f)
  handlers[name] = handlers[name] or {}
  table.insert(handlers[name], f)
end
function fazai.every(seconds, f) timers[H.every(seconds, f)] = f end
function fazai.call(name, args)
  local text, kind = H.call(name, args and pack(args, 0))
  if kind then fault(kind, text) end
  return text
end
function fazai.allow(path, mode)
  local ok, kind, message = H.allow(path, mode)
  if message then fault(kind, message) end
  return ok, kind
end
function fazai.post(id, data) return H.post(id, pack(data, 0)) end
local http = H.http
function fazai.http(t)
  if type(t) == "table" and t.json ~= nil then
    local copy = {}
    for k, v in pairs(t) do copy[k] = v end
    copy.json = pack(t.json, 0)
    t = copy
  end
  return http(t)
end

function fazai.store.get(key) return unpacked(H.store_get(key)) end
function fazai.store.set(key, value) return H.store_set(key, pack(value, 0)) end
fazai.store.keys = H.store_keys
fazai.settings.get = H.settings_get

fazai.json.null = null
function fazai.json.encode(v) return H.json_encode(pack(v, 0)) end
function fazai.json.decode(s) return unpacked(H.json_decode(s)) end
function fazai.json.array(t)
  if t == nil then t = {} end
  if type(t) ~= "table" then error("fazai.json.array: it must be a table, not " .. type(t), 0) end
  return getmetatable(t) == nil and setmetatable(t, List) or t
end

os = { time = H.time, date = H.date, clock = H.clock }

local loaded, modules = {}, _modules
_modules = nil
function require(name)
  if loaded[name] ~= nil then return loaded[name] end
  if not modules[name] then error("there is no " .. tostring(name) .. ".lua in the plugin", 0) end
  loaded[name] = true
  local v = modules[name](fazai, require, os)
  if v ~= nil then loaded[name] = v end
  return loaded[name]
end

-- Lua's own `error`, with the place Blood's leaves out. The plugin's source keeps it in _AT.
local plain
local function here(e)
  if type(e) ~= "string" or _AT == nil or e:find("^[%w_./-]+%.lua:%d+: ") then return e end
  return _AT .. ": " .. e
end
function _G.error(e, level)
  if level ~= 0 then e = here(e) else plain = e end
  error(e, 0)
end

local function message(e)
  if type(e) == "string" or type(e) == "number" then return tostring(e) end
  if type(e) == "table" and type(rawget(e, "message")) == "string" then return e.message end
  local ok, text = pcall(function() return fazai.json.encode(e) end)
  return "error value: " .. (ok and text or type(e))
end

-- Runs one of the plugin's functions and answers { ok, value } or { false, message }.
function _enter(what, i, a, marks, b, c)
  local f
  if what == "main" then f = function() modules[i](fazai, require, os) end
  elseif what == "context" then f = context
  elseif what == "phrase" then f = phrases[i].run
  elseif what == "match" then f = phrases[i].match
  elseif what == "timer" then f = timers[i]
  elseif what == "on" then f = handlers[i][b]
  else f = tools[i][what] end
  local ok, v = pcall(f, unpacked(a, marks), b, c)
  if ok then return { true, v } end
  -- A mistake Lua itself found; what bfazai's functions say names them already.
  if type(v) == "string" and v ~= plain and not v:find("^fazai%.") then v = here(v) end
  return { false, message(v) }
end
function _forget(i) timers[i] = nil end
