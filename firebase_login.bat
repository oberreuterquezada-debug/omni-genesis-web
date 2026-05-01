@echo off
echo ============================================
echo  OMNI-GENESIS - Firebase Login + Deploy
echo ============================================
echo.

:: Configurar PATH con Node.js y npm global
set PATH=C:\Program Files\nodejs;%APPDATA%\npm;%PATH%

:: Verificar que firebase esta disponible
echo [1/4] Verificando Firebase CLI...
firebase.cmd --version
if %errorlevel% neq 0 (
    echo ERROR: Firebase CLI no encontrado
    pause
    exit /b 1
)

:: Login interactivo
echo.
echo [2/4] Iniciando login con Google...
echo Se abrira el navegador. Inicia sesion y vuelve aqui.
echo.
firebase.cmd login

:: Verificar login exitoso
echo.
echo [3/4] Verificando autenticacion...
firebase.cmd projects:list
if %errorlevel% neq 0 (
    echo ERROR: No se pudo autenticar. Intenta de nuevo.
    pause
    exit /b 1
)

:: Deploy
echo.
echo [4/4] Desplegando a Firebase Hosting...
cd /d d:\omni_genesis_web_final
firebase.cmd deploy --only hosting

echo.
echo ============================================
echo  Deploy completado!
echo ============================================
pause
