@echo off
rem Prova dello scrittore di pacchetti (Scenario, passo 1). Serve l'amministratore per scrivere nella cartella del gioco.
net session >nul 2>&1
if errorlevel 1 (
  powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
  exit /b
)
cd /d "%~dp0"
tasklist /FI "IMAGENAME eq RocketLeague.exe" | find /I "RocketLeague.exe" >nul
if not errorlevel 1 (
  echo Chiudi Rocket League e riprova.
  pause
  exit /b 1
)
echo.
echo  1 = Applica la prova (Salty Shores senza lo scenario esterno)
echo  2 = Togli la prova (Salty Shores originale)
echo.
choice /C 12 /N /M "Scegli 1 o 2: "
if errorlevel 2 (
  node scripts\prova-scrittore.cjs togli
) else (
  node scripts\prova-scrittore.cjs applica
)
pause
