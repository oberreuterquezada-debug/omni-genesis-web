@echo off
echo ============================================
echo  OMNI-GENESIS - Firebase Preview Deploy
echo ============================================
echo.

set "FIREBASE=%APPDATA%\npm\firebase.cmd"
set "NODE_PATH=C:\Program Files\nodejs"
set PATH=%NODE_PATH%;%APPDATA%\npm;%PATH%

cd /d d:\omni_genesis_web_final

echo Seleccionando proyecto...
"%FIREBASE%" use omni-genesis-dev

echo.
echo Desplegando preview channel (30 dias)...
"%FIREBASE%" hosting:channel:deploy omni-genesis-preview --project omni-genesis-dev --expires 30d

echo.
echo ============================================
pause
