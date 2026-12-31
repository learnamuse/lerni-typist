@echo off
setlocal
set "PSModulePath="
set "SCRIPT=%~dp0lib\lerni-typist.ps1"
if not exist "%SCRIPT%" (
    set "SCRIPT=%TEMP%\lerni-typist.ps1"
    echo Setup script not found next to this launcher. Downloading latest from GitHub...
    if exist "%TEMP%\lerni-typist.ps1" del /f /q "%TEMP%\lerni-typist.ps1" >nul 2>&1
    powershell -NoProfile -ExecutionPolicy Bypass -Command "[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; Invoke-WebRequest -UseBasicParsing 'https://raw.githubusercontent.com/learnamuse/lerni-typist/main/lib/lerni-typist.ps1' -OutFile (Join-Path $env:TEMP 'lerni-typist.ps1')"
    if errorlevel 1 (
        echo.
        echo Lerni Typist setup could not download its script from GitHub.
        echo Check your internet connection, or download the full repository and keep lib\lerni-typist.ps1 next to this launcher.
        pause
        exit /b 1
    )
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
