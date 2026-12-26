-- Reading a time out of what people say, in English and Portuguese, and working out when it comes.
--
-- A rule is one of
--   { kind = "after", secs = 300 }                  counted from now
--   { kind = "once", y, m, d, h, mi }               a local time, once
--   { kind = "days", days = { [1..7] }, h, mi }     a local time on these days of the week, 1 = Sunday
--   { kind = "every", secs = 3600 }                 again and again
local text = require("text")
local M = {}

local MINUTE, HOUR, DAY = 60, 3600, 86400
M.SHORTEST, M.FURTHEST = 5 * MINUTE, 366 * DAY

local function set(s)
  local out = {}
  for w in s:gmatch("%S+") do out[w] = true end
  return out
end

local UNITS = {}
for w in pairs(set("s sec secs second seconds segundo segundos")) do UNITS[w] = 1 end
for w in pairs(set("m min mins minute minutes minuto minutos")) do UNITS[w] = MINUTE end
for w in pairs(set("h hr hrs hour hours hora horas")) do UNITS[w] = HOUR end
for w in pairs(set("day days dia dias")) do UNITS[w] = DAY end
for w in pairs(set("week weeks semana semanas")) do UNITS[w] = 7 * DAY end

local WEEKDAYS = {
  sunday = 1, monday = 2, tuesday = 3, wednesday = 4, thursday = 5, friday = 6, saturday = 7,
  domingo = 1, segunda = 2, terca = 3, quarta = 4, quinta = 5, sexta = 6, sabado = 7,
}
local ALL, WORK = { 1, 2, 3, 4, 5, 6, 7 }, { 2, 3, 4, 5, 6 }
-- The hour a part of the day stands for when none is named, and whether it means the afternoon.
local PARTS = {
  morning = { 9, false }, afternoon = { 15, true }, evening = { 19, true }, night = { 20, true },
  manha = { 9, false }, tarde = { 15, true }, noite = { 20, true },
}

-- The words of s: as written, folded, and where each is.
local function split(s)
  local out = {}
  for from, w in s:gmatch("()(%S+)") do
    local bare = w:gsub("[,;.!?]+$", "")
    out[#out + 1] = { from = from, to = from + #w - 1, raw = bare:lower(), fold = text.fold(bare) }
  end
  return out
end

local function is(t, i, words)
  local n = 0
  for w in words:gmatch("%S+") do
    if not t[i + n] or t[i + n].fold ~= w then return nil end
    n = n + 1
  end
  return i + n
end

local function any(t, i, list)
  for _, words in ipairs(list) do
    local j = is(t, i, words)
    if j then return j end
  end
  return nil
end

-- A number of up to four words, the longest that is one.
local function number(t, i)
  if t[i] and WEEKDAYS[t[i].fold] then return nil end
  for n = 4, 1, -1 do
    if t[i + n - 1] then
      local words = {}
      for k = i, i + n - 1 do words[#words + 1] = t[k].fold end
      -- "the", "one" and "e" at an end belong to something else.
      local first, last = words[1], words[n]
      if first ~= "the" and first ~= "o" and first ~= "number" and last ~= "e" and last ~= "and" and not (n > 1 and (first == "a" or last == "o" or last == "a")) then
        local v = text.number(table.concat(words, " "))
        if v then return v, i + n end
      end
    end
  end
  return nil
end

-- "5 minutes", "an hour and a half", "1h30", "uma hora e vinte minutos": seconds.
local function span(t, i)
  local half = any(t, i, { "half an hour", "half hour", "meia hora" })
  if half then return 30 * MINUTE, half end
  local quarter = any(t, i, { "a quarter of an hour", "quarter of an hour" })
  if quarter then return 15 * MINUTE, quarter end
  local total, unit, at = 0, nil, i
  while t[at] do
    local j = at
    if unit then j = any(t, at, { "and", "e" }) or at end
    if unit and unit > 1 then
      local k = any(t, j, { "a half", "half", "meia", "meio" })
      if k and j > at then return total + unit / 2, k end
    end
    local h, m = t[j].fold:match("^(%d+)h(%d%d?)$")
    if h and not unit then return tonumber(h) * HOUR + tonumber(m) * MINUTE, j + 1 end
    local n, u, k
    local glued, name = t[j].fold:match("^(%d+)(%a+)$")
    if glued and UNITS[name] then
      n, u, k = tonumber(glued), UNITS[name], j + 1
    else
      n, k = number(t, j)
      if not n and (t[j].fold == "a" or t[j].fold == "an") then n, k = 1, j + 1 end
      if n then
        -- "two and a half hours"
        local more = any(t, k, { "and a half", "e meia", "e meio" })
        if more and t[more] and UNITS[t[more].fold] then n, k = n + 0.5, more end
      end
      u = n and t[k] and UNITS[t[k].fold]
      k = k and k + 1
    end
    if not u or (unit and u >= unit) then break end
    total, unit, at = total + n * u, u, k
  end
  if not unit then return nil end
  return math.floor(total), at
end

-- am, pm or a part of the day after an hour: whether it is the afternoon, and where it ends.
local function half_of(t, i)
  if not t[i] then return nil, i end
  -- "p.m."
  local w = t[i].fold:gsub("^([ap]) m$", "%1m")
  if w == "am" or w == "pm" then return w == "pm", i + 1 end
  if (w == "a" or w == "p") and t[i + 1] and t[i + 1].fold == "m" then return w == "p", i + 2 end
  local j = any(t, i, { "in the", "at", "da", "de" })
  local part = j and t[j] and PARTS[t[j].fold]
  if part then return part[2], j + 1 end
  return nil, i
end

-- "3", "3:30", "3pm", "half past three", "15h30", "três e meia da tarde", "noon". `clear` when nothing
-- else could be meant, so that "3" alone isn't a time.
local function clock(t, i)
  if not t[i] then return nil end
  local j = any(t, i, { "noon", "midday", "meio dia" }) or (t[i].fold == "meio dia" and i + 1)
  if j then return { h = 12, mi = 0, exact = true, clear = true }, j end
  j = any(t, i, { "midnight", "meia noite" }) or (t[i].fold == "meia noite" and i + 1)
  if j then return { h = 0, mi = 0, exact = true, clear = true }, j end
  local c = { mi = 0 }
  local past = any(t, i, { "half past" })
  local quarter = any(t, i, { "quarter past", "a quarter past" })
  local to = any(t, i, { "quarter to", "a quarter to" })
  if past or quarter or to then
    c.h, j = number(t, past or quarter or to)
    if not c.h then return nil end
    c.mi, c.clear = past and 30 or quarter and 15 or 45, true
    if to then c.h = c.h == 1 and 12 or c.h - 1 end
  else
    local raw = t[i].raw
    local h, mi, rest = raw:match("^(%d%d?)[:h](%d%d)(%a*)$")
    if not h then
      h, rest = raw:match("^(%d%d?)(%a+)$")
      if h and rest ~= "am" and rest ~= "pm" and rest ~= "h" and rest ~= "hs" then return nil end
    end
    if h then
      c.h, c.mi, c.clear, j = tonumber(h), tonumber(mi or 0), true, i + 1
      -- 09:00 is the morning; 9:00 may be either.
      if #h == 2 and h:sub(1, 1) == "0" then c.exact = true end
      if rest == "am" or rest == "pm" then c.pm = rest == "pm" elseif rest ~= "" and rest ~= "h" and rest ~= "hs" then return nil end
    else
      c.h, j = number(t, i)
      if not c.h then return nil end
      local hours = any(t, j, { "oclock", "o clock", "horas", "hora" })
      if hours then j, c.clear = hours, true end
      local e = any(t, j, { "e", "and" }) or j
      local m = e > j and any(t, e, { "meia" })
      if m then
        c.mi, j = 30, m
      else
        local v, k = number(t, e)
        -- "at 8 5 people come": a minute has two digits, or is said with "e".
        if v and v < 60 and (v >= 10 or e > j) and not (t[k] and UNITS[t[k].fold] and UNITS[t[k].fold] ~= MINUTE) then
          c.mi, j = v, k
          j = any(t, j, { "minutos", "minutes" }) or j
        end
      end
    end
  end
  if c.pm == nil then
    local pm, k = half_of(t, j)
    if pm ~= nil then c.pm, j, c.clear = pm, k, true end
  end
  if c.h > 23 or c.mi > 59 or (c.pm ~= nil and c.h > 12 and not c.pm) then return nil end
  if c.pm ~= nil and c.h <= 12 then
    c.h = c.h % 12 + (c.pm and 12 or 0)
    c.exact = true
  end
  if c.h > 12 or c.h == 0 then c.exact = true end
  return c, j
end

local function weekday(t, i)
  if not t[i] then return nil end
  -- "mondays", "sextas", "segunda-feira"
  local w = t[i].fold:gsub(" feira$", "")
  local d = WEEKDAYS[w] or WEEKDAYS[(w:gsub("s$", ""))]
  if not d then return nil end
  return d, is(t, i + 1, "feira") or i + 1
end

-- One part of a time from word i on: { secs }, { every }, { days }, { day }, { date } or { clock }.
local function part(t, i)
  if not t[i] then return nil end
  local y, mo, d = t[i].raw:match("^(%d%d%d%d)%-(%d%d)%-(%d%d)$")
  if y then return { date = { y = tonumber(y), m = tonumber(mo), d = tonumber(d) } }, i + 1 end

  local j = any(t, i, { "every weekday", "every work day", "on weekdays", "weekdays", "todo dia util", "todos os dias uteis", "nos dias uteis", "de segunda a sexta" })
  if j then return { days = WORK }, j end
  j = any(t, i, { "every day", "each day", "daily", "todo dia", "todos os dias", "diariamente" })
  if j then return { days = ALL }, j end
  local each = any(t, i, { "every morning", "every afternoon", "every evening", "every night", "toda manha", "toda tarde", "toda noite", "todas as manhas", "todas as tardes", "todas as noites" })
  if each then return { days = ALL, part = PARTS[(t[each - 1].fold:gsub("s$", ""))] }, each end
  j = any(t, i, { "every", "each", "toda", "todo", "todas as", "todos os", "a cada", "cada" })
  if j then
    local days = {}
    local at = j
    while true do
      local wd, k = weekday(t, at)
      if not wd then break end
      days[#days + 1], at = wd, k
      local more = any(t, at, { "and", "e" }) or at
      if not weekday(t, more) then break end
      at = more
    end
    if #days > 0 then return { days = days }, at end
    if t[j] and (UNITS[t[j].fold] == HOUR or UNITS[t[j].fold] == MINUTE) then return { every = UNITS[t[j].fold] }, j + 1 end
    local secs, k = span(t, j)
    if secs then return { every = secs }, k end
    return nil
  end

  j = any(t, i, { "in", "em", "daqui a", "dentro de", "within" })
  if j then
    local secs, k = span(t, j)
    if secs then return { secs = secs }, k end
  end
  local secs, k = span(t, i)
  local now = secs and any(t, k, { "from now", "a partir de agora" })
  if now then return { secs = secs }, now end

  j = any(t, i, { "tonight", "this evening", "hoje a noite", "esta noite", "hoje de noite" })
  if j then return { day = 0, part = PARTS.night }, j end
  j = any(t, i, { "this afternoon", "hoje a tarde", "esta tarde", "hoje de tarde" })
  if j then return { day = 0, part = PARTS.afternoon }, j end
  local day
  j = any(t, i, { "today", "hoje" })
  if j then day = 0 end
  if not j then
    j = any(t, i, { "tomorrow", "amanha" })
    if j then day = 1 end
  end
  if j then
    local p = any(t, j, { "de", "a" }) or j
    local q = t[p] and PARTS[t[p].fold]
    if q then return { day = day, part = q }, p + 1 end
    return { day = day }, j
  end
  j = any(t, i, { "on", "next", "na proxima", "na", "no proximo", "no" })
  if j then
    local wd, e = weekday(t, j)
    if wd then return { weekday = wd }, e end
  end

  j = any(t, i, { "at", "pelas", "ao" }) or ((t[i].raw == "às" or t[i].raw == "à" or t[i].raw == "as") and i + 1)
  local c, e = clock(t, j or i)
  if c and (j or c.clear) then return { clock = c }, e end
  return nil
end

-- One or two parts that go together, from word i on.
local function parts(t, i)
  local a, j = part(t, i)
  if not a then return nil end
  local b, k = part(t, j)
  if b then
    if a.clock and not b.clock and not b.secs and not b.every then a, b = b, a end
    if b.clock and not a.clock and not a.every and not (a.secs and a.secs % DAY ~= 0) then
      a.clock = b.clock
      return a, k
    end
  end
  return a, j
end

local function fields(at)
  local f = os.date("*t", at)
  return { y = f.year, m = f.month, d = f.day, h = f.hour, mi = f.min, wday = f.wday }
end
M.fields = fields

local function moment(y, m, d, h, mi) return os.time({ year = y, month = m, day = d, hour = h, min = mi, sec = 0 }) end

-- The hour on a day that isn't today: 1 to 6 are the afternoon.
local function hour(c)
  if c.exact or c.h > 6 then return c.h end
  return c.h + 12
end

local function once(at)
  local f = fields(at)
  return { kind = "once", y = f.y, m = f.m, d = f.d, h = f.h, mi = f.mi }
end

local function rule(p, now)
  if p.secs and not (p.clock and p.secs % DAY == 0) then
    if p.secs < 1 or p.secs > M.FURTHEST then return nil end
    if p.secs % DAY == 0 then
      local f = fields(now)
      return once(moment(f.y, f.m, f.d + p.secs / DAY, f.h, f.mi))
    end
    return { kind = "after", secs = p.secs }
  end
  if p.every then
    if p.every < M.SHORTEST or p.every > M.FURTHEST then return nil end
    return { kind = "every", secs = p.every }
  end
  local c = p.clock
  if c and p.part and not c.exact and p.part[2] and c.h < 12 then c = { h = c.h + 12, mi = c.mi, exact = true } end
  if c and p.part and not p.part[2] then c = { h = c.h, mi = c.mi, exact = true } end
  if not c and p.part then c = { h = p.part[1], mi = 0, exact = true } end
  c = c or { h = 9, mi = 0, exact = true, none = true }
  if p.days then
    local days = {}
    for _, d in ipairs(p.days) do days[d] = true end
    local list = {}
    for d = 1, 7 do if days[d] then list[#list + 1] = d end end
    return { kind = "days", days = list, h = hour(c), mi = c.mi }
  end
  local f = fields(now)
  if p.date then
    local at = moment(p.date.y, p.date.m, p.date.d, hour(c), c.mi)
    local g = fields(at)
    if g.m ~= p.date.m or g.d ~= p.date.d or at <= now or at - now > M.FURTHEST then return nil end
    return once(at)
  end
  local ahead = p.day
  if p.secs then ahead = p.secs / DAY end
  if p.weekday then
    ahead = (p.weekday - f.wday) % 7
    if ahead == 0 then ahead = 7 end
  end
  if ahead and ahead > 0 then return once(moment(f.y, f.m, f.d + ahead, hour(c), c.mi)) end
  if c.none then return nil end
  -- The nearest one to come: today only when "today" was said.
  local best
  for day = 0, ahead and 0 or 1 do
    for _, h in ipairs(c.exact and { c.h } or { c.h % 12, c.h % 12 + 12 }) do
      local at = moment(f.y, f.m, f.d + day, h, c.mi)
      if at > now and (not best or at < best) then best = at end
    end
  end
  return best and once(best)
end

-- A whole text that is a time and nothing else.
function M.read(s, now)
  local t = split(s)
  local p, j = parts(t, 1)
  if not p or j ~= #t + 1 then return nil end
  return rule(p, now)
end

local function tidy(s)
  s = text.line(s):gsub("^[,;:%-]+%s*", ""):gsub("[,;]+$", "")
  local t = split(s)
  if t[1] and (set("to that para de que about sobre")[t[1].fold]) and t[2] then s = s:sub(t[2].from) end
  return (s:gsub("[.]+$", ""))
end

-- A time at the start or the end of what was said: the rule, and the rest of the words.
function M.find(s, now)
  local t = split(s)
  local p, j = parts(t, 1)
  if p then
    -- "tomorrow to call Ana at 5" has its hour at the end.
    if not p.clock and not p.part and not p.secs and not p.every then
      for i = j, #t do
        local q, e = part(t, i)
        if q and q.clock and e == #t + 1 then
          p.clock = q.clock
          return rule(p, now), tidy(s:sub(t[j].from, t[i].from - 1))
        end
      end
    end
    return rule(p, now), t[j] and tidy(s:sub(t[j].from)) or ""
  end
  for i = 2, #t do
    local q, e = parts(t, i)
    if q and e == #t + 1 then return rule(q, now), tidy(s:sub(1, t[i].from - 1)) end
  end
  return nil
end

-- When a rule comes next after `now`, or nil when it is over.
function M.next(r, now)
  if r.kind == "after" or r.kind == "every" then return now + r.secs end
  if r.kind == "once" then
    local at = moment(r.y, r.m, r.d, r.h, r.mi)
    return at > now and at or nil
  end
  local f = fields(now)
  for ahead = 0, 7 do
    local at = moment(f.y, f.m, f.d + ahead, r.h, r.mi)
    local wday = (f.wday - 1 + ahead) % 7 + 1
    for _, d in ipairs(r.days) do if d == wday and at > now then return at end end
  end
  return nil
end

local NAMES = {
  en = { "Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday" },
  pt = { "domingo", "segunda", "terça", "quarta", "quinta", "sexta", "sábado" },
}

local function hhmm(h, mi) return ("%02d:%02d"):format(h, mi) end

-- "at 15:05", "tomorrow at 09:00", "on Friday 2 January at 09:00".
function M.say(at, now, lang)
  local pt = lang == "pt"
  local f, n = fields(at), fields(now)
  local time = (pt and "às " or "at ") .. hhmm(f.h, f.mi)
  if f.y == n.y and f.m == n.m and f.d == n.d then return time end
  local next_day = fields(moment(n.y, n.m, n.d + 1, 12, 0))
  if f.y == next_day.y and f.m == next_day.m and f.d == next_day.d then return (pt and "amanhã " or "tomorrow ") .. time end
  local date = pt and ("%02d/%02d"):format(f.d, f.m) or ("%d-%02d-%02d"):format(f.y, f.m, f.d)
  if pt and f.y ~= n.y then date = date .. "/" .. f.y end
  return (pt and "" or "on ") .. NAMES[pt and "pt" or "en"][f.wday] .. " " .. date .. " " .. time
end

function M.spell(secs, lang)
  local pt = lang == "pt"
  local out = {}
  for _, u in ipairs({ { DAY, "day", "dia" }, { HOUR, "hour", "hora" }, { MINUTE, "minute", "minuto" }, { 1, "second", "segundo" } }) do
    local n = math.floor(secs / u[1])
    secs = secs - n * u[1]
    if n > 0 then out[#out + 1] = n .. " " .. u[pt and 3 or 2] .. (n == 1 and "" or "s") end
  end
  return table.concat(out, pt and " e " or " and ")
end

-- How a rule repeats, or nil.
function M.repeats(r, lang)
  local pt = lang == "pt"
  if r.kind == "every" then return (pt and "a cada " or "every ") .. M.spell(r.secs, lang) end
  if r.kind ~= "days" then return nil end
  local time = (pt and " às " or " at ") .. hhmm(r.h, r.mi)
  if #r.days == 7 then return (pt and "todo dia" or "every day") .. time end
  if table.concat(r.days, " ") == "2 3 4 5 6" then return (pt and "de segunda a sexta" or "every weekday") .. time end
  local out = {}
  for _, d in ipairs(r.days) do out[#out + 1] = NAMES[pt and "pt" or "en"][d] end
  return (pt and "toda " or "every ") .. table.concat(out, pt and " e " or " and ") .. time
end

return M
