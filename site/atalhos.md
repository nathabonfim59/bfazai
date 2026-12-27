---
title: Atalhos
---

# Atalhos

São dois, e valem em qualquer programa:

| Atalho | Linux (sugestão) | Windows | macOS |
|---|---|---|---|
| Falar, e enviar | Mod+Alt+Espaço | Ctrl+Alt+Shift+V | Control+Option+Shift+V |
| Digitar um pedido | Mod+Alt+Enter | Ctrl+Alt+Shift+Espaço | Control+Option+Shift+Espaço |

## Windows e macOS

Já funcionam. Para trocar, abra **Settings**, clique em **Change…** e aperte as teclas novas. O bfazai avisa se outro programa já usa a combinação. Segure o atalho enquanto fala e solte para enviar, ou aperte uma vez para começar e outra para enviar.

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

### sway

1. Cole no fim de `~/.config/sway/config`:

```
bindsym $mod+Mod1+space exec bfazai ctl talk
bindsym $mod+Mod1+Return exec bfazai ctl type
```

2. Rode `swaymsg reload`.

`Mod` costuma ser a tecla Super (a do Windows), e `Mod1` é o Alt.

### Outros compositores

Ligue uma tecla a cada comando: `bfazai ctl talk` e `bfazai ctl type`. A página **Setup** da janela tem as linhas do niri ou do sway prontas para copiar.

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
