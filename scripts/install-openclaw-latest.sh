#!/usr/bin/env bash
set -euo pipefail

CHANNEL="${OPENCLAW_CHANNEL:-stable}"

if ! command -v npm >/dev/null 2>&1; then
  echo "[ERROR] npm 未安装，无法安装 OpenClaw。请先安装 Node.js 22+。" >&2
  exit 1
fi

echo "[INFO] Installing OpenClaw package via npm..."
npm install -g openclaw@latest

if [[ "$CHANNEL" != "stable" ]]; then
  echo "[INFO] Switching OpenClaw channel to: $CHANNEL"
  openclaw update --channel "$CHANNEL" --yes || true
fi

echo "[INFO] OpenClaw version:"
openclaw --version

echo "[INFO] Running doctor (non-fatal)..."
openclaw doctor || true
