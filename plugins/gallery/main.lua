-- One review at a time: a list of files, the one in front, and what the user said about each.
-- It is kept in the store, so notes outlive the view and a restart of fazai.
local text = require("text")
local files = require("files")
local preview = require("preview")

local MAX_FILES = 300
local MAX_NOTES = 20 -- for one file
local PT, EN = "pt", "en"

local HINT = {
  en = "Say “next”, “show all”, “I like this one”, “note …”, “summary” or “close”",
  pt = "Diga “próximo”, “mostrar todos”, “gostei desse”, “anotar …”, “resumo” ou “fechar”",
}

local function load()
  return fazai.store.get("review")
end

local function save(r)
  fazai.store.set("review", r)
end

local function verdict_line(it, lang)
  if it.verdict == "liked" then return lang == PT and "Gostei" or "Liked" end
  if it.verdict == "rejected" then return lang == PT and "Rejeitado" or "Rejected" end
  return nil
end

local function caption(it, lang)
  local out = {}
  out[1] = verdict_line(it, lang)
  for _, n in ipairs(it.notes) do out[#out + 1] = "“" .. n .. "”" end
  return table.concat(out, " · ")
end

local function counts(r)
  local liked, rejected = 0, 0
  for _, it in ipairs(r.items) do
    if it.verdict == "liked" then liked = liked + 1 end
    if it.verdict == "rejected" then rejected = rejected + 1 end
  end
  return liked, rejected
end

local function verdict_tone(it)
  return it.verdict == "liked" and "ok" or it.verdict == "rejected" and "warn" or nil
end

local function summary_items(r)
  local pt = r.lang == PT
  local liked, rejected = counts(r)
  local out = {
    { kind = "row", items = {
      { kind = "stat", weight = 1, title = pt and "Gostei" or "Liked", text = tostring(liked), tone = "ok" },
      { kind = "stat", weight = 1, title = pt and "Rejeitados" or "Rejected", text = tostring(rejected), tone = "warn" },
      { kind = "stat", weight = 1, title = pt and "Sem decisão" or "Undecided", text = tostring(#r.items - liked - rejected) },
    } },
  }
  for i, it in ipairs(r.items) do
    if it.verdict or #it.notes > 0 then
      out[#out + 1] = { kind = "text", title = i .. ". " .. it.title, text = caption(it, r.lang), tone = verdict_tone(it) }
    end
  end
  if #out == 1 then
    out[2] = { kind = "text", text = pt and "Nenhuma nota ainda." or "No notes yet." }
  end
  return out
end

-- The file large, and beside it what is known about it and the buttons.
local function slide(r)
  local pt = r.lang == PT
  local it = r.items[r.index]
  local side = {
    { kind = "heading", text = it.title },
    { kind = "text", text = preview.details(it, r.lang), caption = files.short(it.path) },
  }
  local v = verdict_line(it, r.lang)
  if v then side[#side + 1] = { kind = "text", text = v, tone = verdict_tone(it) } end
  if #it.notes > 0 then
    local notes = {}
    for i, n in ipairs(it.notes) do notes[i] = { kind = "text", text = n } end
    side[#side + 1] = { kind = "card", title = pt and "Notas" or "Notes", items = notes }
  end
  side[#side + 1] = { kind = "divider" }
  side[#side + 1] = { kind = "row", items = {
    { kind = "button", id = "like", weight = 1, text = pt and "Gostei" or "Like", tone = it.verdict == "liked" and "ok" or nil },
    { kind = "button", id = "reject", weight = 1, text = pt and "Rejeitar" or "Reject", tone = it.verdict == "rejected" and "warn" or nil },
  } }
  side[#side + 1] = { kind = "button", id = "open", text = pt and "Abrir no aplicativo" or "Open in its app" }
  if #r.items > 1 then
    side[#side + 1] = { kind = "row", items = {
      { kind = "button", id = "back", weight = 1, text = pt and "Voltar" or "Back" },
      { kind = "button", id = "next", weight = 1, text = pt and "Próximo" or "Next", tone = "accent" },
    } }
    side[#side + 1] = { kind = "button", id = "all", text = pt and "Mostrar todos" or "Show all" }
  end
  local large = preview.large(it, r.lang)
  large.weight = 3
  return { { kind = "row", items = { large, { kind = "column", weight = 1, items = side } } } }
end

local function subtitle(r)
  local pt = r.lang == PT
  local s
  if r.mode == "summary" then
    s = pt and "Resumo" or "Summary"
  else
    s = r.index .. (pt and " de " or " of ") .. #r.items
  end
  if r.left_out > 0 then
    s = s .. " · " .. (pt and "mais " .. r.left_out .. " não aparecem" or r.left_out .. " more not shown")
  end
  if r.stopped then s = s .. " · " .. (pt and "a pasta tem mais arquivos" or "the folder has more files") end
  return s
end

local function view(r)
  local v = { id = "review", title = r.title, subtitle = subtitle(r), mode = "fullscreen", hint = HINT[r.lang] }
  if r.mode == "summary" then
    v.layout, v.items = "stack", summary_items(r)
  elseif r.mode == "grid" then
    v.layout, v.index, v.items = "grid", r.index, {}
    for i, it in ipairs(r.items) do v.items[i] = preview.small(it, r.lang, caption(it, r.lang)) end
  else
    -- Only the current file: with its column, a whole folder would be more items than a view takes.
    v.layout, v.items, v.preload = "slides", slide(r), {}
    -- Most go forward, so two ahead and one back.
    for _, i in ipairs({ r.index + 1, r.index + 2, r.index - 1 }) do
      local it = r.items[i]
      if it and files.kind(files.base(it.path)) == "image" then v.preload[#v.preload + 1] = it.path end
    end
  end
  return v
end

-- A picture that can't be drawn becomes a line that says why: the host does that.
local function draw(r) fazai.show(view(r)) end

local function open_review()
  local r = fazai.view() and load()
  if not r then error("The gallery isn't open", 0) end
  return r
end

local function show(r)
  draw(r)
  save(r)
end

local function describe(r, i)
  local it = r.items[i]
  local out = { "File " .. i .. " of " .. #r.items .. ": " .. it.title, "Path: " .. it.path .. " (" .. preview.details(it, EN) .. ")" }
  local v = verdict_line(it, EN)
  if v then out[#out + 1] = "The user's verdict: " .. v end
  for _, n in ipairs(it.notes) do out[#out + 1] = "The user's note: " .. n end
  return table.concat(out, "\n")
end

fazai.guidance([[
The gallery shows files full screen so the user can look through them and review them by voice: images, text, Markdown and code as they are, anything else as a card with its details. Use ]] .. fazai.tool_name("open") .. [[ when they want to see the files of a folder or a list, or to review designs, renders or documents, also ones you just made. They move, add notes and give verdicts on their own while it is open. When they then say "this one", or ask for changes from the review, ]] .. fazai.tool_name("current") .. [[ gives you that file, its path and what they noted. The gallery isn't in your screenshots. After you change a file that is on screen, call ]] .. fazai.tool_name("go") .. [[ to draw it again.]])

fazai.context(function()
  if not fazai.view() then return nil end
  local r = load()
  if not r then return nil end
  if r.mode == "summary" then return "The gallery is open on its summary." end
  return "The gallery is open" .. (r.mode == "grid" and ", showing all files, with this one marked" or "") .. ".\n" .. describe(r, r.index)
end)

-- The user's settings, where the request doesn't say it.
local function opens_with(usual)
  local view = fazai.settings.get("view")
  return view == "auto" and usual or view
end
local function newest_first(asked)
  if asked == nil then return fazai.settings.get("sort") == "newest" end
  return asked
end

-- Shows what paths name. Returns the review and what couldn't be opened; fails when nothing is
-- left to show.
local function start(paths, titles, opts)
  local found, problems, stopped = files.find(paths, titles, opts)
  if #found == 0 then
    if #problems > 0 then error(table.concat(problems, ". ", 1, math.min(#problems, 5)) .. ". " .. files.help(), 0) end
    local where = files.short(files.full(paths[1]))
    if opts.lang == PT then error("Nenhum arquivo para mostrar em " .. where, 0) end
    error("There are no files to show in " .. where .. ". Hidden files and folders inside it aren't counted", 0)
  end
  local before = {}
  local last = not opts.forget_notes and load()
  if last then
    for _, it in ipairs(last.items) do before[it.path] = it end
  end
  local r = { lang = opts.lang, mode = opts.mode, items = {}, left_out = math.max(0, #found - MAX_FILES), stopped = stopped }
  for i = 1, #found - r.left_out do
    local f = found[i]
    local was = before[f.path]
    local name = files.base(f.path)
    r.items[i] = {
      path = f.path,
      size = f.size,
      modified = f.modified,
      title = text.clip(text.line(f.title or (files.kind(name) == "image" and files.stem(name) or name)), 120),
      notes = was and was.notes or fazai.json.array({}),
      verdict = was and was.verdict or nil,
    }
  end
  r.title = text.clip(text.line(opts.title or ""), 80)
  if r.title == "" then r.title = #paths == 1 and files.base(files.full(paths[1])) or (r.lang == PT and "Arquivos" or "Files") end
  r.index = math.max(1, math.min(#r.items, opts.start or 1))
  show(r)
  return r, problems
end

fazai.tool {
  name = "open",
  title = "Opening the gallery",
  description = "Show files full screen for the user to go through and review by voice. Takes files and folders, mixed, in the order to show them. Images, text, Markdown and code are shown as they are; other files as a card with name, type, size and date. Notes and verdicts from the last review are kept for files that are shown again. It reads the folders chosen in its settings, at first the usual ones such as Documents, Downloads and Pictures; about any other folder it asks the user once.",
  params = {
    paths = { type = "array", required = true, description = "Files and folders. A folder gives its files, sorted by name" },
    titles = { type = "array", description = "A title for each of paths, in the same order; not used for a folder. The file's name if left out" },
    title = { type = "string", description = "Title of the review" },
    extensions = { type = "array", description = "From folders, only files with these extensions, such as png or md; image means every kind of image" },
    name = { type = "string", description = "From folders, only files whose name contains this; * stands for anything" },
    subfolders = { type = "integer", description = "How many levels of folders inside a folder to include, 0 to " .. files.MAX_DEPTH .. ". The user's setting if left out, 0 at first" },
    newest_first = { type = "boolean", description = "true sorts everything by date, false by name. The user's setting if left out, by name at first" },
    view = { type = "string", choices = { "slides", "grid" }, description = "slides (one file, large) or grid (all of them) to begin with. The user's setting if left out, slides at first" },
    start = { type = "integer", description = "Which file to begin with, 1 for the first" },
    language = { type = "string", choices = { "en", "pt" }, description = "en or pt: the language the user speaks. en if left out" },
    forget_notes = { type = "boolean", description = "Start without the notes of the last review" },
  },
  run = function(args)
    local titles, depth = args.titles or {}, args.subfolders or fazai.settings.get("subfolders")
    local mode = args.view or opens_with("slides")
    if #args.paths == 0 then error("Name a folder or at least one file", 0) end
    if #titles > 0 and #titles ~= #args.paths then error("There are " .. #args.paths .. " paths and " .. #titles .. " titles", 0) end
    if depth < 0 or depth > files.MAX_DEPTH then error("subfolders is 0 to " .. files.MAX_DEPTH, 0) end
    local r, problems = start(args.paths, titles, {
      title = args.title, extensions = args.extensions, name = args.name, depth = depth, newest_first = newest_first(args.newest_first),
      mode = mode, start = args.start, lang = args.language == PT and PT or EN, forget_notes = args.forget_notes,
    })
    local out = { "The gallery shows " .. #r.items .. (#r.items == 1 and " file." or " files.") }
    if r.left_out > 0 then out[1] = out[1] .. " " .. r.left_out .. " more were left out: it takes " .. MAX_FILES .. " at a time." end
    if r.stopped then out[1] = out[1] .. " The folders have more files than it looks through; name a smaller folder to see the rest." end
    for i = 1, math.min(#problems, 20) do out[#out + 1] = "Left out: " .. problems[i] end
    if #problems > 0 then out[#out + 1] = files.help() end
    out[#out + 1] = describe(r, r.index)
    return table.concat(out, "\n")
  end,
}

fazai.tool {
  name = "current",
  title = "Looking at the gallery",
  description = "The file the gallery shows, with its path and all notes and verdicts of the review. A PNG or JPEG comes with the picture, for you to look at. Also works after the gallery was closed.",
  params = { image = { type = "boolean", description = "false for the text alone" } },
  run = function(args)
    local r = load()
    if not r then return "Nothing was reviewed yet." end
    local out = {}
    if not fazai.view() then
      out[1] = "The gallery is closed. The last file was:"
    elseif r.mode ~= "slides" then
      out[1] = "The gallery shows " .. (r.mode == "grid" and "all files. The one marked is:" or "the summary. The last file was:")
    end
    out[#out + 1] = describe(r, r.index)
    local liked, rejected = counts(r)
    out[#out + 1] = "\nOf " .. #r.items .. " files the user liked " .. liked .. " and rejected " .. rejected .. "."
    for i, it in ipairs(r.items) do
      if i ~= r.index and (it.verdict or #it.notes > 0) then out[#out + 1] = describe(r, i) end
    end
    local path = r.items[r.index].path
    if args.image == false or not path:lower():match("%.png$") and not path:lower():match("%.jpe?g$") then path = nil end
    -- The file may have gone since; the notes are still worth having.
    local missing = path and files.missing(path)
    if missing then
      out[#out + 1] = missing == "gone" and "The file isn't there any more." or "The user took the gallery's access to this folder back."
      path = nil
    end
    return { text = table.concat(out, "\n"), image = path }
  end,
}

fazai.tool {
  name = "go",
  title = "Moving in the gallery",
  description = "Show another file of the open gallery, or draw it again after its file changed.",
  params = {
    index = { type = "integer", description = "Which file, 1 for the first. The current one if left out" },
    view = { type = "string", choices = { "slides", "grid", "summary" }, description = "slides (one file), grid (all) or summary. slides if left out" },
  },
  run = function(args)
    local r = open_review()
    local mode = args.view or "slides"
    if args.index and (args.index < 1 or args.index > #r.items) then error("There are " .. #r.items .. " files", 0) end
    r.index, r.mode = args.index or r.index, mode
    show(r)
    return describe(r, r.index)
  end,
}

fazai.tool {
  name = "close",
  title = "Closing the gallery",
  description = "Close the gallery. The notes and verdicts are kept.",
  run = function()
    if not fazai.view() then return "The gallery isn't open." end
    fazai.close("review")
    return "Closed."
  end,
}

-- What the user can say while it is open.

local function lang_phrase(lang, match, fn)
  fazai.phrase {
    match = match,
    when = "view",
    run = function(c, said)
      local r = open_review()
      r.lang = lang
      return fn(r, c, said)
    end,
  }
end

local function both(en, pt, fn)
  lang_phrase(EN, en, fn)
  lang_phrase(PT, pt, fn)
end

local function to(r, i)
  if i < 1 then return r.lang == PT and "Este é o primeiro" or "This is the first one" end
  if i > #r.items then return r.lang == PT and "Este é o último" or "This is the last one" end
  r.index = i
  if r.mode == "summary" then r.mode = "slides" end
  show(r)
end

both({ "next", "next one", "next image", "next file", "next slide", "forward" },
  { "próximo", "próxima", "a próxima", "o próximo", "próxima imagem", "próximo arquivo", "seguinte", "avançar", "avança" },
  function(r) return to(r, r.index + 1) end)

both({ "back", "go back", "previous", "previous one", "previous image", "previous file" },
  { "voltar", "volta", "volte", "anterior", "a anterior", "o anterior", "imagem anterior", "arquivo anterior" },
  function(r) return to(r, r.index - 1) end)

both({ "first", "the first one", "first one", "first image", "first file", "go to the first one", "go to the first" },
  { "primeira", "primeiro", "a primeira", "o primeiro", "primeira imagem", "primeiro arquivo", "ir para a primeira" },
  function(r) return to(r, 1) end)

both({ "last", "the last one", "last one", "last image", "last file", "go to the last one", "go to the last" },
  { "última", "último", "a última", "o último", "última imagem", "último arquivo", "ir para a última" },
  function(r) return to(r, #r.items) end)

-- By number, else by title. Anything else was meant for the agent, such as "go to my email".
both({ "go to {n}", "go to number {n}", "go to image {n}", "go to file {n}", "show number {n}", "number {n}", "image {n}", "file {n}" },
  { "ir para {n}", "ir para a {n}", "vai para {n}", "vai para a {n}", "vá para {n}", "vá para a {n}", "número {n}", "imagem {n}", "arquivo {n}", "ir para o {n}", "vá para o {n}", "vai para o {n}", "mostra a {n}", "mostre a {n}" },
  function(r, c, said)
    local n = text.number(c.n)
    if n then
      if n < 1 or n > #r.items then
        return r.lang == PT and "São " .. #r.items .. " arquivos" or "There are " .. #r.items .. " files"
      end
      return to(r, n)
    end
    local want = text.fold(c.n)
    for i, it in ipairs(r.items) do
      if want ~= "" and text.fold(it.title) == want then return to(r, i) end
    end
    return { ask = said }
  end)

both({ "show all", "show me all", "show them all", "show all of them", "all of them", "grid", "overview" },
  { "mostrar todas", "mostrar todos", "mostra todas", "mostra todos", "mostre todas", "mostre todos", "ver todas", "ver todos", "todas", "grade" },
  function(r)
    r.mode = "grid"
    show(r)
  end)

both({ "this one", "show this one", "open this one", "full screen" },
  { "esta", "essa", "este", "esse", "mostra esse", "mostra essa", "mostra esta", "abre esse", "abre essa", "abre esta", "tela cheia" },
  function(r)
    r.mode = "slides"
    show(r)
  end)

-- The default app opens behind the gallery, so the gallery makes room.
local OPEN = { en = "open it in its app", pt = "abrir no aplicativo" }
both({ OPEN.en, "open it", "open the file", "open this file", "open this in its app" },
  { OPEN.pt, "abre no aplicativo", "abra no aplicativo", "abrir o arquivo", "abre o arquivo", "abra o arquivo", "abrir este arquivo", "abre esse arquivo" },
  function(r)
    if r.mode == "summary" then
      return r.lang == PT and "Volte para um arquivo primeiro: diga “esse”" or "Go back to a file first: say “this one”"
    end
    local it = r.items[r.index]
    local ok, why = pcall(fazai.call, "open_file", { path = it.path, label = it.title })
    if not ok then
      if why.kind == "refused" then return r.lang == PT and "Não abri" or "Not opened" end
      error(files.reason(why), 0)
    end
    save(r)
    fazai.close("review")
    return r.lang == PT and "Aberto. Diga “abrir a galeria” para voltar" or "Opened. Say “open the gallery” to come back"
  end)

both({ "note {text}", "take a note {text}", "add a note {text}", "note that {text}" },
  { "nota {text}", "anotar {text}", "anota {text}", "anote {text}", "anota aí {text}", "anote que {text}", "anota que {text}" },
  function(r, c)
    local note = text.clip(text.line(c.text), 500)
    if r.mode == "summary" then
      return r.lang == PT and "Volte para um arquivo primeiro: diga “esse”" or "Go back to a file first: say “this one”"
    end
    local it = r.items[r.index]
    if #it.notes >= MAX_NOTES then
      return r.lang == PT and "Este arquivo já tem " .. MAX_NOTES .. " notas" or "This file already has " .. MAX_NOTES .. " notes"
    end
    it.notes[#it.notes + 1] = note
    show(r)
    return r.lang == PT and "Anotado" or "Noted"
  end)

both({ "delete the note", "delete that note", "delete the last note", "remove the note" },
  { "apagar a nota", "apaga a nota", "apague a nota", "apagar a última nota", "remover a nota" },
  function(r)
    local it = r.items[r.index]
    if #it.notes == 0 then return r.lang == PT and "Este arquivo não tem notas" or "This file has no notes" end
    table.remove(it.notes)
    if #it.notes == 0 then it.notes = fazai.json.array({}) end
    show(r)
  end)

local function judge(verdict)
  return function(r)
    if r.mode == "summary" then r.mode = "slides" end
    local it = r.items[r.index]
    it.verdict = verdict
    show(r)
  end
end

both({ "i like this one", "i like this", "i like it", "i like that one", "keep this one", "like" },
  { "gostei", "gostei dessa", "gostei desta", "gostei desse", "gostei deste", "gosto dessa", "gosto desse", "gosto desta", "curti", "curti essa", "curti esse", "esse sim", "essa sim" },
  judge("liked"))
both({ "reject this one", "reject this", "reject it", "reject", "i don't like this one", "i don't like this", "i don't like it", "not this one" },
  { "rejeitar", "rejeita", "rejeita essa", "rejeita esse", "rejeitar esse", "rejeitar esta", "rejeitar essa", "não gostei", "não gostei dessa", "não gostei desta", "não gostei desse", "essa não", "esse não", "esta não" },
  judge("rejected"))
both({ "undecided", "no verdict", "clear the verdict" },
  { "sem decisão", "tirar a decisão", "ainda não sei" },
  judge(nil))

both({ "summary", "show the summary", "show me the summary" },
  { "resumo", "mostrar o resumo", "mostra o resumo", "mostre o resumo" },
  function(r)
    r.mode = "summary"
    show(r)
  end)

both({ "close", "close it", "close this", "close the gallery", "close gallery" },
  { "fechar", "fecha", "feche", "fechar a galeria", "fecha a galeria", "feche a galeria", "fechar galeria" },
  function(r)
    save(r)
    fazai.close("review")
  end)

local function reopen(lang)
  return function(_, said)
    local r = load()
    if not r then return { ask = said } end
    r.lang, r.mode = lang, "slides"
    show(r)
  end
end
fazai.phrase { match = { "open the gallery", "open the gallery again", "reopen the gallery" }, run = reopen(EN) }
fazai.phrase { match = { "abrir a galeria", "abre a galeria", "abra a galeria", "abrir a galeria de novo", "reabrir a galeria" }, run = reopen(PT) }

-- Folders by voice, without the agent. A name that isn't clear goes to the agent.
local function browse(lang, match, opts)
  fazai.phrase {
    match = match,
    run = function(c, said)
      local folder, refused = files.spoken(c.path)
      if refused then return lang == PT and "Sem acesso a essa pasta" or "Without access to that folder" end
      if not folder then return { ask = said } end
      start({ folder }, {}, {
        lang = lang, mode = opens_with("grid"), extensions = opts.extensions,
        depth = fazai.settings.get("subfolders"), newest_first = newest_first(opts.newest_first),
      })
    end,
  }
end
browse(EN, { "show me the files in {path}", "show the files in {path}", "show me the files from {path}", "show files in {path}", "show me my files in {path}" }, {})
browse(PT, {
  "mostra os arquivos em {path}", "mostre os arquivos em {path}", "mostrar os arquivos em {path}", "mostra os arquivos de {path}", "mostre os arquivos de {path}",
  "mostra os arquivos da pasta {path}", "mostre os arquivos da pasta {path}", "mostrar os arquivos da pasta {path}", "me mostra os arquivos em {path}", "me mostra os arquivos da pasta {path}",
  "mostra os arquivos na pasta {path}", "mostre os arquivos na pasta {path}", "me mostra os arquivos de {path}",
}, {})
browse(EN, { "show me the images in {path}", "show me the pictures in {path}", "show the images in {path}", "show the pictures in {path}" }, { extensions = { "image" } })
browse(PT, { "mostra as imagens em {path}", "mostre as imagens em {path}", "mostrar as imagens em {path}", "mostra as imagens da pasta {path}", "mostre as imagens da pasta {path}", "me mostra as imagens em {path}", "me mostra as imagens da pasta {path}" }, { extensions = { "image" } })
browse(EN, { "show me the latest files in {path}", "show me the newest files in {path}", "show the latest files in {path}" }, { newest_first = true })
browse(PT, { "mostra os últimos arquivos em {path}", "mostre os últimos arquivos em {path}", "me mostra os últimos arquivos em {path}", "mostra os últimos arquivos da pasta {path}" }, { newest_first = true })

local STEP = { right = 1, space = 1, left = -1 }
local ROW = { down = 1, up = -1 }

local function step(r, by)
  local i = r.index + by
  if r.items[i] then
    r.index = i
    show(r)
  end
end

local PRESS = {
  -- An event can't use tools; what the user could have said can.
  open = function(r) fazai.ask(OPEN[r.lang]) end,
  back = function(r) step(r, -1) end,
  next = function(r) step(r, 1) end,
  all = function(r)
    r.mode = "grid"
    show(r)
  end,
}
-- A second press takes the verdict back.
for id, verdict in pairs({ like = "liked", reject = "rejected" }) do
  PRESS[id] = function(r)
    local it = r.items[r.index]
    if it.verdict == verdict then it.verdict = nil else it.verdict = verdict end
    show(r)
  end
end

fazai.on("view", function(e)
  if e.kind == "closed" then return end
  local r = load()
  if not r then return end
  if e.kind == "press" then
    if PRESS[e.item] then PRESS[e.item](r) end
  elseif e.kind == "select" then
    -- Only a cell of the overview stands for a file.
    if r.mode ~= "grid" or not r.items[e.index] then return end
    r.index, r.mode = e.index, "slides"
    show(r)
  elseif e.kind == "key" then
    if STEP[e.key] and r.mode ~= "summary" then
      step(r, STEP[e.key])
    elseif ROW[e.key] and r.mode ~= "summary" then
      step(r, ROW[e.key] * (r.mode == "grid" and e.columns or 1))
    elseif e.key == "enter" and r.mode ~= "slides" then
      r.mode = "slides"
      show(r)
    elseif e.key == "g" then
      r.mode = r.mode == "grid" and "slides" or "grid"
      show(r)
    end
  end
end)

-- What it may no longer read goes from the screen.
fazai.on("settings", function(e)
  if e.key == "folders" and fazai.view() then draw(load()) end
end)
