@echo off
cd /d "%~dp0"
set "SO_PREPARAR=1"
call "%~dp0JOGAR.bat"
if errorlevel 1 exit /b 1
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0prototipo\testar.ps1" %*
exit /b %errorlevel%
