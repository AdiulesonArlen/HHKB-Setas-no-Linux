#!/usr/bin/env bash
# Setas no Shift direito (estilo HHKB), usando keyd.
# Funciona em X11, Wayland e no console.
#
#   RShift + ´  -> Cima        (teclado US: [ )
#   RShift + ç  -> Esquerda    (teclado US: ; )
#   RShift + ~  -> Direita     (teclado US: ' )
#   RShift + ;  -> Baixo       (teclado US: / )
#
# Uso:  sudo ./hhkb-setas.sh            instala e ativa
#       sudo ./hhkb-setas.sh remover    desfaz o remapeamento
set -euo pipefail

CONF=/etc/keyd/hhkb-setas.conf

[[ $EUID -eq 0 ]] || { echo "Execute com sudo: sudo $0 $*" >&2; exit 1; }

if [[ "${1:-}" == "remover" ]]; then
    rm -f "$CONF"
    systemctl restart keyd || true
    echo "Remapeamento removido."
    exit 0
fi

compilar_keyd() {
    echo "Compilando o keyd a partir do código-fonte..."
    if command -v apt-get >/dev/null; then
        apt-get install -y git build-essential
    elif command -v dnf >/dev/null; then
        dnf install -y git make gcc kernel-headers
    elif command -v zypper >/dev/null; then
        zypper install -y git make gcc linux-glibc-devel
    fi
    local tmp
    tmp=$(mktemp -d)
    git clone --depth 1 https://github.com/rvaiya/keyd "$tmp/keyd"
    make -C "$tmp/keyd"
    make -C "$tmp/keyd" install
    rm -rf "$tmp"
}

if ! command -v keyd >/dev/null && ! command -v keyd.rvaiya >/dev/null; then
    if command -v pacman >/dev/null; then
        pacman -S --needed --noconfirm keyd
    elif command -v apt-get >/dev/null; then
        apt-get update
        apt-get install -y keyd || compilar_keyd
    elif command -v dnf >/dev/null; then
        dnf install -y keyd || compilar_keyd
    else
        compilar_keyd
    fi
fi

# Outro arquivo com "*" pode disputar o mesmo teclado
if grep -lsx '\*' /etc/keyd/*.conf | grep -vx "$CONF"; then
    echo "Aviso: a(s) configuração(ões) acima também usa(m) '*' e pode(m) conflitar." >&2
fi

mkdir -p /etc/keyd
cat > "$CONF" <<'EOF'
[ids]
*

[main]
rightshift = layer(setas)

# ":S" mantém o Shift normal nas teclas não listadas abaixo.
# Nas listadas, a seta sai sem o Shift.
[setas:S]
leftbrace = up
semicolon = left
apostrophe = right
slash = down
EOF

systemctl enable keyd
systemctl restart keyd
sleep 1

if systemctl is-active --quiet keyd; then
    echo "Pronto! Segure o Shift direito e teste as setas."
else
    echo "O keyd não iniciou. Veja: journalctl -u keyd -e" >&2
    exit 1
fi
