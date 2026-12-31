@echo off
setlocal
set "PSModulePath="
set "SCRIPT=%~dp0lib\lerni-typist.ps1"
if not exist "%SCRIPT%" (
    echo.
    echo Setup script not found next to this launcher.
    echo Download the full Lerni Typist repository, keep SETUP.bat next to the lib folder, then run it again.
    pause
    exit /b 1
)
powershell -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT%" %*
set "RC=%ERRORLEVEL%"
echo.
if not "%RC%"=="0" (
    echo Lerni Typist did not finish ^(exit code %RC%^). Read the message above, then run this launcher again.
) else (
    echo Lerni Typist finished. You can close this window.
)
pause
exit /b %RC%
