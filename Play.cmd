@echo off
setlocal
cd /d "%~dp0" || exit /b 1
set "ENGINE=%GODOT_EXE%"
if not defined ENGINE for %%G in (godot.exe) do set "ENGINE=%%~$PATH:G"
if not exist "%ENGINE%" (
 echo Open project.godot in Godot 4.7.2 and press F5, or set GODOT_EXE to the engine executable.
 pause
 exit /b 1
)
set "NEED="
if not exist ".godot\imported\haru.glb-*.scn" set "NEED=1"
if not exist ".godot\imported\hillside.png-*.ctex" set "NEED=1"
if not exist ".godot\imported\buds.png-*.ctex" set "NEED=1"
if defined NEED (
 echo Importing the cherry grove for the first time...
 start "" /wait "%ENGINE%" --headless --path "%CD%" --import
 if errorlevel 1 (
  echo Import failed. Please open project.godot in Godot 4.7.2.
  pause
  exit /b 1
 )
)
start "" "%ENGINE%" --path "%CD%" %*
