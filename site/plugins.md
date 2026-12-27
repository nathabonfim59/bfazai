---
title: Plugins
---

# Plugins

Um plugin dá ao bfazai ferramentas para o agente, frases que rodam na hora e telas próprias. Os plugins funcionam com os três agentes.

## Os que já vêm

Sete já vêm ligados. Ligue e desligue na página **Plugins** da janela.

![Página Plugins com os sete plugins que vêm com o bfazai](../docs/images/pt/plugins.webp)

| Plugin | O que faz |
|---|---|
| Browser | Lê e usa a aba aberta, pela [extensão](./instalar#extensao-do-navegador) |
| ttb | Acompanha e dirige seus agentes e terminais no [ttb](https://github.com/nathabonfim59/ttb) |
| Gallery | Mostra os arquivos de uma pasta em tela cheia, para revisar por voz |
| Canvas | Mostra uma tela feita pelo agente para o seu pedido |
| Automations | Guarda um fluxo que deu certo e repete pelo nome, sem o agente |
| Notes for apps | Lembra como você gosta das coisas em cada app |
| Reminders | Avisa na hora marcada, ou quando um agente no ttb termina |

Algumas frases rodam direto, sem agente e sem gastar tokens: “mostra os arquivos em downloads”, “quais agentes precisam de mim”.

Um lembrete aparece assim:

![Lembrete na tela, com botões para abrir, adiar ou concluir](../docs/images/reminder.webp)

## Instalar um plugin

```sh
bfazai plugin install arquivo.zip
```

O bfazai mostra tudo o que o plugin quer poder fazer: sites, comandos, pastas. Ele só liga depois do seu sim, e aí usa o que está na lista sem perguntar de novo. Instale só de quem você confia.

## Fazer o seu

**Por voz:** resolva algo com o agente e diga *“faz um plugin disso”*. Ele escreve, e você aprova antes de instalar.

**À mão:** um plugin é uma pasta com um `plugin.json` e um `main.lua`.

```sh
bfazai plugin new meu-plugin
bfazai plugin check meu-plugin
bfazai plugin install --link meu-plugin   # recarrega quando você salva
bfazai plugin pack meu-plugin             # faz o zip
```

Uma frase com uma parte livre, que passa o pedido ao agente:

```lua
fazai.phrase {
  match = { "abre o projeto {nome}", "open project {nome}" },
  run = function(c)
    return { ask = "Abre o projeto " .. c.nome .. " no meu editor" }
  end,
}
```

O [guia](https://github.com/nathabonfim59/bfazai/blob/main/docs/plugins.md) e a [referência da API](https://github.com/nathabonfim59/bfazai/blob/main/docs/plugins-api.md), em inglês, têm exemplos completos, com HTTP, comandos e páginas HTML.
