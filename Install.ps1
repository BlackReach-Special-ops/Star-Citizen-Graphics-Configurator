$ErrorActionPreference='Stop'
# Parse every PowerShell file before copying anything.
foreach($file in Get-ChildItem -LiteralPath $PSScriptRoot -Filter '*.ps1' -File){
 $tokens=$null;$errors=$null
 [void][System.Management.Automation.Language.Parser]::ParseFile($file.FullName,[ref]$tokens,[ref]$errors)
 if($errors.Count -gt 0){throw ('Syntax check failed: '+$file.Name+[Environment]::NewLine+($errors | Out-String))}
}
if(-not (Get-Process -Name StarCitizen -ErrorAction SilentlyContinue)){
 Write-Host 'Running temporary synthetic-file tests (no real game files touched)...'
 & (Join-Path $PSScriptRoot 'SelfTest.ps1')
}else{Write-Host 'Star Citizen is running; fixture tests skipped. Close it before applying settings.'}
$dest=Join-Path $env:LOCALAPPDATA 'BlackReach\GraphicsConfigurator'
[void][IO.Directory]::CreateDirectory($dest)
foreach($f in @('Configurator.ps1','Core.ps1','Start-Gui.ps1','Launch.cmd','Uninstall.ps1','Uninstall.cmd','README.md','SelfTest.ps1','Sources.md','BlackReach.ico')){
 Copy-Item -LiteralPath (Join-Path $PSScriptRoot $f) -Destination (Join-Path $dest $f) -Force
}
$menu=Join-Path ([Environment]::GetFolderPath('Programs')) 'BlackReach'
[void][IO.Directory]::CreateDirectory($menu)
$shell=New-Object -ComObject WScript.Shell
$link=$shell.CreateShortcut((Join-Path $menu 'Star Citizen Graphics Configurator.lnk'))
$link.TargetPath=(Join-Path $dest 'Launch.cmd');$link.WorkingDirectory=$dest;$link.Description='BlackReach Star Citizen graphics profile manager';$link.IconLocation=(Join-Path $dest 'BlackReach.ico')+',0';$link.Save()

# Resolve the current user's actual desktop (including redirected / OneDrive desktops).
$desktop=[Environment]::GetFolderPath([Environment+SpecialFolder]::DesktopDirectory)
if([string]::IsNullOrWhiteSpace($desktop)){throw 'Windows could not resolve your desktop folder.'}
[void][IO.Directory]::CreateDirectory($desktop)
$desktopLink=Join-Path $desktop 'BlackReach Graphics Configurator.lnk'
$shortcut=$shell.CreateShortcut($desktopLink)
$shortcut.TargetPath=(Join-Path $dest 'Launch.cmd')
$shortcut.WorkingDirectory=$dest
$shortcut.Description='Open BlackReach Star Citizen Graphics Configurator'
$shortcut.IconLocation=(Join-Path $dest 'BlackReach.ico')+',0'
$shortcut.Save()
if(-not (Test-Path -LiteralPath $desktopLink -PathType Leaf)){throw 'Desktop shortcut was not created.'}
$check=$shell.CreateShortcut($desktopLink)
if($check.TargetPath -ine (Join-Path $dest 'Launch.cmd')){throw 'Desktop shortcut target verification failed.'}
Write-Host "Desktop shortcut created: $desktopLink" 
$un=$shell.CreateShortcut((Join-Path $menu 'Uninstall Graphics Configurator.lnk'))
$un.TargetPath=(Join-Path $dest 'Uninstall.cmd');$un.WorkingDirectory=$dest;$un.Save()
Write-Host "Installed in $dest. Launch from the BlackReach Graphics Configurator desktop icon or Start > BlackReach."
Write-Host 'Setup completed. Opening the GUI next.'
