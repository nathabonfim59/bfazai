---
title: Instalar
---

# Instalar

São três passos: um agente logado, o Hex para a voz e o bfazai. No fim, `bfazai doctor` diz o que ainda falta e como resolver.

## 1. Tenha um agente logado

Basta um. O bfazai usa o login que já existe no seu computador.

| Agente | Como entrar |
|---|---|
| [Claude Code](https://claude.com/claude-code) (padrão) | `claude auth login`, com o seu plano do Claude |
| [Codex](https://github.com/openai/codex) | `codex login`, com o seu plano do ChatGPT |
| [OpenCode](https://opencode.ai) | `opencode auth login`. Precisa também do `curl` |

### LLM local

Dá para usar um modelo que roda na sua própria máquina, pelo OpenCode:

1. Rode o modelo no Ollama, no LM Studio, no vLLM ou em outro programa de LLM local. Escolha um que enxergue imagem, porque o agente precisa olhar a tela.
2. O OpenCode encontra sozinho o Ollama, o LM Studio e o vLLM que estão rodando na mesma máquina. Para outro programa ou outro endereço, [configure o provedor no OpenCode](https://opencode.ai/docs/providers/).
3. No bfazai, abra `bfazai window settings`, escolha **OpenCode** em **Agente** e ligue **Modelos próprios e locais**.
4. Escolha o seu modelo em **Modelo**. O nome vem com o provedor, como `ollama/qwen3-vl:8b`.

![Lista de modelos com os do Ollama e do LM Studio](../docs/images/pt/settings-local.webp)

A opção também vale para os outros agentes. A lista mostra os modelos de sempre e, depois, os que você configurou:

| Agente | De onde vêm os seus modelos |
|---|---|
| OpenCode | dos provedores do `opencode.json` e do que ele encontra rodando na máquina |
| Codex | do `~/.codex/config.toml` e dos perfis, como `provedor/modelo` |
| Claude Code | do `~/.claude/settings.json`: `model`, `modelPicker`, `modelOverrides` e as variáveis `ANTHROPIC_…_MODEL` em `env` |

No terminal, `bfazai models opencode custom` mostra a mesma lista. Se o modelo escolhido não estiver no ar, o bfazai avisa e não troca por outro. Modelos locais que controlam bem o computador pedem uma máquina forte.

## 2. Instale o Hex, para falar

O [Hex](https://github.com/anomalyco/hex/releases/latest) transcreve a sua voz no próprio computador. Instale, abra e deixe rodando. Na primeira vez ele baixa um modelo de voz. O idioma do ditado se escolhe no Hex.

Sem o Hex, você ainda pode digitar os pedidos.

## 3. Instale o bfazai

Vá para o seu sistema: [Linux](#linux), [macOS](#macos) ou [Windows](#windows).

### Linux

Precisa de glibc 2.34 ou mais nova (Debian 12, Ubuntu 22.04) e de um compositor Wayland com `wlr-screencopy`, mouse virtual e teclado virtual, como **niri** ou **sway**. GNOME e KDE não têm isso.

Em processador ARM, troque o nome do arquivo pelo da [tabela](#todos-os-arquivos).

::: code-group

```sh [Arch]
curl -fLO https://github.com/nathabonfim59/bfazai/releases/download/v0.6.1/bfazai-0.6.1-1-x86_64.pkg.tar.zst
sudo pacman -U ./bfazai-0.6.1-1-x86_64.pkg.tar.zst
```

```sh [Debian e Ubuntu]
curl -fLO https://github.com/nathabonfim59/bfazai/releases/download/v0.6.1/bfazai_0.6.1-1_amd64.deb
sudo apt install ./bfazai_0.6.1-1_amd64.deb
```

```sh [Fedora]
sudo dnf install https://github.com/nathabonfim59/bfazai/releases/download/v0.6.1/bfazai-0.6.1-1.x86_64.rpm
```

```sh [Outras]
curl -fLO https://github.com/nathabonfim59/bfazai/releases/download/v0.6.1/bfazai-0.6.1-linux-x86_64.tar.zst
tar --zstd -xf bfazai-0.6.1-linux-x86_64.tar.zst
sudo cp -r bfazai-0.6.1-linux-x86_64/usr/. /usr/
```

:::

No Arch, baixe o arquivo antes, como acima. Com o link direto, o `pacman` procura um arquivo de assinatura do pacote (`.sig`) que a release não tem, e para.

**Deixe o bfazai perceber quando você mexe no mouse.** Entre no grupo `input`, saia da sessão e entre de novo:

```sh
sudo usermod -aG input $USER
```

**Crie os atalhos** no seu compositor. No niri, cole dentro de `binds { … }`, em `~/.config/niri/config.kdl`:

```
Mod+Alt+Space hotkey-overlay-title="bfazai: talk" { spawn "bfazai" "ctl" "talk"; }
Mod+Alt+Return hotkey-overlay-title="bfazai: type" { spawn "bfazai" "ctl" "type"; }
```

Usa sway, quer outras teclas ou não funcionou? Veja [Atalhos](./atalhos#linux).

**Quer respostas faladas?** No Linux é preciso [instalar uma voz](./voz).

Agora [abra e confira](#_4-abra-e-confira).

### macOS

Precisa do macOS 15 ou mais novo.

1. Baixe o zip para [Apple silicon](https://github.com/nathabonfim59/bfazai/releases/download/v0.6.1/bfazai-0.6.1-macos-arm64.zip) ou para [Intel](https://github.com/nathabonfim59/bfazai/releases/download/v0.6.1/bfazai-0.6.1-macos-x86_64.zip) e abra.
2. Arraste o `bfazai.app` para **Aplicativos** e abra o app. O macOS vai bloquear, porque o app não é registrado na Apple.
3. Vá em **Ajustes do Sistema › Privacidade e Segurança** e escolha **Abrir Mesmo Assim**.
4. Na mesma tela, ligue o bfazai em **Acessibilidade**, **Monitoramento de Entrada** e **Gravação de Tela e Áudio do Sistema**. Depois feche e abra o app.

O macOS pede essas permissões de novo a cada versão nova do bfazai.

Os atalhos já vêm prontos: Control+Option+Shift+V para falar e Control+Option+Shift+Espaço para digitar. [Veja como trocar](./atalhos#macos). Para usar os comandos desta documentação no Terminal, crie um apelido:

```sh
alias bfazai=/Applications/bfazai.app/Contents/MacOS/bfazai
```

### Windows

1. Baixe o instalador para [x64](https://github.com/nathabonfim59/bfazai/releases/download/v0.6.1/bfazai-0.6.1-windows-x86_64-setup.exe) ou para [ARM](https://github.com/nathabonfim59/bfazai/releases/download/v0.6.1/bfazai-0.6.1-windows-arm64-setup.exe) e abra.
2. Se o SmartScreen avisar, escolha **Mais informações › Executar assim mesmo**.
3. Siga até o fim. Ele instala só para você e não pede administrador.

Para atualizar, rode o instalador da versão nova. Se preferir sem instalador, baixe o zip na [lista de arquivos](#todos-os-arquivos), extraia em uma pasta que vá ficar e abra o `bfazaiw.exe`.

Os atalhos já vêm prontos: Ctrl+Alt+Shift+V para falar e Ctrl+Alt+Shift+Espaço para digitar. [Veja como trocar](./atalhos#windows). No terminal, use o `bfazai.exe`, que o instalador põe em `%LOCALAPPDATA%\Programs\bfazai`.

## 4. Abra e confira {#_4-abra-e-confira}

```sh
bfazai doctor         # o que falta, e como resolver
bfazai autostart on   # abre junto com a sessão
bfazai                # abre agora
```

A página **Instalação** da janela (`bfazai window setup`) mostra o mesmo que o `doctor`. Quando está tudo certo:

![Página Instalação do bfazai com todos os itens verdes](../docs/images/pt/setup.webp)

Quando falta algo, a linha em vermelho diz o que fazer:

![Página Instalação do bfazai com problemas e a solução de cada um](../docs/images/pt/setup-problems.webp)

Tudo verde? Faça o [primeiro pedido](./usar).

## Extensão do navegador

Opcional, mas vale a pena: com ela o agente lê a página como texto, sem depender de imagens da tela.

```sh
bfazai browser install
```

O comando mostra uma pasta. Abra `chrome://extensions`, ligue o **Modo do desenvolvedor**, escolha **Carregar sem compactação** e aponte para essa pasta. Funciona no Chrome, Chromium, Edge, Brave e Helium.

## Todos os arquivos

| Sistema | x64 | ARM |
|---|---|---|
| Arch | [.pkg.tar.zst](https://github.com/nathabonfim59/bfazai/releases/download/v0.6.1/bfazai-0.6.1-1-x86_64.pkg.tar.zst) | [.pkg.tar.zst](https://github.com/nathabonfim59/bfazai/releases/download/v0.6.1/bfazai-0.6.1-1-aarch64.pkg.tar.zst) |
| Debian e Ubuntu | [.deb](https://github.com/nathabonfim59/bfazai/releases/download/v0.6.1/bfazai_0.6.1-1_amd64.deb) | [.deb](https://github.com/nathabonfim59/bfazai/releases/download/v0.6.1/bfazai_0.6.1-1_arm64.deb) |
| Fedora | [.rpm](https://github.com/nathabonfim59/bfazai/releases/download/v0.6.1/bfazai-0.6.1-1.x86_64.rpm) | [.rpm](https://github.com/nathabonfim59/bfazai/releases/download/v0.6.1/bfazai-0.6.1-1.aarch64.rpm) |
| Outros Linux | [.tar.zst](https://github.com/nathabonfim59/bfazai/releases/download/v0.6.1/bfazai-0.6.1-linux-x86_64.tar.zst) | [.tar.zst](https://github.com/nathabonfim59/bfazai/releases/download/v0.6.1/bfazai-0.6.1-linux-arm64.tar.zst) |
| macOS | [.zip](https://github.com/nathabonfim59/bfazai/releases/download/v0.6.1/bfazai-0.6.1-macos-x86_64.zip) | [.zip](https://github.com/nathabonfim59/bfazai/releases/download/v0.6.1/bfazai-0.6.1-macos-arm64.zip) |
| Windows | [.exe](https://github.com/nathabonfim59/bfazai/releases/download/v0.6.1/bfazai-0.6.1-windows-x86_64-setup.exe), [.zip](https://github.com/nathabonfim59/bfazai/releases/download/v0.6.1/bfazai-0.6.1-windows-x86_64.zip) | [.exe](https://github.com/nathabonfim59/bfazai/releases/download/v0.6.1/bfazai-0.6.1-windows-arm64-setup.exe), [.zip](https://github.com/nathabonfim59/bfazai/releases/download/v0.6.1/bfazai-0.6.1-windows-arm64.zip) |

Para conferir o que baixou, use o [SHA256SUMS](https://github.com/nathabonfim59/bfazai/releases/download/v0.6.1/SHA256SUMS). Versões novas saem na [página de releases](https://github.com/nathabonfim59/bfazai/releases).
