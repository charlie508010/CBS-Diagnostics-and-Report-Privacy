@echo off
powershell.exe -NoLogo -NoProfile -File "%~dp0Protect-DiagnosticReports.ps1" %*
set "PRIVACY_EXIT=%ERRORLEVEL%"
echo.
echo Privacy process exit code: %PRIVACY_EXIT%
pause
exit /b %PRIVACY_EXIT%