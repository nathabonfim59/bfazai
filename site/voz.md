---
title: Respostas em voz alta
---

# Respostas em voz alta

O bfazai pode ler os passos e a resposta em voz alta. Isso vem desligado, é separado do Hex (que ouve você) e funciona sem internet.

No **Windows** e no **macOS** ele usa as vozes do sistema: vá direto para [Ligar](#ligar). No **Linux** é preciso instalar uma voz antes.

## Instalar uma voz no Linux

São duas peças: o `speech-dispatcher`, que toca a fala, e um sintetizador, que é a voz.

| Sintetizador | Português do Brasil | Como soa |
|---|---|---|
| **RHVoice** | Sim, voz Letícia | Mais natural. Prefira esta |
| **eSpeak NG** | Sim | Robótica, mas existe em quase toda distribuição |

::: code-group

```sh [Arch, com RHVoice]
sudo pacman -S speech-dispatcher rhvoice \
  rhvoice-language-brazilian-portuguese rhvoice-voice-leticia-f123 \
  rhvoice-language-english rhvoice-voice-slt
```

```sh [Ubuntu 24.04, com RHVoice]
sudo apt install speech-dispatcher speech-dispatcher-rhvoice \
  rhvoice-brazilian-portuguese rhvoice-english
```

```sh [Debian, com eSpeak]
sudo apt install speech-dispatcher speech-dispatcher-espeak-ng
```

```sh [Fedora, com eSpeak]
sudo dnf install speech-dispatcher speech-dispatcher-espeak-ng
```

:::

Os pacotes `english` e `slt` são a voz em inglês. Tire se não precisar.

O bfazai também aceita vozes do Pico, do Flite e do Festival pelo `speech-dispatcher`. **Vozes de outros módulos ficam de fora**, inclusive o Piper ligado por um módulo genérico: o bfazai não tem como saber se elas funcionam sem mandar o texto para a internet.

## Conferir

```sh
bfazai voice list
```

Com o RHVoice instalado, aparece assim:

```
System voices
  en      Slt                            rhvoice/Slt
  pt-BR   Letícia-F123                   rhvoice/Letícia-F123
```

| Se aparecer | Faça |
|---|---|
| `speech-dispatcher isn't installed` | Instale o `speech-dispatcher` |
| `speech-dispatcher has no voice bfazai can use` | Instale o RHVoice ou o eSpeak NG |
| Nada muda depois de instalar | Clique em **Procurar de novo** nos ajustes de voz. Se não bastar, saia da sessão e entre de novo, para o `speech-dispatcher` reiniciar |

## Ligar

Abra `bfazai window settings` e vá até **Voz**:

![Ajustes de voz: motor, voz de cada idioma, velocidade e volume](../docs/images/pt/voice.webp)

1. Escolha o que ler: os passos, a primeira frase da resposta ou a resposta inteira.
2. Em motor, escolha **Voz do sistema**.
3. Escolha a voz de cada idioma e clique em **Testar** para ouvir. Ajuste a velocidade e o volume.

A outra opção, **Modelo local**, só fala inglês e precisa do programa `fazai-voice`, que ainda não vem no pacote do bfazai. Para português, use a voz do sistema.

Código, tabelas, links e o que parece senha nunca são lidos. A voz se cala quando você fala ou mexe no mouse durante uma tarefa.
