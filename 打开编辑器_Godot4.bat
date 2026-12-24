@echo off
chcp 65001 >nul
set "GODOT_EXE=%LOCALAPPDATA%\Godot4\Godot_v4.4.1-stable_win64.exe"
if not exist "%GODOT_EXE%" (
    echo [错误] 未找到 Godot 4.4.1 主程序: %GODOT_EXE%
    pause
    exit /b 1
)
echo 正在使用 Godot 4.4 编辑器打开 OverRushed 项目...
start "" "%GODOT_EXE%" --editor --path "%~dp0"
