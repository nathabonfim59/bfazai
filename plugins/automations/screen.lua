-- Reads the text that fazai's windows, elements and browser_* tools answer with, and finds things
-- in it by role and name. Names in it are quoted, so what a page or app calls itself can't look
-- like another line or field.
local text = require("text")
local M = {}

local ESCAPES = { a = "\a", b = "\b", f = "\f", n = "\n", r = "\r", t = "\t", v = "\v", ["\\"] = "\\", ['"'] = '"', ["'"] = "'", ["/"] = "/" }

-- A string quoted by Go or JSON that begins at i. Returns it and the place after it.
local function quoted(s, i)
  if s:sub(i, i) ~= '"' then return nil end
  local out, at = {}, i + 1
  while at <= #s do
    local stop = s:find('["\\]', at)
    if not stop then return nil end
    out[#out + 1] = s:sub(at, stop - 1)
    if s:sub(stop, stop) == '"' then return table.concat(out), stop + 1 end
    local c = s:sub(stop + 1, stop + 1)
    local size = c == "x" and 2 or c == "u" and 4 or c == "U" and 8 or 0
    if size > 0 then
      local n = tonumber(s:sub(stop + 2, stop + 1 + size), 16)
      if not n then return nil end
      at = stop + 2 + size
      if c == "u" and n >= 0xD800 and n < 0xDC00 then
        -- JSON writes what is beyond U+FFFF as a pair.
        local low = tonumber(s:match("^\\u(%x%x%x%x)", at) or "", 16)
        if low and low >= 0xDC00 and low < 0xE000 then
          n = 0x10000 + (n - 0xD800) * 0x400 + (low - 0xDC00)
          at = at + 6
        end
      end
      out[#out + 1] = c == "x" and string.char(n) or utf8.char(n)
    else
      if not ESCAPES[c] then return nil end
      out[#out + 1] = ESCAPES[c]
      at = stop + 2
    end
  end
  return nil
end
M.quoted = quoted

-- windows: - 12: "Title" (app) on DP-1 workspace 2, rect (0,0) 100x100, focused
function M.windows(out)
  local list = {}
  for l in out:gmatch("[^\n]+") do
    local id, at = l:match("^%- (.-): ()\"")
    if id then
      local title, after = quoted(l, at)
      local app = title and l:match("^ %((.-)%)", after)
      if app then
        list[#list + 1] = { id = id, title = title, app = app, focused = l:sub(-9) == ", focused" }
      end
    end
  end
  return list
end

-- elements: - ref=3 parent=1 depth=2 role="push button" name="Save" value="" states=[a, b] actions=[click] bounds=(…)
function M.elements(out)
  local list = {}
  for l in out:gmatch("[^\n]+") do
    local ref, at = l:match("^%- ref=(%d+) parent=%-?%d+ depth=%d+ role=()\"")
    if ref then
      local e = { ref = math.tointeger(tonumber(ref)), name = "" }
      local after
      e.role, after = quoted(l, at)
      for _, key in ipairs({ "name", "value" }) do
        if after and l:sub(after, after + #key + 1) == " " .. key .. "=" then
          e[key], after = quoted(l, after + #key + 2)
        end
      end
      if after then
        local states = l:match("^ states=%[(.-)%]", after) or ""
        e.disabled = (", " .. states .. ", "):find(", disabled, ", 1, true) ~= nil
        e.password = e.role == "password text"
        list[#list + 1] = e
      end
    end
  end
  return { id = out:match("^Snapshot: ([^\n]+)"), list = list }
end

-- browser_snapshot: @e3 button "Save" [disabled] href="…"
function M.page(out)
  local list = {}
  for l in out:gmatch("[^\n]+") do
    local ref, role, at = l:match("^%s*(@e%d+) (%S+) ()\"")
    if ref then
      local name, after = quoted(l, at)
      if name then
        local states = l:sub(after):match("^[^\"]*")
        list[#list + 1] = {
          ref = ref, role = role, name = name,
          disabled = states:find("[disabled]", 1, true) ~= nil or states:find("[inert]", 1, true) ~= nil,
          password = states:find("[password]", 1, true) ~= nil,
        }
      end
    end
  end
  return { id = out:match("^snapshot (%S+)"), list = list }
end

-- The host of an address, without its port, or nil.
function M.host(url)
  local h = url:match("^%a+://([^/?#]+)")
  if not h then return nil end
  return (h:gsub("^.*@", ""):gsub(":%d+$", ""):lower())
end

-- browser_tabs: tab 12 window 3 active=true title="…" url="https://…"
function M.tabs(out)
  local list = {}
  for l in out:gmatch("[^\n]+") do
    local id, active, at = l:match("^tab (%d+) window %d+ active=(%a+) title=()\"")
    if id then
      local _, after = quoted(l, at)
      local url = after and l:sub(after, after + 4) == " url=" and quoted(l, after + 5)
      if url then
        list[#list + 1] = { id = math.tointeger(tonumber(id)), active = active == "true", host = M.host(url) }
      end
    end
  end
  return list
end

function M.on_site(host, site)
  return host == site or (host or ""):sub(-#site - 1) == "." .. site
end

-- The windows whose app is `want` or whose title has it.
function M.windows_like(list, want)
  local w, found = text.fold(want), {}
  for _, x in ipairs(list) do
    if text.fold(x.app) == w or (" " .. text.fold(x.title) .. " "):find(" " .. w .. " ", 1, true) then found[#found + 1] = x end
  end
  return found
end

-- The one element a step means. Returns it, or nil, why, and whether waiting is no use.
function M.pick(list, step)
  local role, name, found = text.fold(step.role), text.fold(step.name), {}
  for _, e in ipairs(list) do
    local n = text.fold(e.name)
    -- A name of symbols alone folds to nothing, so it is compared as it is.
    local same = name == "" and e.name == step.name or name ~= "" and (n == name or step.match == "contains" and n:find(name, 1, true) ~= nil)
    if same and text.fold(e.role) == role then found[#found + 1] = e end
  end
  local what = step.role .. " “" .. step.name .. "”"
  if #found == 0 then return nil, "there is no " .. what end
  if not step.nth and #found > 1 then return nil, "“" .. step.name .. "” is there " .. #found .. " times as a " .. step.role .. ", and the step doesn't say which", true end
  local e = found[step.nth or 1]
  if not e then return nil, "“" .. step.name .. "” is there only " .. #found .. " times as a " .. step.role end
  if e.disabled then return nil, what .. " is disabled" end
  return e
end

return M
