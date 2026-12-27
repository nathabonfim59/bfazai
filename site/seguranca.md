---
title: Segurança e privacidade
---

# Segurança e privacidade

O bfazai age como você no computador. Estas são as proteções que ele tem, e até onde elas vão.

## Mexeu, parou

Encoste no mouse ou no teclado e ele para na hora:

![Cápsula em pausa: “You moved the mouse”, com Cancel e Continue](../docs/images/capsule-paused.webp)

Escolha **Continuar** para seguir. No Linux isso depende do [grupo `input`](./instalar#linux). Por padrão, se o bfazai não consegue perceber a sua mão, ele não age.

## Quando ele pergunta

Em **Configurações › Perguntar antes de**:

| Opção | O que faz |
|---|---|
| Passos importantes | Pergunta nos passos importantes. É o padrão |
| Toda mudança | Pergunta antes de cada mudança |
| Só comandos | Pergunta só antes de comandos |
| Yolo | Não pergunta quase nada, nem para comandos |

Fora do Yolo, comandos sempre pedem o seu sim. Com `bfazai ctl yolo off` você volta ao padrão.

![Página Configurações com as opções de Perguntar antes de](../docs/images/settings.webp)

## O que sai do computador

- **A sua voz fica.** O Hex transcreve na própria máquina.
- **O texto do pedido vai** para o agente que você escolheu. Com um [LLM local](./instalar#llm-local), o modelo também roda na sua máquina.
- **A tela vai como imagem parada** quando o agente precisa olhar. O que estiver visível nela vai junto, então feche o que for privado.
- **Páginas e arquivos que ele lê** para fazer a tarefa também vão para o agente.

Nenhuma captura de tela é gravada em disco. O histórico guarda só o texto e o resumo dos passos.

## O que ele não garante

- **Não é uma sandbox.** Um comando aprovado roda com as suas permissões.
- **Páginas e documentos podem tentar enganar o agente** com instruções escondidas. Leia a pergunta antes de permitir.
- **Windows, macOS e ARM foram pouco usados.** Veja [o que foi testado em cada sistema](https://github.com/nathabonfim59/bfazai/blob/main/docs/parity.md).
