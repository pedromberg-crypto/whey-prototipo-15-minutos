@echo off
rem Mede o peso de cada modelo do teste de acabamento. Leva cerca de 1 minuto. Nao mexa no computador enquanto mede.
setlocal
cd /d "%~dp0"
set "SO_PREPARAR=1"
call "%~dp0JOGAR.bat"
if errorlevel 1 exit /b 1
set "G=D:\ferramentas\godot-4.7.2\Godot_v4.7.2-stable_win64.exe"
if not exist "%G%" set "G=%~dp0godot\Godot_v4.7.2-stable_win64.exe"
start "" /wait "%G%" --headless --path "%~dp0." --import
echo Medindo os 4 modelos...
start "" /wait "%G%" --path "%~dp0." prototipo/acabamento/acabamento.tscn -- medir
type producao\quarta-rodada\peso.md
if not defined SEM_PAUSA pause
