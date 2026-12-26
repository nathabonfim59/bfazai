-- Comparing what people say: case, accents and punctuation don't count, numbers may be words.
-- automations, canvas, gallery, notes and reminders each have a copy, because a plugin can only load its own
-- files; a test keeps the copies equal.
local M = {}

local plain = {
  ["á"] = "a", ["à"] = "a", ["â"] = "a", ["ã"] = "a", ["ä"] = "a", ["å"] = "a",
  ["Á"] = "a", ["À"] = "a", ["Â"] = "a", ["Ã"] = "a", ["Ä"] = "a", ["Å"] = "a",
  ["é"] = "e", ["è"] = "e", ["ê"] = "e", ["ë"] = "e", ["É"] = "e", ["È"] = "e", ["Ê"] = "e", ["Ë"] = "e",
  ["í"] = "i", ["ì"] = "i", ["î"] = "i", ["ï"] = "i", ["Í"] = "i", ["Ì"] = "i", ["Î"] = "i", ["Ï"] = "i",
  ["ó"] = "o", ["ò"] = "o", ["ô"] = "o", ["õ"] = "o", ["ö"] = "o",
  ["Ó"] = "o", ["Ò"] = "o", ["Ô"] = "o", ["Õ"] = "o", ["Ö"] = "o",
  ["ú"] = "u", ["ù"] = "u", ["û"] = "u", ["ü"] = "u", ["Ú"] = "u", ["Ù"] = "u", ["Û"] = "u", ["Ü"] = "u",
  ["ç"] = "c", ["Ç"] = "c", ["ñ"] = "n", ["Ñ"] = "n",
  ["’"] = "", ["‘"] = "", ["“"] = "", ["”"] = "", ["…"] = "", ["º"] = "", ["ª"] = "", ["¿"] = "", ["¡"] = "",
  ["–"] = " ", ["—"] = " ", ["\u{a0}"] = " ",
}

function M.trim(s)
  return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end

-- One line without control characters or the invisible ones that change how text reads.
function M.line(s)
  s = tostring(s):gsub("%c", " "):gsub("\xE2\x80[\x8B-\x8F\xA8-\xAE]", ""):gsub("\xE2\x81[\xA0-\xAF]", "")
  return M.trim((s:gsub("%s+", " ")))
end

function M.fold(s)
  s = s:gsub("[\xC2-\xF4][\x80-\xBF]+", plain):lower()
  s = s:gsub("'", ""):gsub("%p", " ")
  return M.trim((s:gsub("%s+", " ")))
end

function M.words(s)
  local out = {}
  for w in s:gmatch("%S+") do out[#out + 1] = w end
  return out
end

-- At most n characters, without cutting one in half.
function M.clip(s, n)
  local len = utf8.len(s)
  if not len or len <= n then return s end
  return s:sub(1, utf8.offset(s, n) - 1) .. "…"
end

local units = {
  zero = 0, one = 1, two = 2, three = 3, four = 4, five = 5, six = 6, seven = 7, eight = 8, nine = 9,
  ten = 10, eleven = 11, twelve = 12, thirteen = 13, fourteen = 14, fifteen = 15, sixteen = 16,
  seventeen = 17, eighteen = 18, nineteen = 19,
  um = 1, uma = 1, dois = 2, duas = 2, tres = 3, quatro = 4, cinco = 5, seis = 6, sete = 7, oito = 8,
  nove = 9, dez = 10, onze = 11, doze = 12, treze = 13, quatorze = 14, catorze = 14, quinze = 15,
  dezesseis = 16, dezessete = 17, dezoito = 18, dezenove = 19,
  first = 1, second = 2, third = 3, fourth = 4, fifth = 5, sixth = 6, seventh = 7, eighth = 8,
  ninth = 9, tenth = 10,
  primeiro = 1, primeira = 1, segundo = 2, segunda = 2, terceiro = 3, terceira = 3, quarto = 4,
  quarta = 4, quinto = 5, quinta = 5, sexto = 6, sexta = 6, setimo = 7, setima = 7, oitavo = 8,
  oitava = 8, nono = 9, nona = 9, decimo = 10, decima = 10,
}
local tens = {
  twenty = 20, thirty = 30, forty = 40, fifty = 50, sixty = 60, seventy = 70, eighty = 80, ninety = 90,
  vinte = 20, trinta = 30, quarenta = 40, cinquenta = 50, sessenta = 60, setenta = 70, oitenta = 80,
  noventa = 90,
}
local hundreds = {
  cem = 100, cento = 100, duzentos = 200, duzentas = 200, trezentos = 300, trezentas = 300,
  quatrocentos = 400, quatrocentas = 400, quinhentos = 500, quinhentas = 500,
}
local before = {
  the = true, number = true, image = true, picture = true, slide = true, design = true, file = true,
  o = true, a = true, numero = true, imagem = true, foto = true, arquivo = true,
}

-- The number in "12", "number twelve", "the third one", "vinte e três" or "a terceira"; else nil.
function M.number(s)
  local w = M.words(M.fold(s))
  while #w > 1 and before[w[1]] do table.remove(w, 1) end
  if #w > 1 and (w[#w] == "one" or before[w[#w]]) and w[#w] ~= "a" and w[#w] ~= "o" then table.remove(w) end
  if #w == 1 then
    local digits, rest = w[1]:match("^(%d+)(%a*)$")
    if digits and #digits < 7 and (rest == "" or rest == "st" or rest == "nd" or rest == "rd" or rest == "th" or rest == "a" or rest == "o") then
      return math.tointeger(tonumber(digits))
    end
  end
  local total, scale = 0, 1000
  local seen = false
  for i, x in ipairs(w) do
    if (x == "and" or x == "e") and seen and i < #w then
      -- "vinte e três", "a hundred and two"
    elseif units[x] and scale > 1 and not (scale == 10 and units[x] > 9) then
      total, scale, seen = total + units[x], 1, true
    elseif x == "hundred" and (not seen or (scale == 1 and total < 10)) then
      total, scale, seen = (seen and total or 1) * 100, 100, true
    elseif tens[x] and scale > 10 then
      total, scale, seen = total + tens[x], 10, true
    elseif hundreds[x] and scale > 100 then
      total, scale, seen = total + hundreds[x], 100, true
    else
      return nil
    end
  end
  if seen then return total end
  return nil
end

return M
