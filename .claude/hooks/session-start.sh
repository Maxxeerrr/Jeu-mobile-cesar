#!/usr/bin/env bash
# Au démarrage d'une session cloud : installe Godot 4.7.1 (sans écran) pour lancer les tests.
set -euo pipefail
if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then exit 0; fi
cd "$CLAUDE_PROJECT_DIR"
./scripts/installer_godot.sh
echo 'export PATH="$HOME/.local/bin:$PATH"' >> "${CLAUDE_ENV_FILE:-/dev/null}"
