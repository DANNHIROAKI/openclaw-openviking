#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PLUGIN_DIR="$ROOT/.openclaw/extensions/openviking"
OV_CONF_TARGET="${OPENVIKING_CONFIG_PATH:-$HOME/.openviking/ov.conf}"
OV_PORT="${OPENVIKING_SERVER_PORT:-1933}"
AGENT_ID="${OPENVIKING_AGENT_ID:-default}"

require_cmd() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "[ERROR] Missing command: $1" >&2
    exit 1
  fi
}

require_cmd node
require_cmd npm
require_cmd python3

if ! command -v openclaw >/dev/null 2>&1; then
  echo "[INFO] openclaw 未安装，自动安装 latest stable..."
  npm install -g openclaw@latest
fi

require_cmd openclaw

python3 - <<'PY'
import os, sys
from sys import version_info
if version_info < (3, 10):
    sys.stderr.write('[ERROR] Python >= 3.10 is required.\n')
    raise SystemExit(1)
PY

node -e 'const v=process.versions.node.split(".").map(Number); if(v[0] < 22){ console.error("[ERROR] Node.js >= 22 is required."); process.exit(1); }'

echo "[INFO] Using plugin source at: $PLUGIN_DIR"

echo "[INFO] Installing plugin runtime dependencies..."
(
  cd "$PLUGIN_DIR"
  npm ci --omit=dev
)

CURRENT_MEMORY_SLOT="$(openclaw config get plugins.slots.memory 2>/dev/null || true)"
if [[ "$CURRENT_MEMORY_SLOT" == *"memory-openviking"* ]]; then
  echo "[INFO] Detected legacy memory-openviking slot. Running cleanup script..."
  bash "$PLUGIN_DIR/upgrade_scripts/cleanup-memory-openviking.sh" || true
fi

echo "[INFO] Linking plugin into OpenClaw..."
if ! openclaw plugins install -l "$PLUGIN_DIR"; then
  echo "[WARN] Link install returned non-zero; continuing in case the plugin is already linked."
fi
openclaw plugins enable openviking

echo "[INFO] Selecting ContextEngine slot..."
openclaw config set plugins.slots.contextEngine openviking
openclaw config set plugins.entries.openviking.config.mode local
openclaw config set plugins.entries.openviking.config.configPath "$OV_CONF_TARGET"
openclaw config set plugins.entries.openviking.config.port "$OV_PORT"
openclaw config set plugins.entries.openviking.config.agentId "$AGENT_ID"

mkdir -p "$(dirname "$OV_CONF_TARGET")" "$HOME/.openviking/data"

if [[ ! -f "$OV_CONF_TARGET" ]]; then
  if [[ -n "${OPENVIKING_VLM_API_KEY:-}" && -n "${OPENVIKING_VLM_MODEL:-}" && -n "${OPENVIKING_EMBED_API_KEY:-}" && -n "${OPENVIKING_EMBED_MODEL:-}" ]]; then
    echo "[INFO] Rendering ov.conf from environment variables..."
    python3 "$ROOT/scripts/render-ov-conf.py" --output "$OV_CONF_TARGET"
  else
    echo "[WARN] Required model env vars are not set. Writing example ov.conf instead."
    cp "$ROOT/.openviking/ov.conf.example.json" "$OV_CONF_TARGET"
    echo "[WARN] Edit $OV_CONF_TARGET before using local OpenViking runtime."
  fi
fi

if [[ -f "$HOME/.openclaw/openviking.env" ]]; then
  # shellcheck disable=SC1090
  source "$HOME/.openclaw/openviking.env"
fi

echo "[INFO] Restarting OpenClaw gateway..."
openclaw gateway restart || true

echo
printf '[INFO] plugins.slots.contextEngine => '
openclaw config get plugins.slots.contextEngine || true

echo "[INFO] Plugin config:"
openclaw config get plugins.entries.openviking.config || true

echo
if [[ -f "$OV_CONF_TARGET" ]]; then
  echo "[INFO] ov.conf path: $OV_CONF_TARGET"
fi

echo "[INFO] Next: bash scripts/verify.sh"
