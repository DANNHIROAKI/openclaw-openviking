#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PLUGIN_DIR="$ROOT/.openclaw/extensions/openviking"
BASE_URL="${OPENVIKING_BASE_URL:-http://127.0.0.1:1933}"
API_KEY="${OPENVIKING_API_KEY:-}"
AGENT_ID="${OPENVIKING_AGENT_ID:-default}"

require_cmd() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "[ERROR] Missing command: $1" >&2
    exit 1
  fi
}

require_cmd node
require_cmd npm

if ! command -v openclaw >/dev/null 2>&1; then
  echo "[INFO] openclaw 未安装，自动安装 latest stable..."
  npm install -g openclaw@latest
fi

require_cmd openclaw

node -e 'const v=process.versions.node.split(".").map(Number); if(v[0] < 22){ console.error("[ERROR] Node.js >= 22 is required."); process.exit(1); }'

echo "[INFO] Installing plugin runtime dependencies..."
(
  cd "$PLUGIN_DIR"
  npm ci --omit=dev
)

echo "[INFO] Linking plugin into OpenClaw..."
if ! openclaw plugins install -l "$PLUGIN_DIR"; then
  echo "[WARN] Link install returned non-zero; continuing in case the plugin is already linked."
fi
openclaw plugins enable openviking

echo "[INFO] Selecting ContextEngine slot..."
openclaw config set plugins.slots.contextEngine openviking
openclaw config set plugins.entries.openviking.config.mode remote
openclaw config set plugins.entries.openviking.config.baseUrl "$BASE_URL"
openclaw config set plugins.entries.openviking.config.agentId "$AGENT_ID"
if [[ -n "$API_KEY" ]]; then
  openclaw config set plugins.entries.openviking.config.apiKey "$API_KEY"
fi

echo "[INFO] Restarting OpenClaw gateway..."
openclaw gateway restart || true

echo
printf '[INFO] plugins.slots.contextEngine => '
openclaw config get plugins.slots.contextEngine || true

echo "[INFO] Plugin config:"
openclaw config get plugins.entries.openviking.config || true

echo "[INFO] Next: bash scripts/verify.sh"
