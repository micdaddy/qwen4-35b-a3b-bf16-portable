$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot

$expected = @(
  @{ Path = '.\Qwen4-35B-A3B-bf16\Qwen4-35B-A3B-bf16-00001-of-00004.gguf'; MinGB = 0.95 },
  @{ Path = '.\Qwen4-35B-A3B-bf16\Qwen4-35B-A3B-bf16-00002-of-00004.gguf'; MinGB = 38.0 },
  @{ Path = '.\Qwen4-35B-A3B-bf16\Qwen4-35B-A3B-bf16-00003-of-00004.gguf'; MinGB = 36.9 },
  @{ Path = '.\Qwen4-35B-A3B-bf16\Qwen4-35B-A3B-bf16-00004-of-00004.gguf'; MinGB = 28.8 },
  @{ Path = '.\mmproj-Qwen4-35B-A3B-BF16.gguf'; MinGB = 0.80 },
  @{ Path = '.\mmproj-Qwen4-35B-A3B-Q4\mmproj-Qwen4-35B-A3B-Q4.gguf'; MinGB = 0.80 }
)

$ok = $true
foreach ($item in $expected) {
  if (-not (Test-Path $item.Path)) {
    Write-Host "[MISSING] $($item.Path)" -ForegroundColor Red
    $ok = $false
    continue
  }
  $gb = [math]::Round((Get-Item $item.Path).Length / 1GB, 2)
  if ($gb -lt $item.MinGB) {
    Write-Host "[TRUNCATED] $($item.Path) ($gb GB < $($item.MinGB) GB)" -ForegroundColor Yellow
    $ok = $false
  } else {
    Write-Host "[OK] $($item.Path) ($gb GB)" -ForegroundColor Green
  }
}

$partial = Get-ChildItem -Recurse -Filter '*.incomplete' -ErrorAction SilentlyContinue
if ($partial) {
  Write-Host "[WARNING] Incomplete files found:" -ForegroundColor Yellow
  $partial | ForEach-Object { Write-Host "  $($_.FullName)" }
  $ok = $false
}

if (-not $ok) { exit 1 }
Write-Host "`nAll BF16 shards and mmproj verified." -ForegroundColor Cyan
