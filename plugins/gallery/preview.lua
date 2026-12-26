-- What a file looks like on screen: an image, readable text, or a card that says what it is.
local text = require("text")
local files = require("files")
local M = {}

local MAX_CHARS = 20000 -- of one file
local MAX_LINES = 400
local MAX_BLOCKS = 80   -- of one Markdown file

local NAMES = {
  en = { video = "Video", audio = "Audio", archive = "Archive", document = "Document", sheet = "Spreadsheet", slides = "Slides", font = "Font", file = "File", image = "Image" },
  pt = { video = "Vídeo", audio = "Áudio", archive = "Compactado", document = "Documento", sheet = "Planilha", slides = "Apresentação", font = "Fonte", file = "Arquivo", image = "Imagem" },
}
local GROUPS = {
  video = "mp4 mkv webm mov avi m4v", audio = "mp3 wav flac ogg opus m4a aac", archive = "zip tar gz xz zst bz2 7z rar",
  document = "pdf doc docx odt epub", sheet = "xls xlsx ods", slides = "ppt pptx odp key", font = "ttf otf woff woff2",
  image = "png jpg jpeg webp gif svg bmp tiff heic avif psd",
}
local group_of = {}
for g, list in pairs(GROUPS) do
  for e in list:gmatch("%S+") do group_of[e] = g end
end

local function size(n)
  local unit = "B"
  for _, u in ipairs({ "KB", "MB", "GB", "TB" }) do
    if n < 1000 then break end
    n, unit = n / 1000, u
  end
  return (unit == "B" or n >= 10) and string.format("%d %s", math.floor(n + 0.5), unit) or string.format("%.1f %s", n, unit)
end

-- "PNG image · 240 KB · 2026-12-24 14:02"
function M.details(it, lang)
  local out = {}
  local e = files.extension(files.base(it.path))
  local g = NAMES[lang][group_of[e] or "file"]
  out[1] = e == "" and g or g .. " " .. e:upper()
  if it.size then out[#out + 1] = size(it.size) end
  if it.modified then out[#out + 1] = os.date("%Y-%m-%d %H:%M", it.modified) end
  return table.concat(out, " · ")
end

-- The start of a text file and whether that is all of it; nil and the reason when it isn't text.
local function content(path)
  local ok, s = pcall(fazai.read, path)
  if not ok then return nil, files.reason(s) end
  if s:sub(1, 3) == "\u{feff}" then s = s:sub(4) end
  if s:find("\0", 1, true) or not utf8.len(s) then return nil end
  s = s:gsub("\r\n?", "\n")
  local stop, lines = 0, 0
  while lines < MAX_LINES do
    local at = s:find("\n", stop + 1, true)
    if not at then return text.clip(s, MAX_CHARS), utf8.len(s) <= MAX_CHARS end
    stop, lines = at, lines + 1
  end
  local cut = s:sub(1, stop - 1)
  return text.clip(cut, MAX_CHARS), stop == #s and utf8.len(cut) <= MAX_CHARS
end

local function inline(s)
  s = s:gsub("!%[([^%]]*)%]%b()", "%1"):gsub("%[([^%]]+)%]%b()", "%1")
  return (s:gsub("%*%*(.-)%*%*", "%1"):gsub("__(.-)__", "%1"):gsub("`([^`]+)`", "%1"))
end

-- Markdown as headings, paragraphs and code. It isn't a full reader: what it doesn't know stays
-- as it is written.
local function markdown(s)
  local out, para, code = {}, {}, nil
  local function flush()
    if #para > 0 then out[#out + 1] = { kind = "text", text = table.concat(para, "\n") } end
    para = {}
  end
  for l in (s .. "\n"):gmatch("([^\n]*)\n") do
    if #out >= MAX_BLOCKS then return out, false end
    if code then
      if l:match("^%s*```") then
        if #code > 0 then out[#out + 1] = { kind = "code", text = table.concat(code, "\n") } end
        code = nil
      else
        code[#code + 1] = l
      end
    elseif l:match("^%s*```") then
      flush()
      code = {}
    elseif l:match("^#+%s+%S") then
      flush()
      out[#out + 1] = { kind = "heading", text = inline(l:match("^#+%s+(.-)%s*#*$")) }
    elseif l:match("^%s*%-%-%-+%s*$") or l:match("^%s*%*%*%*+%s*$") then
      flush()
      out[#out + 1] = { kind = "divider" }
    elseif l:match("^%s*$") then
      flush()
    else
      para[#para + 1] = inline((l:gsub("^(%s*)[-*+]%s+", "%1• ")))
    end
  end
  flush()
  if code and #code > 0 then out[#out + 1] = { kind = "code", text = table.concat(code, "\n") } end
  return out, true
end

local function card(it, lang, why)
  return {
    kind = "card",
    title = it.title,
    items = { { kind = "text", text = M.details(it, lang), caption = why } },
  }
end

local WORDS = {
  en = { gone = "The file isn't there any more", shut = "The gallery may not read this folder any more", part = "Only the start of the file is shown", empty = "The file is empty", no = "It can't be shown here" },
  pt = { gone = "O arquivo não existe mais", shut = "A galeria não pode mais ler esta pasta", part = "Só o começo do arquivo aparece", empty = "O arquivo está vazio", no = "Não dá para mostrar aqui" },
}

-- The file itself, large.
function M.large(it, lang)
  local w = WORDS[lang]
  local missing = files.missing(it.path)
  if missing then return { kind = "text", title = it.title, text = w[missing], tone = "warn" } end
  local kind = files.kind(files.base(it.path))
  if kind == "image" then return { kind = "image", path = it.path } end
  if kind == "other" then return card(it, lang, w.no) end
  local s, all = content(it.path)
  if not s then return card(it, lang, all or w.no) end
  if not s:find("%S") then return card(it, lang, w.empty) end
  local items
  if kind == "markdown" then
    local whole
    items, whole = markdown(s)
    all = all and whole
  else
    items = { { kind = kind, text = s } }
  end
  if not all then items[#items + 1] = { kind = "text", text = w.part, tone = "accent" } end
  return { kind = "column", items = items }
end

-- The file as one cell of the overview.
function M.small(it, lang, caption)
  local missing = files.missing(it.path)
  if missing then
    return { kind = "text", title = it.title, text = WORDS[lang][missing], tone = "warn", caption = caption }
  end
  if files.kind(files.base(it.path)) == "image" then
    return { kind = "image", path = it.path, title = it.title, caption = caption }
  end
  return { kind = "text", title = it.title, text = M.details(it, lang), caption = caption }
end

return M
