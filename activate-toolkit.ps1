# Generic, drive-agnostic portable toolkit activator (Windows PowerShell)
$RepoRoot = $PSScriptRoot
$DriveRoots = @([System.IO.Path]::GetPathRoot($RepoRoot)) + (
    [System.IO.DriveInfo]::GetDrives() |
    Where-Object { $_.IsReady -and $_.DriveType -in @('Fixed','Removable','Network') } |
    ForEach-Object { $_.RootDirectory.FullName }
) | Select-Object -Unique

$ActivePaths = @()
$ToolRelPaths = @('_TOOLS\media', '_TOOLS\audio', '_TOOLS\dsp\bin', '_TOOLS\dsp','_TOOLS\dsp\bin\pluginval', '_ENGINES\llama.cpp', '_ENGINES\llama-swap')

foreach ($root in $DriveRoots) {
    foreach ($rel in $ToolRelPaths) {
        $cand = Join-Path $root $rel
        if (Test-Path $cand) {
            if ($env:PATH -notlike "*$cand*") { $env:PATH = "$cand;$env:PATH" }
            $ActivePaths += $cand
        }
    }
    $sdk = Join-Path $root '_LOCAL_AI_SDK'
    if ((Test-Path $sdk) -and ($env:PYTHONPATH -notlike "*$sdk*")) {
        $env:PYTHONPATH = if ($env:PYTHONPATH) { "$sdk;$env:PYTHONPATH" } else { $sdk }
        $ActivePaths += "PYTHONPATH:$sdk"
    }
}

$env:PYTHONUTF8 = '1'
if (-not $env:LOCAL_SDK_BASE_URL) { $env:LOCAL_SDK_BASE_URL = 'http://localhost:8080/v1' }

$webdev = Join-Path $RepoRoot 'use-webdev-tools.ps1'
if (Test-Path $webdev) { . $webdev }

foreach ($root in $DriveRoots) {
    $orch = Join-Path $root '_TOOLS\use-orchestra.ps1'
    if (Test-Path $orch) { . $orch; break }
}

Write-Host "[OK] Portable toolkit active (Repo: $RepoRoot)" -ForegroundColor Cyan
if ($ActivePaths.Count -gt 0) {
    Write-Host "     Paths: $($ActivePaths -join ', ')" -ForegroundColor DarkGray
}