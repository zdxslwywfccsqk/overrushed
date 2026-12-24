@echo off
setlocal
set "GODOT_EXE=%LOCALAPPDATA%\Godot4\Godot_v4.4.1-stable_win64.exe"
if not exist "%GODOT_EXE%" (
    echo [ERROR] Godot 4.4.1 not found: %GODOT_EXE%
    pause
    exit /b 1
)
echo Opening OverRushed in Godot 4.4 Editor...
start "" "%GODOT_EXE%" --editor --path "%~dp0."
