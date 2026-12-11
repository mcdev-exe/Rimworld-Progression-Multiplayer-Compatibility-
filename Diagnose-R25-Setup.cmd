@echo off
setlocal
title R25 Setup - keep this window open
set "R25_SETUP_FOLDER=%~dp0"
echo R25 setup diagnostic
echo Place this file beside Setup.cmd in Progression First Session R25.
echo The window will stay open after setup finishes or reports an error.
echo.
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoLogo -NoProfile -NoExit -ExecutionPolicy Bypass -Command "& { $ErrorActionPreference='Stop'; $transcribing=$false; $logPath=$null; try { $localRoot=$env:LOCALAPPDATA; if ([string]::IsNullOrWhiteSpace($localRoot)) { $localRoot=[Environment]::GetFolderPath('LocalApplicationData') }; if ([string]::IsNullOrWhiteSpace($localRoot)) { $localRoot=[IO.Path]::GetTempPath() }; $reportRoot=Join-Path $localRoot 'Progression First Session R25\SetupReports'; New-Item -ItemType Directory -Path $reportRoot -Force | Out-Null; $logPath=Join-Path $reportRoot ('setup-'+[DateTime]::UtcNow.ToString('yyyyMMdd-HHmmss')+'-'+[Guid]::NewGuid().ToString('N')+'.txt'); Start-Transcript -LiteralPath $logPath -ErrorAction Stop | Out-Null; $transcribing=$true; $setup=Join-Path $env:R25_SETUP_FOLDER 'Tools\Setup.ps1'; Write-Host ('Setup script: '+$setup); Write-Host ('PowerShell version: '+$PSVersionTable.PSVersion); Write-Host ('Diagnostic log: '+$logPath); Write-Host 'Checking the pack can take several minutes before the game-folder prompt appears.'; if (-not (Test-Path -LiteralPath $setup -PathType Leaf)) { throw 'Tools\Setup.ps1 was not found. Move Diagnose-R25-Setup.cmd beside Setup.cmd inside the extracted Progression First Session R25 folder.' }; & $setup; Write-Host 'Setup returned normally. Look above for its Ready message.' } catch { Write-Host ''; Write-Host 'SETUP ERROR - copy the details below:' -ForegroundColor Red; $_ | Format-List * -Force | Out-Host; Write-Host $_.ScriptStackTrace } finally { if ($logPath) { Write-Host ''; Write-Host ('Diagnostic log: '+$logPath) }; Write-Host 'This window stays open. Close it when you have saved the error or setup has finished.'; if ($transcribing) { Stop-Transcript | Out-Null } } }"
echo.
echo PowerShell has exited. This command window will remain open.
echo Close the window when you have saved the error details.
"%ComSpec%" /d /k
