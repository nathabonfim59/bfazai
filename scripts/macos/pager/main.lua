local got, mode, n = {}, "fullscreen", 0
local function draw() fazai.show { id = "page", title = "Pager", subtitle = "An HTML page", hint = "Say close", mode = mode, html = fazai.read(fazai.plugin_dir .. "/page.html"), assets = "web" } end
fazai.on("view", function(e) n = n + 1 got[#got + 1] = e.kind .. "=" .. fazai.json.encode(e.data or "") if #got > 12 then table.remove(got, 1) end end)
fazai.on("html_changed", function(e) got[#got + 1] = "html_changed=" .. tostring(e.available) end)
fazai.phrase { match = "page {what}", run = function(c)
  if c.what == "log" then local s = table.concat(got, "\n") got = {} return s .. "\nn=" .. n .. " html=" .. (function() local a, b = fazai.html() return tostring(a) .. " " .. tostring(b) end)() end
  if c.what == "close" then fazai.close() return "closed" end
  if c.what == "shoot" then local ok, r = pcall(fazai.call, "screenshot", {}) return "shot " .. tostring(ok) .. " " .. tostring(r):sub(1, 90) end
  mode = c.what draw() return "shown" end }
fazai.phrase { match = "try {what}", run = function(c) fazai.post("page", { ["do"] = c.what }) return "sent" end }
