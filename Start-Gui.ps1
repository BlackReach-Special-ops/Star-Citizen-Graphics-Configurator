$ErrorActionPreference='Stop'
$logDir=Join-Path $env:LOCALAPPDATA 'BlackReach\GraphicsConfigurator\Logs'
$log=Join-Path $logDir 'launch.log'
try{
 [void][IO.Directory]::CreateDirectory($logDir)
 [IO.File]::AppendAllText($log,([DateTime]::Now.ToString('s')+' Launching 0.2.1 from '+$PSScriptRoot+[Environment]::NewLine))
 foreach($name in @('Core.ps1','Configurator.ps1')){
  $tokens=$null;$errors=$null
  $file=Join-Path $PSScriptRoot $name
  [void][System.Management.Automation.Language.Parser]::ParseFile($file,[ref]$tokens,[ref]$errors)
  if($errors.Count -gt 0){throw ('Syntax error in '+$name+[Environment]::NewLine+($errors | Out-String))}
 }
 & (Join-Path $PSScriptRoot 'Configurator.ps1')
 [IO.File]::AppendAllText($log,([DateTime]::Now.ToString('s')+' GUI returned normally'+[Environment]::NewLine))
 exit 0
}catch{
 $detail=($_ | Out-String)+[Environment]::NewLine+$_.ScriptStackTrace
 try{[IO.File]::AppendAllText($log,([DateTime]::Now.ToString('s')+' STARTUP FAILED '+$detail+[Environment]::NewLine))}catch{}
 Write-Host $detail -ForegroundColor Red
 Write-Host ('Launch log: '+$log)
 try{
  Add-Type -AssemblyName System.Windows.Forms
  [void][System.Windows.Forms.MessageBox]::Show(('The GUI could not start. Details: '+$log+[Environment]::NewLine+$detail),'BlackReach startup error','OK','Error')
 }catch{}
 exit 1
}
