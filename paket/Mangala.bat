@echo off
setlocal
cd /d "%~dp0"
set "GAME=%~dp0Mangala.exe"
if not exist "%GAME%" set "GAME=%~dp0..\build\Windows\Mangala.exe"
if not exist "%GAME%" (
  echo Mangala.exe bulunamadi. Windows paketinin tamamini ayni klasore cikarin.
  pause
  exit /b 1
)
start "" "%GAME%" --fullscreen %*
