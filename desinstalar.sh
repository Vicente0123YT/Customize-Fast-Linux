#!/usr/bin/env bash
set -e

echo "Removendo Customize Fast..."
rm -f "$HOME/.local/bin/customize-fast"
rm -f "$HOME/.local/share/applications/customize-fast.desktop"

read -r -p "Apagar também suas configurações salvas em ~/.config/customize-fast? [s/N]: " RESP
if [ "$RESP" = "s" ] || [ "$RESP" = "S" ]; then
    rm -rf "$HOME/.config/customize-fast"
    echo "✔ Configurações removidas."
fi

echo "✔ Customize Fast desinstalado!"
