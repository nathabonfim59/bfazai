local got, mode, n = {}, "window", 0
local function draw()
  fazai.show { id = "main", title = "Designs", subtitle = "Olá, 你好 " .. n, hint = "Say “close”", mode = mode, items = {
    { kind = "heading", text = "Notes" },
    { kind = "text", text = "A line of text that is long enough to need a second line when the view is narrow.", tone = "accent" },
    { kind = "row", items = {
      { kind = "column", weight = 2, items = { { kind = "code", text = "let x = 1\nprint(x)" }, { kind = "stat", title = "Clips", text = "12" } } },
      { kind = "column", weight = 1, items = { { kind = "card", title = "Render", items = { { kind = "progress", value = 0.4 }, { kind = "text", text = "2 of 5 clips" } } }, { kind = "button", id = "go", text = "Approve", tone = "accent" } } },
    } } } }
end
fazai.on("view", function(e) n = n + 1 got[#got + 1] = e.kind .. "=" .. tostring(e.item or e.key or "") if e.kind == "press" then draw() end end)
fazai.phrase { match = "view {what}", run = function(c)
  if c.what == "log" then local s = table.concat(got, ", ") got = {} return s == "" and "nothing" or s end
  if c.what == "close" then fazai.close() return "closed" end
  mode = c.what draw() return "shown " .. c.what end }
fazai.phrase { match = "shoot", run = function() local ok, r = pcall(fazai.call, "screenshot", {}) return "shot " .. tostring(ok) .. " " .. tostring(r):sub(1, 120) end }
