@echo off
cd /d "%~dp0"
echo === Carico su GitHub l ultima versione compilata (senza ricompilare) ===
node scripts\publish.cjs
pause
