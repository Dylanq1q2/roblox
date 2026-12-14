@echo off
setlocal EnableExtensions DisableDelayedExpansion
title THE WILDLANDS - Roblox Studio
pushd "%~dp0" || exit /b 1
if not exist "survival.project.json" goto missing
if not exist "src\survival\Main.server.luau" goto missing
set "TOOLS=%LOCALAPPDATA%\TheWildlands\Rojo-7.5.1"
set "ROJO=%TOOLS%\rojo.exe"
echo [1/3] Preparando Rojo 7.5.1 para Windows x64...
powershell.exe -NoProfile -NonInteractive -Command ^
 "$ErrorActionPreference='Stop';" ^
 "$exeHash='06c63a5a2bc46a9e8533b709813fe78b8a78c00bd054ac28e357ebb6ea8f353b';" ^
 "if (Test-Path -LiteralPath $env:ROJO) { if ((Get-FileHash -LiteralPath $env:ROJO -Algorithm SHA256).Hash -eq $exeHash) { exit 0 } };" ^
 "[Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12;" ^
 "$ProgressPreference='SilentlyContinue';" ^
 "$dir=New-Item -ItemType Directory -Force -Path $env:TOOLS;" ^
 "$zip=Join-Path $dir.FullName 'rojo.zip';" ^
 "Invoke-WebRequest -UseBasicParsing -Uri 'https://github.com/rojo-rbx/rojo/releases/download/v7.5.1/rojo-7.5.1-windows-x86_64.zip' -OutFile $zip;" ^
 "if ((Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash -ne 'c319d7d84178f4aea5c8e5ff915aa262811a22ca726002eb046454067e1cb199') { throw 'Descarga no verificada' };" ^
 "Expand-Archive -LiteralPath $zip -DestinationPath $dir.FullName -Force;" ^
 "if ((Get-FileHash -LiteralPath $env:ROJO -Algorithm SHA256).Hash -ne $exeHash) { throw 'Rojo no verificado' }"
if errorlevel 1 goto failed
echo [2/3] Generando una copia nueva del juego...
set "PLACE=TheWildlands-%RANDOM%-%RANDOM%.rbxlx"
if exist "%PLACE%" goto failed
"%ROJO%" build survival.project.json -o "%PLACE%"
if errorlevel 1 goto failed
if not exist "%PLACE%" goto failed
echo [3/3] Si Studio no se abre, pulsa Ctrl+O en Studio y elige:
echo "%CD%\%PLACE%"
if /i "%~1"=="--build-only" exit /b 0
start "" "%CD%\%PLACE%"
pause
popd
exit /b 0

:missing
echo Extrae el ZIP completo de GitHub antes de iniciar el juego.
goto stop
:failed
echo No se pudo preparar el juego. Comprueba tu conexion y el mensaje anterior.
:stop
pause
popd
exit /b 1
