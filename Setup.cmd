@echo off
setlocal
if not exist "%~dp0Install.ps1" (
 echo Extract the entire ZIP before running Setup.cmd.
 pause
 exit /b 1
)
set "PS=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
"%PS%" -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0Install.ps1"
if errorlevel 1 (
 echo Installation failed. See error above.
 pause
 exit /b 1
)
call "%LOCALAPPDATA%\BlackReach\GraphicsConfigurator\Launch.cmd"
exit /b %errorlevel%
