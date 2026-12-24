@echo off
chcp 65001 >nul
set "GODOT_EXE=%LOCALAPPDATA%\Godot4\Godot_v4.4.1-stable_win64.exe"
if not exist "%GODOT_EXE%" (
    echo [错误] 未找到 Godot 4.4.1 主程序: %GODOT_EXE%
    echo 请确认 Godot 4 已安装或手动将 Godot_v4.4.1-stable_win64.exe 放入 %%LOCALAPPDATA%%\Godot4\ 目录。
    pause
    exit /b 1
)
echo 正在启动 OverRushed (Godot 4.4 任天堂 2.5D 双人协作版)...
start "" "%GODOT_EXE%" --path "%~dp0"
