---
title: Usar
---

# Usar

Aperte o atalho, fale e aperte de novo para enviar. No Linux o atalho é o que você criou no compositor; no Windows e no macOS ele já vem pronto. Veja [Atalhos](./atalhos).

## O primeiro pedido

Comece por algo pequeno:

- “Abre o Hacker News em uma aba nova”
- “Abaixa um pouco o volume”
- “Me lembra de ler esse artigo às 18h”

A cápsula mostra o que ele entendeu enquanto você fala:

![Cápsula ouvindo: “Pega as PRs abertas e cria uma tela para eu ver”](../docs/images/capsule-listening.webp)

E cada passo que ele dá:

![Cápsula no passo “Abrindo Pull requests”](../docs/images/pt/capsule-acting.webp)

No fim, a resposta. Deixe o mouse em cima para ela não sumir. Dá para selecionar e copiar o texto.

![Cápsula com a resposta sobre 13 PRs abertas](../docs/images/pt/capsule-done.webp)

Aperte o atalho durante uma tarefa e ele para e ouve. Use isso para corrigir o caminho: “não, no outro repositório”.

## Quando ele pergunta

Antes de rodar um comando, o bfazai mostra o comando inteiro. **Enter** permite e **Esc** recusa.

![Cápsula perguntando se pode rodar “gh pr merge 91 --squash”](../docs/images/pt/capsule-approval.webp)

Quanto ele pergunta é você quem define, em [Segurança e privacidade](./seguranca).

## Peça uma tela

O agente pode montar uma tela para você decidir com calma. Este foi um pedido de verdade: *“Pega as PRs abertas do PBVEX e cria um artefato em tela cheia para eu ver”*. Você escolhe nos botões, envia, e ele segue com as suas decisões.

![Tela com 13 PRs, a recomendação para cada uma e os botões Merge, Esperar, Fechar e Abrir](../docs/images/canvas-prs.webp)

Para telas em HTML como esta, ligue **Telas em HTML** nas configurações. No Linux elas precisam do `webkitgtk-6.0` e do `gtk4-layer-shell`.

## A janela

`bfazai window` abre as conversas, as configurações, os plugins e o que falta na instalação.

![Página Conversas: pedidos à esquerda, passos e respostas à direita](../docs/images/pt/conversations.webp)

Em **Configurações** você escolhe o agente, o modelo e quando ele deve perguntar:

![Página Configurações: agente, modelo, esforço e quando perguntar](../docs/images/pt/settings.webp)

- **Idioma da conversa** define o idioma da conversa: português, inglês ou automático.
- **Idioma da interface** muda o idioma da janela, da cápsula e do menu da bandeja. No automático, segue o do sistema.
- **Voz** liga as [respostas em voz alta](./voz).

## Pelo terminal

```sh
bfazai ctl talk            # começa a ouvir; de novo, envia
bfazai ctl type            # digita um pedido na cápsula
bfazai ctl ask "abre meu email"
bfazai ctl cancel          # para a tarefa
bfazai ctl resume          # continua depois de uma pausa
bfazai window settings     # abre uma página da janela
bfazai help                # todos os comandos
```
