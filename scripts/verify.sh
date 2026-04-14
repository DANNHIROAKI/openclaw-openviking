#!/usr/bin/env bash
set -euo pipefail

echo "[INFO] OpenClaw version:"
openclaw --version || true

echo
printf '[INFO] Active contextEngine slot => '
openclaw config get plugins.slots.contextEngine || true

echo
printf '[INFO] Plugin entry enabled => '
openclaw config get plugins.entries.openviking.enabled || true

echo "\n[INFO] Plugin config =>"
openclaw config get plugins.entries.openviking.config || true

echo "\n[INFO] Plugin inventory =>"
openclaw plugins list --enabled || true

echo "\n[INFO] Plugin diagnostics =>"
openclaw plugins doctor || true

echo "\n[INFO] To watch runtime logs, run:"
echo "openclaw logs --follow"
echo "cat ~/.openviking/data/log/openviking.log"
