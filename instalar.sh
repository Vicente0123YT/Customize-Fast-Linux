#!/bin/sh
set -e

echo "=== Instalador Universal: Customize Fast (GNU & BusyBox) ==="

REPO_RAW="https://raw.githubusercontent.com/Vicente0123YT/Customize-Fast-Linux/main"
APP_DIR="$HOME/.local/share/customize-fast"
BIN_DIR="$HOME/.local/bin"

baixar() {
    URL="$1"
    DEST="$2"
    if command -v curl >/dev/null 2>&1; then
        curl -fsSL "$URL" -o "$DEST"
    elif command -v wget >/dev/null 2>&1; then
        wget -qO "$DEST" "$URL"
    elif command -v python3 >/dev/null 2>&1; then
        python3 -c "import urllib.request; urllib.request.urlretrieve('$URL', '$DEST')"
    else
        echo "[ERRO] Instale curl, wget ou python3 para continuar."
        exit 1
    fi
}

if command -v apt >/dev/null 2>&1; then
    echo "[*] Base Debian/Ubuntu/Mint detectada..."
    sudo apt update
    sudo apt install -y python3 python3-venv python3-pip libxcb-cursor0 libegl1 libxkbcommon-x11-0 fastfetch || sudo apt install -y python3 python3-venv python3-pip libxcb-cursor0 libegl1 libxkbcommon-x11-0
elif command -v dnf >/dev/null 2>&1; then
    echo "[*] Base Fedora/RHEL detectada..."
    sudo dnf install -y python3 python3-pip fastfetch
elif command -v pacman >/dev/null 2>&1; then
    echo "[*] Base Arch/CachyOS/Manjaro detectada..."
    sudo pacman -S --needed --noconfirm python fastfetch
elif command -v zypper >/dev/null 2>&1; then
    echo "[*] Base openSUSE detectada..."
    sudo zypper install -y python3 python3-pip fastfetch
elif command -v apk >/dev/null 2>&1; then
    echo "[*] Alpine/BusyBox detectado..."
    sudo apk add --no-cache python3 py3-pip py3-pillow fastfetch
elif command -v xbps-install >/dev/null 2>&1; then
    echo "[*] Void Linux detectado..."
    sudo xbps-install -Sy python3 python3-pip fastfetch
else
    echo "[!] Linux Generico / BusyBox detectado."
    echo "    Verificando Python 3 e Fastfetch..."
fi

if ! command -v python3 >/dev/null 2>&1; then
    echo "[ERRO] Python 3 nao encontrado. Instale o python3 e rode novamente."
    exit 1
fi

mkdir -p "$APP_DIR" "$BIN_DIR"

echo "[*] Configurando ambiente Python..."
if python3 -m venv "$APP_DIR/venv" 2>/dev/null; then
    PY_EXEC="$APP_DIR/venv/bin/python"
    PIP_EXEC="$APP_DIR/venv/bin/pip"
    "$PIP_EXEC" install --upgrade pip -q 2>/dev/null || true
    "$PIP_EXEC" install Pillow -q 2>/dev/null || true
    if "$PIP_EXEC" install PySide6 -q 2>/dev/null; then
        MODO_PADRAO=""
        echo "[OK] Interface grafica (PySide6) instalada!"
    else
        MODO_PADRAO="--cli"
        echo "[!] Sistema sem suporte a PySide6 (musl/BusyBox). Configurando modo Terminal (--cli)!"
    fi
else
    PY_EXEC="$(command -v python3)"
    MODO_PADRAO="--cli"
    echo "[!] Ambiente enxuto (BusyBox/Puppy). Configurando modo Terminal (--cli)."
fi

echo "[*] Baixando Customize Fast..."
baixar "$REPO_RAW/customize-fast" "$APP_DIR/customize-fast.pyz"

cat << WRAPPER > "$BIN_DIR/customize-fast"
#!/bin/sh
if [ \$# -eq 0 ] && [ -n "$MODO_PADRAO" ]; then
    exec "$PY_EXEC" "$APP_DIR/customize-fast.pyz" "$MODO_PADRAO"
else
    exec "$PY_EXEC" "$APP_DIR/customize-fast.pyz" "\$@"
fi
WRAPPER

chmod +x "$BIN_DIR/customize-fast"

for RC in "$HOME/.profile" "$HOME/.bashrc" "$HOME/.zshrc"; do
    if [ -f "$RC" ] || [ "$RC" = "$HOME/.profile" ]; then
        grep -qs '\.local/bin' "$RC" 2>/dev/null || echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$RC"
    fi
done

if [ -d "$HOME/.local/share" ]; then
    mkdir -p "$HOME/.local/share/applications"
    cat << DESKTOP > "$HOME/.local/share/applications/customize-fast.desktop"
[Desktop Entry]
Name=Customize Fast
Comment=Personalizador visual para Fastfetch
Exec=$BIN_DIR/customize-fast
Icon=utilities-terminal
Terminal=false
Type=Application
Categories=Utility;System;
DESKTOP
fi

echo ""
echo "[OK] Instalacao concluida com sucesso!"
echo "Rode: export PATH=\"\$HOME/.local/bin:\$PATH\" && customize-fast"
