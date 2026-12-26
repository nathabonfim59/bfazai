-- Reading deck files. One card per line: front = back. "#" starts a comment line.
local M = {}

local function trim(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end
M.trim = trim

local ACCENTS = {
  a = "áàâãäåÁÀÂÃÄÅ", e = "éèêëÉÈÊË", i = "íìîïÍÌÎÏ", o = "óòôõöÓÒÔÕÖ",
  u = "úùûüÚÙÛÜ", c = "çÇ", n = "ñÑ",
}
local FOLD = {}
for plain, list in pairs(ACCENTS) do
  for _, code in utf8.codes(list) do FOLD[utf8.char(code)] = plain end
end
-- For comparing names: no case, no common accents, single spaces.
function M.fold(s)
  s = trim(s):gsub("[\xC2-\xF4][\x80-\xBF]+", FOLD)
  return (s:lower():gsub("%s+", " "))
end

-- Returns the cards, and a list of problems in plain words.
function M.parse(text, file)
  local cards, problems, seen = {}, {}, {}
  if text:sub(1, 3) == "\xEF\xBB\xBF" then text = text:sub(4) end
  if text:find("\0", 1, true) then return cards, { file .. " isn't a text file" } end
  if not utf8.len(text) then return cards, { file .. " isn't UTF-8 text; save it as UTF-8" } end
  text = text:gsub("\r\n?", "\n")
  local n = 0
  for raw in (text .. "\n"):gmatch("(.-)\n") do
    n = n + 1
    local line = trim(raw)
    if line ~= "" and line:sub(1, 1) ~= "#" then
      local front, back = line:match("^(.-)=(.*)$")
      front, back = front and trim(front), back and trim(back)
      if not front then
        problems[#problems + 1] = file .. " line " .. n .. ": no “=”"
      elseif front == "" or back == "" then
        problems[#problems + 1] = file .. " line " .. n .. ": one side is empty"
      elseif seen[front] then
        problems[#problems + 1] = file .. " line " .. n .. ": “" .. front .. "” is there twice; the first one counts"
      else
        seen[front] = true
        cards[#cards + 1] = { front = front, back = back }
      end
    end
  end
  return cards, problems
end

return M
