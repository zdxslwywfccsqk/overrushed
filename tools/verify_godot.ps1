# OverRushed Godot 4.4 Automated Verification Script
# Runs headless cold-boot + full 3-stage gameplay/co-op regression suite.

$ErrorActionPreference = "Stop"
$ProjectRoot = Split-Path -Parent $PSScriptRoot
$GodotConsole = Join-Path $env:LOCALAPPDATA "Godot4\Godot_v4.4.1-stable_win64_console.exe"

if (-not (Test-Path $GodotConsole)) {
    Write-Error "Godot 4.4.1 console binary not found at: $GodotConsole"
    exit 1
}

Write-Host "[1/2] Running Godot 4.4 headless regression test suite..." -ForegroundColor Cyan
& $GodotConsole --headless --path $ProjectRoot --script res://tests/smoke_test.gd
if ($LASTEXITCODE -ne 0) {
    exit $LASTEXITCODE
}

Write-Host "[2/2] Running Godot 4.4 Forward+ GPU render smoke check (30 frames)..." -ForegroundColor Cyan
& $GodotConsole --path $ProjectRoot --quit-after 30
if ($LASTEXITCODE -ne 0) {
    exit $LASTEXITCODE
}

Write-Host "[OK] All Godot 4.4 verification checks passed!" -ForegroundColor Green
