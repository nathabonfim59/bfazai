-- Finding files: what the user or the agent names becomes a list of files to show.
local text = require("text")
local M = {}

-- What else the usual folders are called, by their name without accents.
local ALSO = {
  documents = { "docs", "documentos" },
  documentos = { "documents", "docs" },
  downloads = { "download" },
  desktop = { "area de trabalho" },
  ["area de trabalho"] = { "desktop" },
  pictures = { "photos", "imagens", "fotos" },
  imagens = { "fotos", "pictures", "photos" },
  music = { "musicas", "musica" },
  musicas = { "musica", "music" },
}

-- The user's folders, in their order. Asked for each time: the user can change them while it runs.
local function roots() return fazai.settings.get("folders") end

M.MAX_DEPTH = 5
local MAX_SEEN = 5000 -- names looked at for one review

local kinds = {
  image = "png jpg jpeg webp gif svg",
  markdown = "md markdown",
  text = "txt log text rst",
  code = "json yaml yml toml ini conf cfg xml html htm css scss js mjs ts tsx jsx vue svelte go mod py rb rs c h cc cpp hpp "
    .. "cs java kt swift lua sh bash fish zsh ps1 sql php r dart zig nix diff patch csv tsv tex srt vtt",
}
local by_extension = {}
for kind, list in pairs(kinds) do
  for e in list:gmatch("%S+") do by_extension[e] = kind end
end
local by_name = { readme = "text", license = "text", copying = "text", changelog = "text", makefile = "code", dockerfile = "code", justfile = "code" }

function M.extension(name) return (name:match("[^.]%.(%w+)$") or ""):lower() end
function M.kind(name)
  return by_extension[M.extension(name)] or by_name[name:lower()] or "other"
end

function M.base(path) return path:match("([^/\\]+)[/\\]*$") or path end
function M.stem(path) return (M.base(path):gsub("(.)%.%w+$", "%1")) end

function M.short(path)
  local home = fazai.home
  if path:sub(1, #home + 1) == home .. "/" then return "~" .. path:sub(#home + 1) end
  return path
end

function M.full(path)
  if path:sub(1, 2) == "~/" then path = fazai.home .. path:sub(2) end
  if #path > 1 then path = path:gsub("[/\\]+$", "") end
  return path
end

-- An error of the API without the names of the code it went through.
function M.reason(why)
  why = text.line(tostring(why)):gsub("^[%w_./-]+%.lua:%d+: ", ""):gsub("^fazai%.%w+: ", ""):gsub("^items[%w%[%].]*: ", ""):gsub("%.$", "")
  return text.clip(why, 200)
end

local function refused(path, why)
  return "Can't open " .. M.short(path) .. ": " .. M.reason(why)
end
function M.help()
  local names = {}
  for i, p in ipairs(roots()) do names[i] = M.short(p) end
  return "The gallery reads " .. (#names > 0 and table.concat(names, ", ") or "no folder by itself") .. ", and other folders once the user allows them."
end

-- What is at path: its fazai.stat, or nil when there is nothing. A folder that isn't readable yet
-- is asked about, for good. Otherwise nil, the reason, and whether that was the user's no.
function M.look(path)
  local ok, info = pcall(fazai.stat, path)
  if ok then return info end
  local allowed, answer = pcall(fazai.allow, path)
  if not allowed then
    if answer.kind == "missing" then return nil end
    return nil, M.reason(answer)
  end
  if not answer then return nil, "the user didn't allow it", true end
  ok, info = pcall(fazai.stat, path)
  if not ok then return nil, M.reason(info) end
  return info
end

-- Why a file of a review can't be shown now: "gone", "shut" when the user took its folder back, or nil.
function M.missing(path)
  local ok, there = pcall(fazai.exists, path)
  if not ok then return "shut" end
  return not there and "gone" or nil
end

-- "screen 2" comes before "screen 10".
local function padded(name)
  return (text.fold(name):gsub("%d+", function(d) return string.rep("0", 20 - #d) .. d end))
end

-- A test for a name: "*" stands for anything; without one the name only has to contain it.
local function name_test(pattern)
  pattern = text.line(pattern or ""):lower()
  if pattern == "" then return function() return true end end
  if not pattern:find("*", 1, true) then
    return function(name) return name:lower():find(pattern, 1, true) ~= nil end
  end
  local p = "^" .. pattern:gsub("%*+", "*"):gsub("[%^%$%(%)%%%.%[%]%+%-%?]", "%%%0"):gsub("%*", ".-") .. "$"
  return function(name) return name:lower():find(p) ~= nil end
end

local function extension_test(list)
  if not list or #list == 0 then return function() return true end end
  local want = {}
  for _, e in ipairs(list) do
    e = text.line(e):lower():gsub("^%*?%.", "")
    if e == "image" or e == "images" then
      for x in kinds.image:gmatch("%S+") do want[x] = true end
    else
      want[e] = true
    end
  end
  return function(name) return want[M.extension(name)] == true end
end

local function entry(path, f)
  return { path = path, size = f and f.size, modified = f and f.modified }
end

-- Lists what paths name, files and folders mixed. Returns the files, what couldn't be opened, and
-- whether the search stopped early. opts: extensions, name, depth, newest_first.
function M.find(paths, titles, opts)
  local named, typed = name_test(opts.name), extension_test(opts.extensions)
  local found, problems, taken = {}, {}, {}
  local seen, stopped = 0, false

  local function add(e)
    if taken[e.path] then return end
    taken[e.path] = true
    found[#found + 1] = e
  end

  local function walk(folder, list, depth, out)
    for _, f in ipairs(list) do
      if seen >= MAX_SEEN then stopped = true return end
      seen = seen + 1
      if f.name:sub(1, 1) ~= "." then
        local path = folder .. "/" .. f.name
        if not f.dir then
          if named(f.name) and typed(f.name) then
            local e = entry(path, f)
            e.order = padded(path)
            out[#out + 1] = e
          end
        elseif depth > 0 then
          local ok, inner = pcall(fazai.list, path)
          if ok then walk(path, inner, depth - 1, out) end
        end
      end
    end
  end

  for i, p in ipairs(paths) do
    p = M.full(p)
    local info, why = M.look(p)
    if why then
      problems[#problems + 1] = "Can't open " .. M.short(p) .. ": " .. why
    elseif not info then
      problems[#problems + 1] = "There is nothing at " .. M.short(p)
    elseif not info.dir then
      local e = entry(p, info)
      e.title = titles[i]
      add(e)
    else
      local out = {}
      local ok, list = pcall(fazai.list, p)
      if not ok then problems[#problems + 1] = refused(p, list) end
      walk(p, ok and list or {}, opts.depth or 0, out)
      table.sort(out, function(a, b)
        if a.order ~= b.order then return a.order < b.order end
        return a.path < b.path
      end)
      for _, e in ipairs(out) do
        e.order = nil
        add(e)
      end
    end
  end
  if opts.newest_first then
    local at = {}
    for i, e in ipairs(found) do at[e] = i end
    table.sort(found, function(a, b)
      local x, y = a.modified or 0, b.modified or 0
      if x ~= y then return x > y end
      return at[a] < at[b]
    end)
  end
  return found, problems, stopped
end

local function folder_list(path)
  local ok, list = pcall(fazai.list, path)
  return ok and list or nil
end

local STARTS = { "my", "the", "folder", "pasta", "a", "o", "as", "os", "minha", "minhas", "meu", "meus" }
local ENDS = { "folder", "directory" }

-- "my downloads folder" is "downloads".
local function bare(s)
  local before
  repeat
    before = s
    for _, w in ipairs(STARTS) do
      if s:sub(1, #w + 1) == w .. " " then s = s:sub(#w + 2) end
    end
    for _, w in ipairs(ENDS) do
      if s:sub(-#w - 1) == " " .. w then s = s:sub(1, -#w - 2) end
    end
  until s == before
  return s
end

-- The folder inside path that is called name, however it is written.
local function inside(path, name)
  local short = bare(name)
  local second
  for _, f in ipairs(folder_list(path) or {}) do
    if f.dir and f.name:sub(1, 1) ~= "." then
      local n = text.fold(f.name)
      if n == name then return path .. "/" .. f.name end
      if n == short then second = path .. "/" .. f.name end
    end
  end
  return second
end

local function root(name)
  name = bare(name)
  for _, path in ipairs(roots()) do
    local own = text.fold(M.base(path))
    local called = own == name
    for _, other in ipairs(ALSO[own] or {}) do called = called or other == name end
    if called and folder_list(path) then return path end
  end
end

-- A folder right inside one of the user's, when only one of them has it.
local function anywhere(name)
  local found
  for _, r in ipairs(roots()) do
    local p = inside(r, name)
    if p and found then return nil end
    found = found or p
  end
  return found
end

local WITHIN = { " inside ", " in ", " dentro de ", " em ", " na ", " no ", " nas ", " nos ", " da ", " do ", " de " }

-- The folder the user means by "downloads", "checkout in my pictures", "imagens/checkout" or
-- "checkout"; nil when it isn't clear, and true after it when the user didn't allow it.
function M.spoken(said)
  said = text.line(said)
  if said:match("^~?/") then
    local p = M.full(said)
    local info, _, no = M.look(p)
    return info and info.dir and p or nil, no
  end
  local parts = {}
  for part in said:gmatch("[^/\\]+") do
    local name = text.fold(part)
    if name ~= "" then parts[#parts + 1] = name end
  end
  if #parts == 0 then return nil end
  local path = root(parts[1])
  if not path and #parts == 1 then
    for _, w in ipairs(WITHIN) do
      local a, b = parts[1]:find(w, 1, true)
      local outer = a and root(parts[1]:sub(b + 1))
      local inner = outer and inside(outer, parts[1]:sub(1, a - 1))
      if inner then return inner end
    end
  end
  path = path or anywhere(parts[1])
  for i = 2, #parts do path = path and inside(path, parts[i]) end
  return path
end

return M
