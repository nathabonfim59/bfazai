---
title: Atalhos
---

# Atalhos

Você precisa de dois: um para falar e outro para digitar. Eles valem em qualquer programa. Vá para o seu sistema: [Windows](#windows), [macOS](#macos) ou [Linux](#linux).

| | Falar | Digitar |
|---|---|---|
| **Windows** | Ctrl+Alt+Shift+V | Ctrl+Alt+Shift+Espaço |
| **macOS** | Control+Option+Shift+V | Control+Option+Shift+Espaço |
| **Linux** | Você cria | Você cria |

## Windows

Os atalhos já funcionam quando o bfazai está aberto. Para trocar:

1. Abra a janela do bfazai pelo ícone perto do relógio e vá em **Configurações**.
2. Desça até **Atalhos** e clique em **Mudar…** no atalho que quer trocar.

![Atalhos nas configurações, com os botões Mudar e Remover](../docs/images/pt/shortcuts.webp)

3. Aperte as teclas novas, todas juntas. **Esc** mantém as antigas.

![O atalho de falar esperando as teclas novas](../docs/images/pt/shortcuts-change.webp)

Vale na hora. Use pelo menos duas entre Ctrl, Alt, Shift e Win, mais uma tecla; ou uma delas com uma tecla de função, como Ctrl+F9. Se outro programa já usa a combinação, o bfazai avisa e espera outra. **Remove** deixa sem atalho.

Você pode apertar uma vez para começar e outra para enviar, ou segurar enquanto fala e soltar.

## macOS

É igual ao [Windows](#windows): **Configurações › Atalhos › Mudar…** e aperte as teclas novas. As modificadoras são Control, Option, Shift e Command.

Se o atalho não responde, confira se o bfazai está ligado em **Ajustes do Sistema › Privacidade e Segurança**, em **Acessibilidade** e em **Monitoramento de Entrada**. Depois feche e abra o app.

## Linux

No Wayland, um programa não pode capturar teclas por conta própria: quem cuida dos atalhos globais é o compositor. Por isso eles ficam na configuração do niri ou do sway e chamam `bfazai ctl`.

### niri

1. Abra `~/.config/niri/config.kdl` e ache o bloco `binds { … }`.
2. Cole **dentro** dele:

```
Mod+Alt+Space hotkey-overlay-title="bfazai: talk" { spawn "bfazai" "ctl" "talk"; }
Mod+Alt+Return hotkey-overlay-title="bfazai: type" { spawn "bfazai" "ctl" "type"; }
```

3. Salve. O niri recarrega sozinho. Para achar erros, rode `niri validate`.

Para usar outras teclas, troque só o começo da linha: `Mod+Alt+Space` pode virar `Ctrl+Alt+V` ou `Mod+F9`, por exemplo.

### sway

1. Cole no fim de `~/.config/sway/config`:

```
bindsym $mod+Mod1+space exec bfazai ctl talk
bindsym $mod+Mod1+Return exec bfazai ctl type
```

2. Rode `swaymsg reload`.

Para usar outras teclas, troque o trecho depois de `bindsym`, por exemplo `Ctrl+Mod1+v`.

`Mod` costuma ser a tecla Super (a do Windows), e `Mod1` é o Alt.

### Outros compositores

Ligue uma tecla a cada comando: `bfazai ctl talk` e `bfazai ctl type`. A página **Instalação** da janela tem as linhas do niri ou do sway prontas para copiar.

### Escolha teclas livres

O atalho vale em todos os programas, e o compositor fica com a combinação só para ele. Evite as que você usa em outro lugar, como Ctrl+C ou Alt+Tab. Prefira duas teclas modificadoras mais uma.

## Não funcionou?

Rode no terminal:

```sh
bfazai ctl talk
```

- **A cápsula apareceu:** o bfazai está bem, e o problema é o atalho. Veja se a combinação já está em uso e se você recarregou a configuração.
- **`bfazai is not running`:** abra o bfazai. Para ele abrir com a sessão, `bfazai autostart on`.
- **Só falha pelo atalho:** o compositor pode não achar o programa. Troque `bfazai` pelo caminho completo, que o `which bfazai` mostra.

## Outros comandos para teclas

```sh
bfazai ctl cancel     # para a tarefa
bfazai ctl resume     # continua depois de uma pausa
bfazai ctl show hud   # mostra a cápsula de novo
```
