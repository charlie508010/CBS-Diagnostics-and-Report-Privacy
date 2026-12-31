@echo off
powershell.exe -NoLogo -NoProfile -File "%~dp0Windows-CBS-Diagnostic.ps1" %*
set "DIAG_EXIT=%ERRORLEVEL%"
echo.
echo Diagnostic process exit code: %DIAG_EXIT%
pause
exit /b %DIAG_EXIT%