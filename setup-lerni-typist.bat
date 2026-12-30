@echo off
setlocal
set "SCRIPT=%~dp0setup-lerni-typist.ps1"
if not exist "%SCRIPT%" (
    set "SCRIPT=%TEMP%\setup-lerni-typist.ps1"
    echo Setup script not found next to this launcher. Downloading latest from GitHub...
    powershell -NoProfile -ExecutionPolicy Bypass -Command "[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; Invoke-WebRequest -UseBasicParsing 'https://raw.githubusercontent.com/learnamuse/lerni-typist/main/setup-lerni-typist.ps1' -OutFile (Join-Path $env:TEMP 'setup-lerni-typist.ps1')"
)
powershell -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT%" %*
set "RC=%ERRORLEVEL%"
echo.
if not "%RC%"=="0" (
    echo Lerni Typist setup FAILED ^(exit code %RC%^). Read the error above, fix it, then run this launcher again.
) else (
    echo Lerni Typist setup finished successfully. You can close this window.
)
pause
exit /b %RC%
