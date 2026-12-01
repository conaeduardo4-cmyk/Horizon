@echo off
rem qualsiasi programma partito dalla cartella del progetto (Horizon, electron, app-builder di una build rimasta appesa)
rem Horizon gira come amministratore: per chiuderlo e cancellare i suoi file serve esserlo anche qui
net session >nul 2>&1
if errorlevel 1 (
  echo Serve l'amministratore: confermo la richiesta di Windows...
  powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
  exit /b
)
setlocal
cd /d "%~dp0"
echo === Horizon: pubblica un aggiornamento ===
echo.
if "%GH_TOKEN%"=="" (
  echo *** Manca la chiave di GitHub ^(GH_TOKEN^). ***
  echo     1. Creala su https://github.com/settings/tokens?type=beta
  echo        Repository: solo darkktools-releases  -  Permessi: Contents = Read and write
  echo     2. In Windows cerca "variabili d'ambiente" ^> Variabili d'ambiente ^> Nuova ^(utente^)
  echo        Nome: GH_TOKEN   Valore: la chiave
  echo     3. Chiudi questa finestra e rilancia questo file.
  pause
  exit /b 1
)

for /f "delims=" %%V in ('node -p "require('./package.json').version"') do set ATTUALE=%%V
echo Versione attuale: %ATTUALE%
echo Scrivi la nuova versione ^(es. 0.2.1^) oppure premi Invio per aumentare di uno l'ultimo numero.
set /p NUOVA=Nuova versione: 
if "%NUOVA%"=="" (
  call npm version patch --no-git-tag-version >nul
) else (
  call npm version %NUOVA% --no-git-tag-version >nul
)
if errorlevel 1 (
  echo *** Versione non valida. ***
  pause
  exit /b 1
)
for /f "delims=" %%V in ('node -p "require('./package.json').version"') do set NUOVA=%%V
echo.
echo === Compilo e pubblico la versione %NUOVA% ^(qualche minuto^) ===
taskkill /IM Horizon.exe /F /T >nul 2>&1
powershell -NoProfile -Command "Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.Path -like '*\darkktools\*' -and $_.Id -ne $PID } | Stop-Process -Force" >nul 2>&1
taskkill /IM Horizon-Updater.exe /F >nul 2>&1
taskkill /IM DarkkTools.exe /F >nul 2>&1
rem Horizon avviato da sorgente (Avvia-Horizon.bat): gira come electron.exe dentro node_modules e tiene bloccati i file
powershell -NoProfile -Command "Get-Process electron,node -ErrorAction SilentlyContinue | Where-Object { $_.Path -like '*darkktools*' -and $_.Id -ne $PID } | Stop-Process -Force" >nul 2>&1
timeout /t 2 /nobreak >nul
if exist "release\win-unpacked" rmdir /s /q "release\win-unpacked"
if exist "release\win-unpacked" (
  echo *** Non riesco a cancellare release\win-unpacked: un file e ancora in uso.
  echo     Chiudi Horizon ^(anche la finestra di Avvia-Horizon.bat^) e le cartelle aperte in release, poi riprova. ***
  pause
  exit /b 1
)
rem installer vecchi e file temporanei di NSIS: liberano spazio e memoria (evita "error creating mmap")
del /q "release\*Setup*.exe" "release\*Setup*.blockmap" "release\*.nsis.7z" >nul 2>&1
del /q "%TEMP%\ns*.tmp" >nul 2>&1
set TENTATIVO=1
:build
call npm run dist
if not errorlevel 1 goto compilato
if %TENTATIVO% GEQ 3 goto noncompilato
set /a TENTATIVO+=1
echo.
echo === L installer non e venuto ^(capita ogni tanto^): riprovo, tentativo %TENTATIVO% di 3 ===
del /q "%TEMP%\ns*.tmp" >nul 2>&1
timeout /t 3 /nobreak >nul
goto build
:noncompilato
if 1==1 (
  echo.
  echo *** COMPILAZIONE NON RIUSCITA: guarda l errore qui sopra ***
  pause
  exit /b 1
)
echo.
:compilato
echo === Carico su GitHub ===
node scripts\publish.cjs
if errorlevel 1 (
  echo.
  echo *** PUBBLICAZIONE NON RIUSCITA: guarda l errore qui sopra ***
  pause
  exit /b 1
)
echo.
echo === Fatto! Versione %NUOVA% pubblicata. ===
echo Chi ha Horizon installato ricevera l'avviso di aggiornamento entro pochi minuti dall'avvio.
start "" "https://github.com/conaeduardo4-cmyk/darkktools-releases/releases"
pause
