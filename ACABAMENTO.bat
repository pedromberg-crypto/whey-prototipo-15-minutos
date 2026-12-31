@echo off
rem Teste de acabamento da quarta rodada (Q5). Tab troca o modelo, H troca a hora.
setlocal
cd /d "%~dp0"
set "SO_PREPARAR=1"
call "%~dp0JOGAR.bat"
if errorlevel 1 exit /b 1
set "G=D:\ferramentas\godot-4.7.2\Godot_v4.7.2-stable_win64.exe"
if not exist "%G%" set "G=%~dp0godot\Godot_v4.7.2-stable_win64.exe"
start "" /wait "%G%" --headless --path "%~dp0." --import
start "" "%G%" --path "%~dp0." prototipo/acabamento/acabamento.tscn
