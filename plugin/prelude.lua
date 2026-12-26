-- What fazai's plugins expect of Lua and Blood's Lua 5.1 lacks.
utf8 = { charpattern = "[%z\1-\127\194-\244][\128-\191]*" }

function utf8.char(...)
  local out = {}
  for i, c in ipairs({ ... }) do
    if type(c) ~= "number" or c < 0 or c > 0x10FFFF or c % 1 ~= 0 then error("bad argument #" .. i .. " to 'char' (value out of range)", 0) end
    if c < 0x80 then out[i] = string.char(c)
    elseif c < 0x800 then out[i] = string.char(0xC0 + math.floor(c / 64), 0x80 + c % 64)
    elseif c < 0x10000 then out[i] = string.char(0xE0 + math.floor(c / 4096), 0x80 + math.floor(c / 64) % 64, 0x80 + c % 64)
    else out[i] = string.char(0xF0 + math.floor(c / 262144), 0x80 + math.floor(c / 4096) % 64, 0x80 + math.floor(c / 64) % 64, 0x80 + c % 64) end
  end
  return table.concat(out)
end

-- The character at byte i and how many bytes it has, or nil when it isn't valid UTF-8.
local function at(s, i)
  local a = s:byte(i)
  if not a then return nil end
  if a < 0x80 then return a, 1 end
  local n = a >= 0xF0 and 4 or a >= 0xE0 and 3 or 2
  if a < 0xC2 or a > 0xF4 or i + n - 1 > #s then return nil end
  local c = a - (n == 4 and 0xF0 or n == 3 and 0xE0 or 0xC0)
  for k = 1, n - 1 do
    local b = s:byte(i + k)
    if b < 0x80 or b > 0xBF then return nil end
    c = c * 64 + b - 0x80
  end
  if n == 3 and (c < 0x800 or c >= 0xD800 and c < 0xE000) or n == 4 and (c < 0x10000 or c > 0x10FFFF) then return nil end
  return c, n
end

local function place(s, i) return i < 0 and #s + i + 1 or i end

function utf8.len(s, i, j)
  i, j = place(s, i or 1), place(s, j or -1)
  local n = 0
  while i <= j do
    local c, size = at(s, i)
    if not c then return nil, i end
    n, i = n + 1, i + size
  end
  return n
end

function utf8.codepoint(s, i, j)
  i = place(s, i or 1)
  j = place(s, j or i)
  local out = {}
  while i <= j do
    local c, size = at(s, i)
    if not c then error("invalid UTF-8 code", 0) end
    out[#out + 1], i = c, i + size
  end
  return unpack(out)
end

function utf8.codes(s)
  local i = 1
  return function()
    if i > #s then return nil end
    local c, size = at(s, i)
    if not c then error("invalid UTF-8 code", 0) end
    local here = i
    i = i + size
    return here, c
  end
end

local function inside(s, i)
  local b = s:byte(i)
  return b ~= nil and b >= 0x80 and b < 0xC0
end

function utf8.offset(s, n, i)
  i = place(s, i or (n > 0 and 1 or #s + 1))
  if i < 1 or i > #s + 1 then error("bad argument #3 to 'offset' (position out of bounds)", 0) end
  if n == 0 then
    while i > 1 and inside(s, i) do i = i - 1 end
    return i
  end
  if inside(s, i) then error("initial position is a continuation byte", 0) end
  if n > 0 then
    n = n - 1
    while n > 0 and i <= #s do
      repeat i = i + 1 until not inside(s, i)
      n = n - 1
    end
  else
    while n < 0 and i > 1 do
      repeat i = i - 1 until i <= 1 or not inside(s, i)
      n = n + 1
    end
  end
  return n == 0 and i or nil
end

function math.tointeger(x)
  if type(x) == "string" then x = tonumber(x) end
  return type(x) == "number" and x % 1 == 0 and x >= -2 ^ 63 and x < 2 ^ 63 and x or nil
end
function math.type(x) return type(x) == "number" and (x % 1 == 0 and "integer" or "float") or nil end
math.maxinteger, math.mininteger = 2 ^ 53, -2 ^ 53
table.unpack = unpack
function table.pack(...) return { n = select("#", ...), ... } end
function table.move(a, f, e, t, b)
  b = b or a
  if t > f then for i = e - f, 0, -1 do b[t + i] = a[f + i] end else for i = 0, e - f do b[t + i] = a[f + i] end end
  return b
end
