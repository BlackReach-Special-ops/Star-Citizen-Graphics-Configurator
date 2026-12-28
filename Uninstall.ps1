$ErrorActionPreference='Stop'
$dest=Join-Path $env:LOCALAPPDATA 'BlackReach\GraphicsConfigurator'
if((Read-Host 'Remove the application and Start shortcuts? Backups and game files will remain. Type YES') -cne 'YES'){exit}
$menu=Join-Path ([Environment]::GetFolderPath('Programs')) 'BlackReach'
foreach($f in @('Star Citizen Graphics Configurator.lnk','Uninstall Graphics Configurator.lnk')){ $p=Join-Path $menu $f;if(Test-Path -LiteralPath $p){Remove-Item -LiteralPath $p} }
foreach($f in @('Configurator.ps1','Core.ps1','Start-Gui.ps1','Launch.cmd','Uninstall.ps1','Uninstall.cmd','README.md','SelfTest.ps1','Sources.md','Install.ps1')){ $p=Join-Path $dest $f;if(Test-Path -LiteralPath $p){Remove-Item -LiteralPath $p} }
Write-Host "Application removed. Backups preserved in $dest\Data. Game configuration has not been altered."
