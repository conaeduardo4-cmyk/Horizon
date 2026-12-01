@echo off
rem qualsiasi programma partito dalla cartella del progetto (Horizon, electron, app-builder di una build rimasta appesa)
rem Horizon gira come amministratore: per chiuderlo e cancellare i suoi file serve esserlo anche qui
net session >nul 2>&1
if errorlevel 1 (
  echo Serve l'amministratore: confermo la richiesta di Windows...
  powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
  exit /b
)
cd /d "%~dp0"
echo === Horizon: chiudo eventuali finestre aperte ===
taskkill /IM Horizon.exe /F /T >nul 2>&1
powershell -NoProfile -Command "Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.Path -like '*\darkktools\*' -and $_.Id -ne $PID } | Stop-Process -Force" >nul 2>&1
taskkill /IM DarkkTools.exe /F >nul 2>&1
powershell -NoProfile -Command "Get-Process electron -ErrorAction SilentlyContinue | Where-Object { $_.Path -like '*darkktools*' } | Stop-Process -Force" >nul 2>&1
timeout /t 2 /nobreak >nul

echo === Horizon: pulisco la build precedente ===
if exist "release\win-unpacked.tmp" rmdir /s /q "release\win-unpacked.tmp"
if exist "release\win-unpacked" rmdir /s /q "release\win-unpacked"
if exist "release\win-unpacked" (
  echo *** Non riesco a cancellare release\win-unpacked: un file e ancora in uso.
  echo     Chiudi Horizon ^(anche dalla barra delle icone^) e riprova. ***
  pause
  exit /b 1
)

if not exist "node_modules\motion" (
  echo === Horizon: installo le dipendenze ===
  call npm install
  if errorlevel 1 (
    echo *** INSTALLAZIONE NON RIUSCITA: guarda l errore qui sopra ***
    pause
    exit /b 1
  )
)
echo.
echo === Horizon: compilo l app (qualche minuto) ===
set TENTATIVO=1
:build
call npm run dist
if not errorlevel 1 goto ok
if %TENTATIVO% GEQ 3 goto fail
set /a TENTATIVO+=1
echo.
echo === Build non riuscita, riprovo: tentativo %TENTATIVO% di 3 ===
timeout /t 5 /nobreak >nul
if exist "release\win-unpacked.tmp" rmdir /s /q "release\win-unpacked.tmp"
if exist "release\win-unpacked" rmdir /s /q "release\win-unpacked"
goto build

:fail
echo.
echo *** BUILD NON RIUSCITA: guarda l errore qui sopra ***
echo     Se e un errore EPERM: aggiungi la cartella darkktools alle esclusioni di Windows Defender
echo     ^(Sicurezza di Windows ^> Protezione da virus ^> Esclusioni^) e riprova.
pause
exit /b 1

:ok
echo.
echo === Fatto! Avvio l installer ===
for %%F in ("release\Horizon Setup *.exe") do start "" "%%F"
pause
