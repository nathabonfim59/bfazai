---
layout: page
sidebar: false
title: Control your computer by voice
---

<Landing>

```lua
fazai.phrase {
  match = "open project {name}",
  run = function(c)
    return { ask = "Open the project "
      .. c.name .. " in my editor" }
  end,
}
```

</Landing>
