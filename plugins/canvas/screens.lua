-- Where screens are kept: one of now-1 and now-2 is the last one shown, the others were saved by
-- name. Each is a folder in the plugin's data folder with screen.json, page.html for a page, and
-- its files.
local text = require("text")
local M = {}

local ROOT = fazai.data_dir .. "/screens/"
M.MAX_SAVED = 30

-- The folder of the last screen shown, and the one for the next: a screen that can't be drawn, or
-- a page still loading its files, never touches the other.
function M.now() return fazai.store.get("now") or "now-1" end
function M.next() return M.now() == "now-1" and "now-2" or "now-1" end

function M.folder(dir) return ROOT .. dir .. "/files" end

-- light leaves out the page's HTML, which can be large.
function M.load(dir, light)
  if not fazai.exists(ROOT .. dir .. "/screen.json") then return nil end
  local s = fazai.json.decode(fazai.read(ROOT .. dir .. "/screen.json"))
  if s.page and not light then s.html = fazai.read(ROOT .. dir .. "/page.html") end
  return s
end

local function clear(dir)
  local path = ROOT .. dir
  if not fazai.exists(path) then return end
  if fazai.exists(path .. "/files") then
    for _, f in ipairs(fazai.list(path .. "/files")) do fazai.remove(path .. "/files/" .. f.name) end
    fazai.remove(path .. "/files")
  end
  for _, f in ipairs(fazai.list(path)) do fazai.remove(path .. "/" .. f.name) end
  fazai.remove(path)
end

-- Keeps s, a screen as main.lua draws it. files has the content of what its page loads, by name;
-- nil leaves the ones there.
function M.keep(dir, s, files)
  if files then
    clear(dir)
    for name, data in pairs(files) do fazai.write(M.folder(dir) .. "/" .. name, data) end
  end
  local copy = {}
  for k, v in pairs(s) do copy[k] = v end
  if s.html then
    fazai.write(ROOT .. dir .. "/page.html", s.html)
    copy.html, copy.page = nil, true
  end
  fazai.write(ROOT .. dir .. "/screen.json", fazai.json.encode(copy))
end

local function read_files(dir)
  local out = {}
  if fazai.exists(M.folder(dir)) then
    for _, f in ipairs(fazai.list(M.folder(dir))) do out[f.name] = fazai.read(M.folder(dir) .. "/" .. f.name) end
  end
  return out
end

function M.copy(from, to) M.keep(to, assert(M.load(from)), read_files(from)) end

-- The saved ones: a list of { name, dir }.
function M.saved() return fazai.store.get("saved") or {} end

function M.find(name)
  for i, s in ipairs(M.saved()) do
    if text.fold(s.name) == text.fold(name) then return s, i end
  end
end

-- Saves the last screen shown. Returns false when there are too many, and whether it replaced one.
function M.save(name)
  local list = M.saved()
  local old, at = M.find(name)
  if not old and #list >= M.MAX_SAVED then return false end
  local n = (fazai.store.get("last_number") or 0) + 1
  fazai.store.set("last_number", n)
  local dir = "saved-" .. n
  M.copy(M.now(), dir)
  list[at or #list + 1] = { name = name, dir = dir }
  fazai.store.set("saved", list)
  if old then clear(old.dir) end
  return true, old ~= nil
end

function M.forget(name)
  local s, i = M.find(name)
  if not s then return false end
  local list = M.saved()
  table.remove(list, i)
  fazai.store.set("saved", fazai.json.array(list))
  clear(s.dir)
  return true
end

return M
