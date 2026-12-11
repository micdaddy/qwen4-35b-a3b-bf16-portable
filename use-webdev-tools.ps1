$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$tools = Join-Path $root 'bin\webdev-tools'
$nodeDir = Get-ChildItem -Path $tools -Directory -Filter 'node-v*-win-x64' -ErrorAction SilentlyContinue | Select-Object -First 1
$pbDir = Join-Path $tools 'pocketbase'

$paths = @($tools)
if ($nodeDir) { $paths += $nodeDir.FullName }
if (Test-Path $pbDir) { $paths += $pbDir }

$env:PATH = ($paths -join ';') + ';' + $env:PATH
$env:npm_config_cache = Join-Path $root 'bin\npm-cache'
$env:PLAYWRIGHT_BROWSERS_PATH = Join-Path $root 'bin\ms-playwright'
Write-Host "[OK] Portable WebDev tools active on PATH (Node, Biome, PocketBase, Playwright)" -ForegroundColor Green
