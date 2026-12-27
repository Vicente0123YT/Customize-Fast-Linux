#!/usr/bin/env bash
set -e

echo "=== Instalador Universal: Customize Fast ==="

# 1. Instala dependências do sistema conforme a distro
if command -v dnf &> /dev/null; then
    echo "[*] Fedora/RHEL detectado..."
    sudo dnf install -y python3 python3-pip fastfetch
elif command -v apt &> /dev/null; then
    echo "[*] Ubuntu/Debian/Mint detectado..."
    sudo apt update && sudo apt install -y python3 python3-venv python3-pip fastfetch || sudo apt install -y python3 python3-venv python3-pip
elif command -v pacman &> /dev/null; then
    echo "[*] Arch/CachyOS/Manjaro detectado..."
    sudo pacman -S --needed --noconfirm python fastfetch
elif command -v zypper &> /dev/null; then
    echo "[*] openSUSE detectado..."
    sudo zypper install -y python3 python3-pip fastfetch
fi

# 2. Cria um ambiente isolado (venv)
APP_DIR="$HOME/.local/share/customize-fast"
BIN_DIR="$HOME/.local/bin"
mkdir -p "$APP_DIR" "$BIN_DIR"

echo "[*] Configurando ambiente Python isolado..."
python3 -m venv "$APP_DIR/venv"
"$APP_DIR/venv/bin/pip" install --upgrade pip -q
"$APP_DIR/venv/bin/pip" install PySide6 Pillow -q

# 3. Baixa o executável direto do seu GitHub
echo "[*] Baixando Customize Fast..."
curl -fsSL "https://raw.https://githubusercontent.com/Vicente0123YT/Customize-Fast-Linux/main/customize-fast" -o "$APP_DIR/customize-fast.pyz"

cat << WRAPPER > "$BIN_DIR/customize-fast"
#!/usr/bin/env bash
exec "$APP_DIR/venv/bin/python" "$APP_DIR/customize-fast.pyz" "\$@"
WRAPPER

chmod +x "$BIN_DIR/customize-fast"

# 4. Cria atalho no menu de aplicativos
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

echo ""
echo "[OK] Instalação concluída com sucesso!"
echo "Abra pelo menu de aplicativos ou digite 'customize-fast' no terminal."
