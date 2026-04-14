$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$PluginDir = Join-Path $Root '.openclaw/extensions/openviking'
$BaseUrl = if ($env:OPENVIKING_BASE_URL) { $env:OPENVIKING_BASE_URL } else { 'http://127.0.0.1:1933' }
$ApiKey = if ($env:OPENVIKING_API_KEY) { $env:OPENVIKING_API_KEY } else { '' }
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
openclaw config set plugins.entries.openviking.config.mode remote
openclaw config set plugins.entries.openviking.config.baseUrl $BaseUrl
openclaw config set plugins.entries.openviking.config.agentId $AgentId
if ($ApiKey) {
  openclaw config set plugins.entries.openviking.config.apiKey $ApiKey
}
openclaw gateway restart
openclaw config get plugins.slots.contextEngine
