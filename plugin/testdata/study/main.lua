local deck = require("lib.deck")
local schedule = require("lib.schedule")
local words = require("lib.words")

local VIEW, MAX_SESSION, GAP = "cards", 50, 3 -- a missed card comes back after GAP others
local store = fazai.store
local L = words[store.get("lang") or "en"] or words.en
local session          -- the cards being studied, or the summary; nil when none
local shown            -- "html" or "blocks": how the open view was drawn
local page             -- the text of card.html

local function set_lang(lang)
  L = words[lang]
  if store.get("lang") ~= lang then store.set("lang", lang) end
end

local function hex(s) return (s:gsub("[^%w]", function(c) return string.format("_%02x", c:byte()) end)) end
local function basename(path) return path:match("([^/]+)$") or path end

---------------------------------------------------------------- decks
-- decks: a list of { name, path }, the last studied first. path is nil for a deck that only has cards added by voice.
local function decks() return store.get("decks") or {} end

local function find_deck(name)
  local want = deck.fold(name)
  for _, d in ipairs(decks()) do
    if deck.fold(d.name) == want or d.path == name then return d end
  end
end

local function remember(d)
  local list = { d }
  for _, o in ipairs(decks()) do
    if o.id ~= d.id then list[#list + 1] = o end
  end
  store.set("decks", list)
end

local function new_deck(name, path)
  return { id = path and hex(path) or "mine_" .. hex(deck.fold(name)), name = name, path = path }
end

local function added_file(d) return "added/" .. d.id .. ".txt" end

-- Every card of a deck, with the file it comes from, and the problems found.
local function load_deck(d)
  local cards, problems, files, taken = {}, {}, {}, {}
  if d.path then
    local ok, info = pcall(fazai.stat, d.path)
    if not ok then
      problems[1] = tostring(info)
    elseif not info then
      problems[1] = d.path .. " is gone"
    elseif info.dir then
      for _, f in ipairs(fazai.list(d.path)) do
        if not f.dir and f.name:lower():match("%.txt$") then files[#files + 1] = d.path .. "/" .. f.name end
      end
    else
      files[1] = d.path
    end
  end
  if fazai.exists(added_file(d)) then files[#files + 1] = added_file(d) end
  for _, file in ipairs(files) do
    local ok, text = pcall(fazai.read, file)
    if ok then
      local found, bad = deck.parse(text, basename(file))
      for _, c in ipairs(found) do
        if not taken[c.front] then
          taken[c.front] = true
          cards[#cards + 1] = c
        end
      end
      table.move(bad, 1, #bad, #problems + 1, problems)
    else
      problems[#problems + 1] = tostring(text)
    end
  end
  return cards, problems
end

local function progress(d) return store.get("p:" .. d.id) or {} end

local function when_text(seconds)
  if seconds < 3600 then return L.in_min:format(math.max(1, math.floor(seconds / 60))) end
  if seconds < 86400 then return L.in_h:format(math.floor(seconds / 3600)) end
  if seconds < 2 * 86400 then return L.tomorrow end
  return L.in_d:format(math.floor(seconds / 86400))
end

-- Due cards (seen ones first, the longest overdue first, then new ones), how many are new, and when the next one is due.
local function due_cards(d)
  local cards, problems = load_deck(d)
  local p, now = progress(d), os.time()
  local seen, new, next_due = {}, {}, nil
  for i, c in ipairs(cards) do
    c.order = i
    local at = p[c.front]
    if not at then new[#new + 1] = c
    elseif schedule.is_due(at, now) then c.at = at[2]; seen[#seen + 1] = c
    elseif not next_due or at[2] < next_due then next_due = at[2] end
  end
  table.sort(seen, function(a, b) if a.at ~= b.at then return a.at < b.at end return a.order < b.order end)
  local fresh = #new
  table.move(new, 1, #new, #seen + 1, seen)
  return seen, fresh, next_due and next_due - now, #cards, problems
end

local function problem_text(problems)
  if #problems == 0 then return "" end
  local some = table.concat(problems, "; ", 1, math.min(3, #problems))
  return L.problems:format(#problems, some .. (#problems > 3 and "…" or ""))
end

---------------------------------------------------------------- the view
local function state()
  local s = session
  local st = { words = L, done = s.done, total = s.total, deck = s.deck.name, note = s.note }
  if s.over then
    st.over, st.knew, st.missed, st.left = true, s.knew, s.missed_list, s.left
  else
    local c = s.queue[1]
    st.id, st.front, st.back, st.flipped = s.serial, c.front, s.flipped and c.back or nil, s.flipped
  end
  return st
end

local function card_blocks()
  local s, c = session, session.queue[1]
  local face = { { kind = "heading", text = c.front } }
  if s.flipped then
    face[#face + 1] = { kind = "divider" }
    face[#face + 1] = { kind = "heading", text = c.back }
  else
    face[#face + 1] = { kind = "text", text = L.front }
  end
  local items = {
    { kind = "progress", value = s.done / s.total },
    { kind = "card", id = "flip", items = face },
    { kind = "row", items = {
      { kind = "button", id = "missed", text = L.missed, tone = "warn" },
      { kind = "button", id = "flip", text = L.flip, tone = not s.flipped and "accent" or nil },
      { kind = "button", id = "knew", text = L.knew, tone = "ok" },
    } },
    { kind = "text", text = L.keys },
  }
  if s.note ~= "" then items[#items + 1] = { kind = "text", text = s.note, tone = "warn" } end
  return items, L.count:format(math.min(s.done + 1, s.total), s.total), L.hint
end

local function summary_blocks()
  local s = session
  local items = {
    { kind = "progress", value = s.total > 0 and s.done / s.total or 1 },
    { kind = "row", items = {
      { kind = "stat", title = L.s_done, text = L.count:format(s.done, s.total) },
      { kind = "stat", title = L.s_knew, text = tostring(s.knew) },
      { kind = "stat", title = L.s_missed, text = tostring(#s.missed_list) },
    } },
  }
  if #s.missed_list > 0 then
    local lines = {}
    for _, c in ipairs(s.missed_list) do lines[#lines + 1] = c.front .. " = " .. c.back end
    items[#items + 1] = { kind = "card", title = L.practise, items = { { kind = "text", text = table.concat(lines, "\n") } } }
  end
  local buttons = { { kind = "button", id = "stop", text = L.stop } }
  if s.left > 0 then
    items[#items + 1] = { kind = "text", text = L.left:format(s.left) }
    table.insert(buttons, 1, { kind = "button", id = "again", text = L.again, tone = "accent" })
  end
  items[#items + 1] = { kind = "row", items = buttons }
  return items, L.summary, nil
end

local function draw_blocks()
  local items, subtitle, hint = (session.over and summary_blocks or card_blocks)()
  fazai.show {
    id = VIEW, title = L.title .. ": " .. session.deck.name, subtitle = subtitle, hint = hint,
    mode = "fullscreen", layout = "stack", items = items,
  }
  shown = "blocks"
end

local function draw()
  if fazai.html() then
    if shown == "html" and fazai.view() == VIEW then
      fazai.post(VIEW, state())
      return
    end
    page = page or fazai.read(fazai.plugin_dir .. "/card.html")
    -- The page asks for the state when it has loaded.
    local ok, err = pcall(fazai.show, { id = VIEW, title = L.title, mode = "fullscreen", html = page })
    if ok then shown = "html" return end
    fazai.log("the page can't be shown, using the normal view: ", err)
  end
  draw_blocks()
end

---------------------------------------------------------------- studying
local function start(d)
  local due, _, next_in, total, problems = due_cards(d)
  if d.path or total > 0 then remember(d) end
  local note = problem_text(problems)
  if total == 0 then
    return nil, L.empty:format(d.name) .. (note ~= "" and " " .. note or "")
  end
  if #due == 0 then
    return nil, L.none_due:format(d.name, next_in and L.next_due:format(when_text(next_in)) or "")
  end
  local queue = table.move(due, 1, math.min(#due, MAX_SESSION), 1, {})
  session = {
    deck = d, queue = queue, total = #queue, done = 0, knew = 0, serial = 1,
    flipped = false, missed = {}, missed_list = {}, note = note, left = #due - #queue,
  }
  local ok, err = pcall(draw)
  if not ok then return nil, L.noview:format(tostring(err)) end
  return note
end

local function finish()
  local s = session
  s.over = true
  s.left = #(due_cards(s.deck))
end

local function answer(knew)
  local s = session
  local c = table.remove(s.queue, 1)
  local p, now = progress(s.deck), os.time()
  if knew then
    p[c.front] = schedule.knew(p[c.front], now, s.missed[c.front])
    s.done = s.done + 1
    if not s.missed[c.front] then s.knew = s.knew + 1 end
  else
    p[c.front] = schedule.missed(p[c.front], now)
    if not s.missed[c.front] then
      s.missed[c.front] = true
      s.missed_list[#s.missed_list + 1] = c
    end
    table.insert(s.queue, math.min(GAP, #s.queue) + 1, c)
  end
  store.set("p:" .. s.deck.id, p) -- after every answer, so a crash loses nothing
  s.flipped = false
  s.serial = s.serial + 1
  if #s.queue == 0 then finish() end
end

-- Everything the user can do in the view. Returns a line for the capsule, or nil.
local function act(what)
  local s = session
  if not s then return nil end
  if what == "stop" then
    if s.over or s.done == 0 and #s.missed_list == 0 then
      session, shown = nil, nil
      pcall(fazai.close, VIEW)
      return L.closed
    end
    finish()
  elseif s.over then
    if what ~= "again" and what ~= "flip" then return nil end
    if s.left == 0 then return nil end
    local note, problem = start(s.deck)
    return note == nil and problem or nil
  elseif what == "flip" then
    s.flipped = not s.flipped
  elseif what == "knew" or what == "missed" then
    answer(what == "knew")
  else
    return nil
  end
  draw()
  if s.over then return L.result:format(s.done, s.total, #s.missed_list) end
end

-- Finds what the user named: a known deck, or a folder or file. Asks to read a new folder.
-- Only from a tool or a phrase. Returns a deck, or nil and a message.
local function open_deck(name)
  name = deck.trim(name)
  if name == "" then return nil, L.which end
  local known = find_deck(name)
  if known then return known end
  local path = name:gsub("/+$", "")
  if not path:match("^[~/]") then path = "~/" .. path end
  local tries = { path, path .. ".txt" }
  if path:lower() ~= path then tries[3], tries[4] = path:lower(), path:lower() .. ".txt" end
  local first
  for _, p in ipairs(tries) do
    local ok, allowed = pcall(fazai.allow, p)
    if ok and not allowed then return nil, L.denied end
    if ok then
      if p:sub(1, 1) == "~" then p = fazai.home .. p:sub(2) end
      for _, d in ipairs(decks()) do
        if d.path == p then return d end
      end
      return new_deck((basename(p):gsub("%.[tT][xX][tT]$", "")), p)
    end
    first = first or tostring(allowed)
  end
  if first:find("doesn't exist", 1, true) then return nil, L.nodeck:format(path) end
  return nil, first
end

local function study(name)
  local d, problem
  if name then
    d, problem = open_deck(name)
  else
    d = decks()[1]
    problem = L.which
  end
  if not d then return nil, problem end
  return start(d)
end

---------------------------------------------------------------- what the user says
local function study_phrase(lang, match)
  fazai.phrase {
    match = match,
    run = function(c)
      set_lang(lang)
      local note, problem = study(c.deck)
      if problem then return problem end
      return note ~= "" and note or nil
    end,
  }
end
study_phrase("en", { "study the cards in {deck}", "study the cards from {deck}", "study the deck {deck}", "study my cards", "keep studying" })
study_phrase("pt", {
  "estudar os cartões em {deck}", "estude os cartões em {deck}", "estuda os cartões em {deck}",
  "estudar os cartões da pasta {deck}", "estudar o baralho {deck}", "estudar meus cartões", "continuar estudando",
})

-- "study french", only for decks fazai knows already, so "study this error" still goes to the agent.
for lang, verbs in pairs { en = { "study " }, pt = { "estudar ", "estude ", "estuda " } } do
  fazai.phrase {
    match = function()
      local list = {}
      for _, d in ipairs(decks()) do
        local name = d.name:gsub("[{}]", "")
        for _, v in ipairs(verbs) do list[#list + 1] = v .. name end
      end
      return list
    end,
    run = function(_, text)
      set_lang(lang)
      local note, problem = study(text:match("^%s*%S+%s+(.-)[%s%.!%?]*$") or "")
      return problem or note ~= "" and note or nil
    end,
  }
end

local ACTIONS = {
  { "flip", "en", { "flip", "flip it", "flip the card", "turn it over", "show the answer" } },
  { "flip", "pt", { "virar", "vira", "vire", "vira o cartão", "vire o cartão", "mostra a resposta", "mostrar a resposta" } },
  { "knew", "en", { "I knew it", "I knew that", "knew it", "I got it" } },
  { "knew", "pt", { "eu sabia", "sabia", "acertei", "essa eu sabia" } },
  { "missed", "en", { "I missed it", "missed it", "I didn't know", "I didn't know it", "I forgot" } },
  { "missed", "pt", { "errei", "eu errei", "não sabia", "eu não sabia", "esqueci" } },
  { "stop", "en", { "stop studying", "stop the cards", "I'm done studying" } },
  { "stop", "pt", { "parar de estudar", "para de estudar", "pare de estudar", "chega de estudar" } },
  { "again", "en", { "keep going", "study again" } },
  { "again", "pt", { "continuar", "continua", "estudar de novo" } },
}
for _, a in ipairs(ACTIONS) do
  fazai.phrase { when = "view", match = a[3], run = function() set_lang(a[2]) return act(a[1]) end }
end

---------------------------------------------------------------- events
local KEYS = {
  space = "flip", enter = "flip", up = "flip", down = "flip", f = "flip", v = "flip",
  right = "knew", k = "knew", s = "knew", left = "missed", m = "missed", e = "missed", q = "stop",
}
fazai.on("view", function(e)
  if e.view ~= VIEW then return end
  if e.kind == "key" then
    -- The page has its own keys; handling both would answer two cards.
    if shown ~= "html" then act(KEYS[e.key]) end
  elseif e.kind == "press" then
    act(e.item)
  elseif e.kind == "message" and type(e.data) == "table" then
    if e.data.want == "state" then
      if session then fazai.post(VIEW, state()) end
    elseif session and (e.data.id == nil or e.data.id == session.serial) then
      act(e.data.act)
    end
  elseif e.kind == "closed" then
    session, shown = nil, nil
  end
end)

fazai.on("html_changed", function()
  if session and fazai.view() == VIEW then shown = nil; draw() end
end)

---------------------------------------------------------------- the assistant's tools
local function due_report(only)
  local lines = {}
  local list = only and { only } or decks()
  for _, d in ipairs(list) do
    local ok, due, new, next_in, total, problems = pcall(due_cards, d)
    if ok then
      local line = L.due:format(d.name, #due, new, total)
      if #due == 0 and next_in then line = line .. ". " .. L.next_due:format(when_text(next_in)) end
      local bad = problem_text(problems)
      lines[#lines + 1] = line .. (bad ~= "" and ". " .. bad or "")
    else
      lines[#lines + 1] = d.name .. ": " .. tostring(due)
    end
  end
  return #lines > 0 and table.concat(lines, "\n") or L.nothing
end

fazai.phrase { match = { "what cards are due", "which cards are due", "how many cards are due" }, run = function() set_lang("en") return due_report() end }
fazai.phrase { match = { "quais cartões tenho para revisar", "quantos cartões tenho para revisar", "o que tenho para revisar" }, run = function() set_lang("pt") return due_report() end }

local function add_card(front, back, name)
  front, back = deck.trim(front), deck.trim(back)
  if front == "" or back == "" then error("Both sides of the card need text", 0) end
  if (front .. back):find("[\r\n]") then error("A card is one line: no line breaks", 0) end
  if front:find("=", 1, true) then error("The front can't contain “=”", 0) end
  if front:sub(1, 1) == "#" then error("The front can't start with “#”", 0) end
  local d
  if name and deck.trim(name) ~= "" then
    d = find_deck(name) or new_deck(deck.trim(name))
  else
    d = decks()[1] or new_deck("my cards")
  end
  for _, c in ipairs((load_deck(d))) do
    if c.front == front then error("“" .. front .. "” is in " .. d.name .. " already, as “" .. c.back .. "”", 0) end
  end
  local file = added_file(d)
  local text = fazai.exists(file) and fazai.read(file) or ""
  fazai.write(file, text .. front .. " = " .. back .. "\n")
  if not find_deck(d.name) then
    local list = decks()
    list[#list + 1] = d
    store.set("decks", list)
  end
  return "Added “" .. front .. " = " .. back .. "” to " .. d.name .. ". It is kept with the plugin, not in the user's own file."
end

for lang, match in pairs {
  en = { "add a card for {front} meaning {back}", "add a card {front} meaning {back}" },
  pt = { "adicionar um cartão {front} que significa {back}", "adiciona um cartão {front} que significa {back}", "adicione um cartão {front} que significa {back}" },
} do
  fazai.phrase { match = match, run = function(c)
    set_lang(lang)
    local ok, text = pcall(add_card, c.front, c.back)
    return tostring(text)
  end }
end

fazai.tool {
  name = "add",
  description = "Add a flashcard to a deck. Without a deck it goes to the one studied last. A deck name that doesn't exist yet makes a new deck.",
  params = {
    front = { type = "string", description = "The word or question, without “=”", required = true },
    back = { type = "string", description = "The translation or answer", required = true },
    deck = { type = "string", description = "The deck's name, as study_due gives it" },
  },
  title = function(args) return "Adding the card “" .. tostring(args.front) .. "”" end,
  run = function(args) return add_card(args.front, args.back, args.deck) end,
}

fazai.tool {
  name = "due",
  description = "List the user's flashcard decks, with how many cards are due and new in each and when the next one comes back.",
  params = { deck = { type = "string", description = "Only this deck" } },
  title = "Looking at your cards",
  run = function(args)
    if args.deck and args.deck ~= "" then
      local d = find_deck(args.deck)
      if not d then error("There is no deck called " .. args.deck .. ". " .. due_report(), 0) end
      return due_report(d)
    end
    return due_report()
  end,
}

fazai.tool {
  name = "start",
  description = "Open the flashcards of a deck on the screen: a known deck's name, or the path of a folder or .txt file. Without a deck, the one studied last. The user answers the cards alone.",
  params = { deck = { type = "string", description = "A deck's name, or a path such as ~/decks/french" } },
  title = "Opening your cards",
  run = function(args)
    local name = args.deck
    if name == "" then name = nil end
    local note, problem = study(name)
    if problem then error(problem, 0) end
    return "The cards are on the screen. " .. note
  end,
}

fazai.guidance [[The study plugin has the user's vocabulary flashcards. When the user asks to add a card ("add a card for dog", "adiciona um cartão para cachorro"), work out the translation in the language of the deck if they didn't give it, then call study_add. For what is due or left to review, call study_due. To study, call study_start with the deck's name or folder; don't read the cards aloud or answer them for the user.]]

---------------------------------------------------------------- other programs: fazai plugin send study '{"act":"flip"}'
-- Works on the open cards only; answers with where the session is.
fazai.on("message", function(e)
  local ok, m = pcall(fazai.json.decode, e.text)
  if not ok or type(m) ~= "table" then return "Send JSON, such as {\"act\":\"flip\"} or {\"due\":true}" end
  if m.due then return due_report() end
  if m.act and session then
    local done, err = pcall(act, tostring(m.act))
    if not done and not tostring(err):find("fazai.show", 1, true) then return "Error: " .. tostring(err) end
  end
  if not session then return "No cards are open" end
  local st = state()
  st.words = nil
  return fazai.json.encode(st)
end)
