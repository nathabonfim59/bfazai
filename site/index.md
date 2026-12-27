---
layout: page
sidebar: false
title: Controle o computador por voz
---

<Landing>

```lua
fazai.phrase {
  match = "abre o projeto {nome}",
  run = function(c)
    return { ask = "Abre o projeto "
      .. c.nome .. " no meu editor" }
  end,
}
```

</Landing>
