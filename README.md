# hhkb-setas-linux

Script para Linux que transforma o **Shift direito** em teclas de seta, no estilo do HHKB, usando o [keyd](https://github.com/rvaiya/keyd).

É a versão para Linux de um atalho de AutoHotkey que eu usava no Windows 11.

## O que ele faz

Segurando o Shift direito, quatro teclas viram setas:

| Atalho (ABNT2) | Equivalente no teclado US | Resultado |
| --- | --- | --- |
| Shift direito + `´` | `[` | Seta para cima |
| Shift direito + `ç` | `;` | Seta para a esquerda |
| Shift direito + `~` | `'` | Seta para a direita |
| Shift direito + `;` | `/` | Seta para baixo |

As demais teclas continuam funcionando normalmente com o Shift direito, e o Shift esquerdo, Ctrl e Alt combinam com as setas como de costume. Por exemplo, Shift esquerdo + Shift direito + `ç` seleciona texto para a esquerda.

## Requisitos

- Linux com systemd (testado no Zorin OS 18.2, que é baseado em Ubuntu)
- Acesso ao `sudo`
- Conexão com a internet na primeira execução

## Instalação

```bash
git clone https://github.com/SEU_USUARIO/hhkb-setas-linux.git
cd hhkb-setas-linux
chmod +x hhkb-setas.sh
sudo ./hhkb-setas.sh
```

Troque `SEU_USUARIO` pelo seu usuário do GitHub.

Quando aparecer a mensagem **“Pronto! Segure o Shift direito e teste as setas.”**, já está ativo. O keyd inicia sozinho a cada boot, então não precisa rodar de novo.

O script instala o keyd pelo gerenciador de pacotes da distribuição (apt, dnf ou pacman). Se o pacote não existir, ele baixa o código-fonte do keyd e compila.

## Remoção

```bash
sudo ./hhkb-setas.sh remover
```

Isso apaga a configuração em `/etc/keyd/hhkb-setas.conf` e reinicia o keyd. O keyd em si continua instalado.

## Solução de problemas

**As setas não funcionam depois de instalar.** Rode o script de novo. Ele pode ser executado quantas vezes for preciso e reinicia o serviço. Depois confira o estado com:

```bash
sudo systemctl status keyd
```

Deve aparecer `active (running)`.

**O teclado travou ou ficou estranho.** Aperte **Backspace + Esc + Enter** ao mesmo tempo. Isso encerra o keyd na hora.

**Já uso outra configuração do keyd.** Se outro arquivo em `/etc/keyd/` também usa `*` na seção `[ids]`, as duas podem conflitar. O script avisa quando detecta isso.

## Como funciona

O script cria o arquivo `/etc/keyd/hhkb-setas.conf` com uma camada chamada `setas`, ativada pelo Shift direito. O keyd trabalha com a posição física das teclas, por isso o mapeamento é o mesmo em qualquer layout, ABNT2 ou US.

## Licença

Distribuído sob a licença MIT. Veja o arquivo `LICENSE`.
