$ErrorActionPreference='Stop'
$dest=Join-Path $env:LOCALAPPDATA 'BlackReach\GraphicsConfigurator'
if((Read-Host 'Remove the application and desktop/Start shortcuts? Backups and game files will remain. Type YES') -cne 'YES'){exit}
$menu=Join-Path ([Environment]::GetFolderPath('Programs')) 'BlackReach'
foreach($f in @('Star Citizen Graphics Configurator.lnk','Uninstall Graphics Configurator.lnk')){ $p=Join-Path $menu $f;if(Test-Path -LiteralPath $p){Remove-Item -LiteralPath $p} }
$desktop=[Environment]::GetFolderPath([Environment+SpecialFolder]::DesktopDirectory)
if(-not [string]::IsNullOrWhiteSpace($desktop)){
 $desktopLink=Join-Path $desktop 'BlackReach Graphics Configurator.lnk'
 if(Test-Path -LiteralPath $desktopLink -PathType Leaf){
  $shell=New-Object -ComObject WScript.Shell
  $shortcut=$shell.CreateShortcut($desktopLink)
  if($shortcut.TargetPath -ieq (Join-Path $dest 'Launch.cmd')){Remove-Item -LiteralPath $desktopLink}
 }
}
foreach($f in @('Configurator.ps1','Core.ps1','Start-Gui.ps1','Launch.cmd','Uninstall.ps1','Uninstall.cmd','README.md','SelfTest.ps1','Sources.md','Install.ps1','BlackReach.ico')){ $p=Join-Path $dest $f;if(Test-Path -LiteralPath $p){Remove-Item -LiteralPath $p} }
Write-Host "Application removed. Backups preserved in $dest\Data. Game configuration has not been altered."
