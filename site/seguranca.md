---
title: Segurança e privacidade
---

# Segurança e privacidade

O bfazai age como você no computador. Estas são as proteções que ele tem, e até onde elas vão.

## Mexeu, parou

Encoste no mouse ou no teclado e ele para na hora:

![Cápsula em pausa: “You moved the mouse”, com Cancel e Continue](../docs/images/capsule-paused.webp)

Escolha **Continue** para seguir. No Linux isso depende do [grupo `input`](./instalar#linux). Por padrão, se o bfazai não consegue perceber a sua mão, ele não age.

## Quando ele pergunta

Em **Settings › Ask before**:

| Opção | O que faz |
|---|---|
| Important steps | Pergunta nos passos importantes. É o padrão |
| Every change | Pergunta antes de cada mudança |
| Commands only | Pergunta só antes de comandos |
| Yolo | Não pergunta quase nada, nem para comandos |

Fora do Yolo, comandos sempre pedem o seu sim. Com `bfazai ctl yolo off` você volta ao padrão.

![Página Settings com as opções de Ask before](../docs/images/settings.webp)

## O que sai do computador

- **A sua voz fica.** O Hex transcreve na própria máquina.
- **O texto do pedido vai** para o agente que você escolheu.
- **A tela vai como imagem parada** quando o agente precisa olhar. O que estiver visível nela vai junto, então feche o que for privado.
- **Páginas e arquivos que ele lê** para fazer a tarefa também vão para o agente.

Nenhuma captura de tela é gravada em disco. O histórico guarda só o texto e o resumo dos passos.

## O que ele não garante

- **Não é uma sandbox.** Um comando aprovado roda com as suas permissões.
- **Páginas e documentos podem tentar enganar o agente** com instruções escondidas. Leia a pergunta antes de permitir.
- **LLM local ainda não funciona.** Na v0.5.0 o OpenCode só entra com provedores em que você tem login e com modelos que enxergam imagem.
- **Windows, macOS e ARM foram pouco usados.** Veja [o que foi testado em cada sistema](https://github.com/nathabonfim59/bfazai/blob/main/docs/parity.md).
