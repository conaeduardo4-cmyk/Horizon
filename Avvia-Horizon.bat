@echo off
rem serve l'amministratore per scrivere nella cartella di Rocket League (swap oggetti)
net session >nul 2>&1
if errorlevel 1 (
  echo Chiedo i permessi di amministratore...
  powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
  exit /b
)
cd /d "%~dp0"
echo === Horizon: avvio in modalita sviluppo (codice attuale della cartella) ===

where node >nul 2>&1
if errorlevel 1 (
  echo *** Node.js non trovato: installa Node.js 22.12 o piu recente da nodejs.org e riprova. ***
  pause
  exit /b 1
)

rem chiude TUTTE le copie di Horizon rimaste aperte (anche quella installata e quella nella barra delle icone),
rem altrimenti resta attiva la versione vecchia e il controller virtuale resta in mano a lei
echo Chiudo eventuali Horizon gia aperti...
taskkill /IM Horizon.exe /F >nul 2>&1
taskkill /IM DarkkTools.exe /F >nul 2>&1
powershell -NoProfile -Command "Get-CimInstance Win32_Process -Filter \"Name='electron.exe'\" | Where-Object { $_.CommandLine -like '*darkktools*' -or $_.ExecutablePath -like '*darkktools*' } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force }" >nul 2>&1
for /f "tokens=5" %%P in ('netstat -ano ^| findstr ":5174 " ^| findstr LISTENING') do taskkill /PID %%P /F >nul 2>&1
timeout /t 1 /nobreak >nul

rem dipendenze: si reinstallano da sole quando package.json cambia (non solo la prima volta)
node scripts\check-deps.cjs
if errorlevel 1 (
  echo Aggiorno le dipendenze, qualche minuto...
  call npm install
  if errorlevel 1 (
    echo *** INSTALLAZIONE NON RIUSCITA: guarda l errore qui sopra ***
    pause
    exit /b 1
  )
  node scripts\check-deps.cjs --write
  rem cache di Vite: dopo un aggiornamento la ricostruisce da zero
  if exist "node_modules\.vite" rmdir /s /q "node_modules\.vite"
)

call npm run electron:dev
pause
