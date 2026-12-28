Set-StrictMode -Version 2
$ErrorActionPreference = 'Stop'
$script:Settings = @(
 @{Key='SysSpec_ObjectDetail';Label='Object detail';Q='Medium';B='Medium';P='Medium'},
 @{Key='SysSpec_ObjectViewDistance';Label='Object view distance';Q='High';B='Medium';P='Medium'},
 @{Key='SysSpec_PlanetVolumetricClouds';Label='Planetary clouds';Q='High';B='Medium';P='Low'},
 @{Key='SysSpec_GasCloud';Label='Gas clouds';Q='Medium';B='Low';P='Low'},
 @{Key='SysSpec_Fog';Label='Local fog';Q='Medium';B='Low';P='Low'},
 @{Key='SysSpec_PlanetScatter';Label='Planet scattering';Q='High';B='Medium';P='Low'},
 @{Key='SysSpec_ShadowMaps';Label='Shadow maps';Q='High';B='Medium';P='Low'},
 @{Key='SysSpec_ShadowScreenSpace';Label='Screen-space shadows';Q='High';B='Medium';P='Low'},
 @{Key='SysSpec_TextureQuality';Label='Texture quality';Q='High';B='High';P='Medium'},
 @{Key='SysSpec_TextureDetail';Label='Detail textures';Q='High';B='High';P='Medium'},
 @{Key='SysSpec_TextureFiltering';Label='Texture filtering';Q='High';B='High';P='Medium'},
 @{Key='SysSpec_TextureGround';Label='Ground textures';Q='High';B='High';P='Medium'},
 @{Key='SysSpec_WaterCaustics';Label='Water caustics';Q='Medium';B='Low';P='Low'},
 @{Key='SysSpec_WaterSim';Label='Water simulation';Q='Medium';B='Low';P='Low'},
 @{Key='SysSpec_Shading';Label='Shader quality';Q='High';B='High';P='Medium'},
 @{Key='SysSpec_PostProcessing';Label='Post effects';Q='Medium';B='Low';P='Low'},
 @{Key='SysSpec_Particles';Label='Particles';Q='High';B='Medium';P='Medium'},
 @{Key='SysSpec_PlanetTerrainVirtualTextures';Label='Planet terrain textures';Q='High';B='Medium';P='Medium'},
 @{Key='SysSpec_VideoComms';Label='Video communications';Q='High';B='Medium';P='Low'},
 @{Key='MotionBlur';Label='Motion blur';Q='Off';B='Off';P='Off'},
 @{Key='FilmGrain';Label='Film grain';Q='Off';B='Off';P='Off'},
 @{Key='HmdDepthOfField';Label='VR depth of field';Q='0.25';B='0';P='0';VR=$true},
 @{Key='Upscaling';Label='DLSS upscaling preset';Q='Keep';B='Keep';P='Keep'},
 @{Key='UpscalingTechnique';Label='Upscaling technique';Q='Keep';B='Keep';P='Keep'},
 @{Key='UpscalingModel';Label='Upscaling model';Q='Keep';B='Keep';P='Keep'}
)
$script:GlobalKeys = @('r_ssdo','sys_MaxFPS','sys_maxidleFPS','r.graphicsRenderer','r_HDRDisplayOutput','r_MotionBlur','r_DepthOfField','r_filmgrain','r_vignetteBlur','q_ShaderFX','q_ShaderGlass','q_ShaderParticle','q_ShaderPostProcess','q_ShaderShadow','q_ShaderSky','q_ShaderWater','r_StereoMode','r_StereoDepthOfField','r_StereoDepthOfFieldScale','r_StereoDepthComposition','r_StereoModeAllowHDR','r_VSync','r_VSync_disablePIAdjustment','r_Flares','r_Coronas','r_GlowAnamorphicFlares','r.Shadows.ScreenSpace')
$script:Utf8 = New-Object System.Text.UTF8Encoding($false)
function Get-Key($s,[string]$mode) {
 if($s.Key -eq 'HmdDepthOfField') { if($mode -eq 'VR') {return $s.Key}; return $null }
 if($mode -eq 'VR'){return ($s.Key+'_VR')};return $s.Key
}
function Get-Target([string]$root,[string]$mode) {
 $name=if($mode -eq 'VR'){'attributesVR.xml'}else{'attributes.xml'}
 Join-Path $root ('USER\Client\0\Profiles\default\'+$name)
}
function Assert-Root([string]$root) {
 if(-not (Test-Path -LiteralPath (Join-Path $root 'Bin64\StarCitizen.exe') -PathType Leaf)){throw 'Choose the LIVE or PTU directory containing Bin64\StarCitizen.exe.'}
 if(-not (Test-Path -LiteralPath (Join-Path $root 'USER\Client\0\Profiles\default') -PathType Container)){throw 'Profile directory missing. Launch the game normally once, then exit.'}
}
function Assert-Closed { if(Get-Process -Name StarCitizen -ErrorAction SilentlyContinue){throw 'Close Star Citizen before reading/writing a profile.'} }
function Read-Profile([string]$path) {
 if(-not (Test-Path -LiteralPath $path -PathType Leaf)){throw "Missing $path. Launch in the selected mode, save settings and exit."}
 $doc=New-Object System.Xml.XmlDocument
 $doc.PreserveWhitespace=$true
 $readerSettings=New-Object System.Xml.XmlReaderSettings
 $readerSettings.DtdProcessing=[System.Xml.DtdProcessing]::Prohibit
 $reader=[System.Xml.XmlReader]::Create($path,$readerSettings)
 try{$doc.Load($reader)}finally{$reader.Dispose()}
 if($doc.DocumentElement.Name -ne 'Attributes'){throw 'Unexpected XML root.'}
 return ,$doc
}
function Find-Attr($doc,[string]$key) {
 $matches=@($doc.DocumentElement.SelectNodes('Attr') | Where-Object {$_.GetAttribute('name') -ceq $key})
 if($matches.Count -gt 1){throw "Duplicate attribute: $key"}
 if($matches.Count -eq 1){return $matches[0]}
 return $null
}
function Get-Values($doc,[string]$mode){
 $map=@{}
 foreach($s in $script:Settings){$key=Get-Key $s $mode;if($key){$n=Find-Attr $doc $key;if($null -ne $n){$map[$key]=$n.GetAttribute('value')}}}
 return $map
}
function Set-Values($doc,[hashtable]$values,[string]$mode) {
 $allowed=@($script:Settings | ForEach-Object {Get-Key $_ $mode} | Where-Object {$_})
 foreach($key in $values.Keys){
  if($key -cnotin $allowed){throw "Unexpected key $key"}
  $n=Find-Attr $doc $key
  if($null -eq $values[$key]){if($null -ne $n){[void]$n.ParentNode.RemoveChild($n)};continue}
  if([string]$values[$key] -notmatch '^-?\d+(\.\d+)?$'){throw "Non-numeric value for $key"}
  if($null -eq $n){$n=$doc.CreateElement('Attr');$n.SetAttribute('name',$key);[void]$doc.DocumentElement.AppendChild($n)}
  $n.SetAttribute('value',[string]$values[$key])
 }
}
function Get-Store([string]$root,[string]$base) {
 $sha=[Security.Cryptography.SHA256]::Create()
 try{$hash=([BitConverter]::ToString($sha.ComputeHash($script:Utf8.GetBytes([IO.Path]::GetFullPath($root).ToLowerInvariant())))).Replace('-','').Substring(0,16)}finally{$sha.Dispose()}
 $p=Join-Path $base $hash;[void][IO.Directory]::CreateDirectory($p);return $p
}
function Read-State([string]$store){
 $path=Join-Path $store 'state.json'
 if(Test-Path -LiteralPath $path){
  $obj=Get-Content -LiteralPath $path -Raw | ConvertFrom-Json
  $state=@{Calibration=@{};Saved=@{}}
  foreach($section in @('Calibration','Saved')){
   if($null -ne $obj.PSObject.Properties[$section]){foreach($p in $obj.$section.PSObject.Properties){$state[$section][$p.Name]=$p.Value}}
  };return $state
 };return @{Calibration=@{};Saved=@{}}
}
function Save-State($store,$state){Write-AtomicText (Join-Path $store 'state.json') ($state|ConvertTo-Json -Depth 8)}
function Write-AtomicText([string]$path,[string]$text) {
 $temp=$path+'.brtmp-'+[guid]::NewGuid().ToString('N')
 try {
  [IO.File]::WriteAllText($temp,$text,$script:Utf8)
  if([IO.File]::Exists($path)){[IO.File]::Replace($temp,$path,[System.Management.Automation.Language.NullString]::Value)}else{[IO.File]::Move($temp,$path)}
 }finally{if([IO.File]::Exists($temp)){[IO.File]::Delete($temp)}}
}
function Write-AtomicBytes([string]$path,[byte[]]$bytes){
 $temp=$path+'.brtmp-'+[guid]::NewGuid().ToString('N')
 try{[IO.File]::WriteAllBytes($temp,$bytes);if([IO.File]::Exists($path)){[IO.File]::Replace($temp,$path,[System.Management.Automation.Language.NullString]::Value)}else{[IO.File]::Move($temp,$path)}}finally{if([IO.File]::Exists($temp)){[IO.File]::Delete($temp)}}
}
function New-Snapshot([string]$store,[string[]]$paths,[string]$label) {
 $dir=Join-Path $store ($label+'-'+(Get-Date -Format 'yyyyMMdd-HHmmss-fff')+'-'+[guid]::NewGuid().ToString('N').Substring(0,6))
 [void][IO.Directory]::CreateDirectory($dir)
 foreach($p in $paths){$name=[IO.Path]::GetFileName($p);if(Test-Path -LiteralPath $p -PathType Leaf){Copy-Item -LiteralPath $p -Destination (Join-Path $dir $name)}else{[IO.File]::WriteAllText((Join-Path $dir ($name+'.absent')),'')}}
 return $dir
}
function Initialize-Original([string]$root,[string]$store){
 $dir=Join-Path $store 'original'
 if(Test-Path -LiteralPath $dir){return}
 $stage=New-Snapshot $store @((Get-Target $root 'Desktop'),(Get-Target $root 'VR'),(Join-Path $root 'user.cfg')) 'initial'
 Move-Item -LiteralPath $stage -Destination $dir
}
function Restore-SnapshotFile([string]$dir,[string]$path) {
 $name=[IO.Path]::GetFileName($path);$src=Join-Path $dir $name
 if(Test-Path -LiteralPath $src -PathType Leaf){Write-AtomicBytes $path ([IO.File]::ReadAllBytes($src))}
 elseif(Test-Path -LiteralPath (Join-Path $dir ($name+'.absent')) -PathType Leaf){if(Test-Path -LiteralPath $path -PathType Leaf){Remove-Item -LiteralPath $path}}
 else{throw "Backup is missing $name."}
}
function Get-CfgText([string]$path){if(Test-Path -LiteralPath $path -PathType Leaf){return [IO.File]::ReadAllText($path)};return ''}
function Edit-Cfg([string]$text,[bool]$suspend,[string]$ssdo) {
 if(-not $suspend -and $ssdo -eq 'Keep'){return $text}
 $lines=[Collections.Generic.List[string]]::new()
 foreach($line in ($text -split '\r?\n')){
  $key=if($line -match '^\s*([\w.]+)\s*='){$Matches[1]}else{''}
  if(($suspend -and $key -in $script:GlobalKeys) -or ($ssdo -ne 'Keep' -and $key -eq 'r_ssdo')){continue}
  $lines.Add($line)
 }
 if($ssdo -in @('0','2')){$lines.Add('r_ssdo = '+$ssdo)}
 return ($lines -join "`r`n")
}
function Get-Plan($doc,[string]$mode,[string]$profile,$state,[bool]$experimental) {
 $current=Get-Values $doc $mode;$map=@();$group= switch($profile){'Quality'{'Q'} 'Balanced'{'B'} 'Performance'{'P'} default{throw 'Unknown profile'}}
 $savedKey="$mode/$profile"
 $saved=$null;if($state.Saved.ContainsKey($savedKey)){$saved=$state.Saved[$savedKey]}
 foreach($s in $script:Settings){
  $key=Get-Key $s $mode;if(-not $key){continue}
  $now=if($current.ContainsKey($key)){$current[$key]}else{'(missing)'}
  $tier=$s[$group];$proposed=$null;$status='Not calibrated'
  if($mode -eq 'Desktop' -and $profile -in @('Quality','Balanced')){
   if($s.Key -in @('SysSpec_ObjectDetail','SysSpec_ObjectViewDistance','SysSpec_PlanetScatter','SysSpec_PlanetVolumetricClouds')){$tier='High'}
  }
  if($null -ne $saved){
   $property=$saved.PSObject.Properties[$key]
   if($saved -is [hashtable]){if($saved.ContainsKey($key)){$proposed=[string]$saved[$key]}}
   elseif($null -ne $property){$proposed=[string]$property.Value}
   if($null -ne $proposed){$status='Captured from game';$tier='Saved raw value'}
  }elseif($tier -eq 'Keep'){$status='Leave unchanged'}
  elseif($now -eq '(missing)'){$status='Missing in current file'}
  elseif($tier -eq 'Off'){$proposed='0';$status='Documented off'}
  elseif($s.Key -eq 'HmdDepthOfField'){$proposed=$tier;$status='VR slider candidate'}
  else{
   $ck="$mode/$key/$tier"
   if($state.Calibration.ContainsKey($ck)){$proposed=[string]$state.Calibration[$ck];$status='Captured tier'}
   elseif($experimental -and $s.Key -notin @('SysSpec_TextureGround','SysSpec_WaterCaustics','SysSpec_TextureDetail','SysSpec_TextureFiltering')){
    $proposed=[string](@{'Low'=1;'Medium'=2;'High'=3;'Very High'=4}[$tier]);$status='UNVERIFIED candidate raw code'
   }
  }
  if($now -eq '(missing)'){$proposed=$null;$status='Missing in current file'}
  $map+= [pscustomobject]@{Key=$key;Label=$s.Label;Current=$now;Target=$tier;Proposed=$proposed;Evidence=$status}
 };return $map
}
function Commit-Changes([string]$root,[string]$store,[hashtable]$writes) {
 Assert-Closed;Assert-Root $root
 Initialize-Original $root $store
 $paths=@($writes.Keys);$backup=New-Snapshot $store $paths 'backup'
 $attempted=@()
 try{
  foreach($p in $paths){
   $attempted+= $p
   if($null -eq $writes[$p]){if(Test-Path -LiteralPath $p){Remove-Item -LiteralPath $p}}
   else{Write-AtomicText $p ([string]$writes[$p])}
  }
  foreach($p in $paths){
   if($null -eq $writes[$p]){
    if(Test-Path -LiteralPath $p){throw "Delete verification failed: $p"}
   }elseif(-not (Test-Path -LiteralPath $p -PathType Leaf) -or [IO.File]::ReadAllText($p) -cne [string]$writes[$p]){
    throw "Read-back verification failed: $p"
   }
  }
 }catch{
  $failure=$_.Exception.Message;$rollback=@()
  foreach($p in $attempted){try{Restore-SnapshotFile $backup $p}catch{$rollback+= "$p : $($_.Exception.Message)"}}
  if($rollback.Count){throw ("Apply failed: $failure. Rollback incomplete. Backup: $backup. "+($rollback -join '; '))}
  throw "Apply failed: $failure. Previous files restored. Backup: $backup"
 }
 return $backup
}
function Get-RecommendedCfg([string]$text,[string]$mode,[string]$preset,[bool]$cleanShaders,[string]$ssdo){
 # Shared startup configuration: no mode-specific sys_spec values, no renderer/stereo/depth/HDR changes.
 $lines=[Collections.Generic.List[string]]::new()
 $inBlock=$false
 foreach($line in ($text -split '\r?\n')){
  if($line -match '^\s*; BlackReach Graphics Configurator BEGIN\s*$'){$inBlock=$true;continue}
  if($line -match '^\s*; BlackReach Graphics Configurator END\s*$'){$inBlock=$false;continue}
  if($inBlock){if($ssdo -eq 'Keep' -and $line -match '^\s*r_ssdo\s*='){$lines.Add($line)}elseif($line -notmatch '^\s*(;|$|r_MotionBlur\s*=|r_ssdo\s*=)'){$lines.Add($line)};continue}
  $key=if($line -match '^\s*([\w.]+)\s*='){$Matches[1]}else{''}
  if($key -eq 'r_MotionBlur'){continue}
  if($cleanShaders -and ($key -like 'q_Shader*' -or $key -in @('q_Quality','q_Renderer','sys_spec','sys_spec_Quality','sys_spec_Full') -or $key -like 'sys_spec_*')){continue}
  if($ssdo -ne 'Keep' -and $key -eq 'r_ssdo'){continue}
  $lines.Add($line)
 }
 if($inBlock){throw 'Unclosed BlackReach block in user.cfg. Restore the original or repair its marker before applying.'}
 while($lines.Count -gt 0 -and [string]::IsNullOrWhiteSpace($lines[$lines.Count-1])){$lines.RemoveAt($lines.Count-1)}
 if($lines.Count){$lines.Add('')}
 $lines.Add('; BlackReach Graphics Configurator BEGIN')
 $lines.Add("; Last selected profile: $mode / $preset. These CVars are GLOBAL.")
 $lines.Add('r_MotionBlur = 0')
 if($ssdo -in @('0','2')){$lines.Add("r_ssdo = $ssdo")}
 $lines.Add('; BlackReach Graphics Configurator END')
 $lines.Add('')
 return ($lines -join "`r`n")
}
function Get-Hardware {
 $gpu=@();$cpu='Unknown CPU';$ram=0;$runtime='Not detected'
 try{$gpu=@(Get-CimInstance Win32_VideoController -ErrorAction Stop | ForEach-Object {$_.Name})}catch{}
 try{$cpu=(@(Get-CimInstance Win32_Processor -ErrorAction Stop | ForEach-Object {$_.Name}) -join ', ')}catch{}
 try{$ram=[math]::Round((Get-CimInstance Win32_ComputerSystem -ErrorAction Stop).TotalPhysicalMemory / 1GB)}catch{}
 try{$runtime=(Get-ItemProperty -LiteralPath 'HKLM:\SOFTWARE\Khronos\OpenXR\1' -Name ActiveRuntime -ErrorAction Stop).ActiveRuntime}catch{}
 if(-not $gpu.Count){$gpu=@('Unknown GPU')}
 return [pscustomobject]@{GPU=($gpu -join ', ');CPU=$cpu;RAM=$ram;Runtime=$runtime}
}
function Get-Recommendation($hw,[string]$mode){
 if($hw.GPU -match 'RTX\s*50(80|90)'){
  if($mode -eq 'VR'){return 'Balanced'}
  if($hw.CPU -match '5800X3D' -or ($hw.RAM -gt 0 -and $hw.RAM -lt 32)){return 'Balanced'}
  return 'Quality'
 }
 if($hw.GPU -match 'RTX\s*50(60|50)' -and $mode -eq 'VR'){return 'Performance'}
 return 'Balanced'
}
function Resolve-GameRoot([string]$raw){
 if([string]::IsNullOrWhiteSpace($raw)){throw 'Select the LIVE or PTU game installation.'}
 $r=[IO.Path]::GetFullPath($raw.Trim().Trim('"'))
 if(Test-Path -LiteralPath (Join-Path $r 'Bin64\StarCitizen.exe') -PathType Leaf){return $r}
 $candidates=@()
 foreach($relative in @('LIVE','PTU','StarCitizen\LIVE','StarCitizen\PTU')){
  $p=Join-Path $r $relative
  if(Test-Path -LiteralPath (Join-Path $p 'Bin64\StarCitizen.exe') -PathType Leaf){$candidates+=$p}
 }
 if($candidates.Count -eq 1){return $candidates[0]}
 if($candidates.Count -gt 1){throw 'Multiple game channels found. Select LIVE or PTU explicitly.'}
 throw 'Game executable not found. Select the LIVE or PTU folder containing Bin64\StarCitizen.exe.'
}
function Find-GameRoots {
 $found=@()
 foreach($d in (Get-PSDrive -PSProvider FileSystem)){
  foreach($rel in @('Program Files\Roberts Space Industries\StarCitizen\LIVE','Roberts Space Industries\StarCitizen\LIVE','StarCitizen\LIVE','Games\StarCitizen\LIVE','Games\Roberts Space Industries\StarCitizen\LIVE')){
   $p=Join-Path $d.Root $rel
   if(Test-Path -LiteralPath (Join-Path $p 'Bin64\StarCitizen.exe') -PathType Leaf){$found+=$p}
  }
 }
 return @($found | Select-Object -Unique)
}
function Get-FileDigest([string]$path){
 if(-not (Test-Path -LiteralPath $path -PathType Leaf)){return '(absent)'}
 return (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash
}
function Save-ApplyReceipt([string]$store,[string]$mode,[string]$preset,[string]$target,[string]$cfg,$values,[bool]$checkCfg,[string]$backup){
 $receipt=@{Mode=$mode;Preset=$preset;Time=(Get-Date -Format 'yyyy-MM-dd HH:mm:ss');Target=$target;Cfg=$cfg;Values=$values;CheckCfg=$checkCfg;CfgHash=(Get-FileDigest $cfg);Backup=$backup}
 Write-AtomicText (Join-Path $store ('last-applied-'+$mode+'.json')) ($receipt | ConvertTo-Json -Depth 6)
}
function Test-ApplyReceipt([string]$store,[string]$mode,[string]$target,[string]$cfg){
 $file=Join-Path $store ('last-applied-'+$mode+'.json')
 if(-not (Test-Path -LiteralPath $file)){throw 'No application receipt for this mode and game build. Apply a profile first.'}
 $r=Get-Content -LiteralPath $file -Raw | ConvertFrom-Json
 if($r.Target -ine $target -or $r.Cfg -ine $cfg){throw 'Receipt is for a different installation.'}
 $issues=@()
 if(-not (Test-Path -LiteralPath $target -PathType Leaf)){$issues+='Selected graphics XML is missing.'}
 else{
  $doc=Read-Profile $target
  foreach($prop in $r.Values.PSObject.Properties){
   $n=Find-Attr $doc $prop.Name
   if($null -eq $n){$issues+= "$($prop.Name): missing (expected $($prop.Value))"}
   elseif($n.GetAttribute('value') -cne [string]$prop.Value){$issues+= "$($prop.Name): expected $($prop.Value), found $($n.GetAttribute('value'))"}
  }
 }
 if($r.CheckCfg -and (Get-FileDigest $cfg) -ne $r.CfgHash){$issues+='user.cfg differs from the applied file (possibly changed by a later profile or manual edit).'}
 return [pscustomobject]@{Receipt=$r;Issues=@($issues)}
}
