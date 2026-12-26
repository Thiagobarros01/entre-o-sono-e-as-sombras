@echo off
setlocal
cd /d "%~dp0"
set "GODOT=%~dp0..\..\Ferramentas\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64.exe"
if not exist "%GODOT%" (
 echo Abra project.godot no Godot 4.8.
 pause
 exit /b 1
)
if not exist ".godot\imported" start "" /wait "%GODOT%" --headless --path . --import
start "" "%GODOT%" --path .
