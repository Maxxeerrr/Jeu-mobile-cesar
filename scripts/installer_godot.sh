#!/usr/bin/env bash
# Installe Godot 4.7.1 (standard, Linux, utilisable sans écran) si absent.
# Crée la commande « godot » dans ~/.local/bin.
set -euo pipefail
VERSION="4.7.1"
DIR="$HOME/.local/godot-$VERSION"
BIN="$HOME/.local/bin/godot"
if [ -x "$DIR/godot" ] && [ -e "$BIN" ]; then
  echo "Godot $VERSION déjà installé."; exit 0
fi
TMP="$(mktemp -d)"
URL="https://github.com/godotengine/godot-builds/releases/download/${VERSION}-stable/Godot_v${VERSION}-stable_linux.x86_64.zip"
echo "Téléchargement de Godot $VERSION…"
curl -fsSL --retry 4 --retry-delay 3 -o "$TMP/godot.zip" "$URL"
mkdir -p "$DIR" "$HOME/.local/bin"
unzip -q -o "$TMP/godot.zip" -d "$TMP/x"
mv "$TMP"/x/Godot_v${VERSION}-stable_linux.x86_64 "$DIR/godot"
chmod +x "$DIR/godot"
ln -sf "$DIR/godot" "$BIN"
rm -rf "$TMP"
"$BIN" --version
