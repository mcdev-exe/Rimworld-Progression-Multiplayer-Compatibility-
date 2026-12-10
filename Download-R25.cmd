@echo off
setlocal
if not exist "%~dp0Download-R25.ps1" (
  echo Download Download-R25.cmd and Download-R25.ps1 into the same folder.
  pause
  exit /b 1
)
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Download-R25.ps1" %*
set "result=%errorlevel%"
echo.
if not "%result%"=="0" echo Download did not finish. Read the error above before trying again.
pause
exit /b %result%
