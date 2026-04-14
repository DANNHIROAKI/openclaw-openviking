$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$PluginDir = Join-Path $Root '.openclaw/extensions/openviking'
$OvConfTarget = if ($env:OPENVIKING_CONFIG_PATH) { $env:OPENVIKING_CONFIG_PATH } else { Join-Path $HOME '.openviking/ov.conf' }
$OvPort = if ($env:OPENVIKING_SERVER_PORT) { $env:OPENVIKING_SERVER_PORT } else { '1933' }
$AgentId = if ($env:OPENVIKING_AGENT_ID) { $env:OPENVIKING_AGENT_ID } else { 'default' }

if (-not (Get-Command openclaw -ErrorAction SilentlyContinue)) {
  npm install -g openclaw@latest
}

Push-Location $PluginDir
npm ci --omit=dev
Pop-Location

try { openclaw plugins install -l $PluginDir } catch { Write-Warning "Link install returned non-zero; continuing in case the plugin is already linked." }
openclaw plugins enable openviking
openclaw config set plugins.slots.contextEngine openviking
openclaw config set plugins.entries.openviking.config.mode local
openclaw config set plugins.entries.openviking.config.configPath $OvConfTarget
openclaw config set plugins.entries.openviking.config.port $OvPort
openclaw config set plugins.entries.openviking.config.agentId $AgentId

$NeedRender = $env:OPENVIKING_VLM_API_KEY -and $env:OPENVIKING_VLM_MODEL -and $env:OPENVIKING_EMBED_API_KEY -and $env:OPENVIKING_EMBED_MODEL
if (-not (Test-Path $OvConfTarget)) {
  New-Item -ItemType Directory -Force -Path (Split-Path -Parent $OvConfTarget) | Out-Null
  if ($NeedRender) {
    python "$Root/scripts/render-ov-conf.py" --output $OvConfTarget
  } else {
    Copy-Item "$Root/.openviking/ov.conf.example.json" $OvConfTarget
    Write-Warning "Wrote example ov.conf. Edit it before using local OpenViking runtime."
  }
}

if (Test-Path "$HOME/.openclaw/openviking.env.ps1") {
  . "$HOME/.openclaw/openviking.env.ps1"
}

openclaw gateway restart
openclaw config get plugins.slots.contextEngine
