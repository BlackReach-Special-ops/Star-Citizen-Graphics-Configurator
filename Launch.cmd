@echo off
setlocal
if not exist "%~dp0Start-Gui.ps1" (
 echo Extract the entire ZIP before launching.
 pause
 exit /b 1
)
set "PS=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
"%PS%" -NoLogo -NoProfile -STA -ExecutionPolicy Bypass -File "%~dp0Start-Gui.ps1"
if errorlevel 1 (
 echo GUI launch failed. See error above.
 echo Log: "%LOCALAPPDATA%\BlackReach\GraphicsConfigurator\Logs\launch.log"
 pause
 exit /b 1
)
exit /b 0
