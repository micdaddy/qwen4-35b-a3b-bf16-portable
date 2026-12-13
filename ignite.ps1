param([switch]$DryRun)
$root = $PSScriptRoot
$drv = (Split-Path -Qualifier $root)
$homeSdk = Join-Path $HOME ".local_sdk"
New-Item -ItemType Directory -Path $homeSdk -Force | Out-Null
if (Test-Path (Join-Path $root "models.json")) { Copy-Item (Join-Path $root "models.json") (Join-Path $homeSdk "models.json") -Force }

$yamlPath = Join-Path $root "llama-swap.yaml"
if (Test-Path $yamlPath) {
  $y = (Get-Content $yamlPath -Raw) -replace '[A-Z]:(?=\\_MODELS\\)', $drv
  [System.IO.File]::WriteAllText($yamlPath, $y, (New-Object System.Text.UTF8Encoding $false))
}

python -c "import local_sdk" 2>$null
if ($LASTEXITCODE -ne 0 -and (Test-Path (Join-Path $root "bin\local_sdk.bundle"))) {
  $dest = Join-Path $homeSdk "src"
  if (-not (Test-Path $dest)) { git clone (Join-Path $root "bin\local_sdk.bundle") $dest }
  pip install --no-index --find-links (Join-Path $root "bin\pip-cache") -e $dest
}

$vram = 0
if (Get-Command nvidia-smi -ErrorAction SilentlyContinue) {
  $vram = [int]((nvidia-smi --query-gpu=memory.total --format=csv,noheader,nounits | Measure-Object -Sum).Sum)
}
$launcher = if ($vram -ge 120000) { "run-qwen4-bf16.bat" } else { "run-qwen4-bf16-hybrid.bat" }
Write-Host "[ignite] Drive: $drv | VRAM: ${vram} MB -> $launcher" -ForegroundColor Cyan
if (-not $DryRun) { & (Join-Path $root $launcher) }