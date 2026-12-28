# BlackReach Graphics Configurator - Windows PowerShell 5.1, no admin required
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[Windows.Forms.Application]::EnableVisualStyles()
. (Join-Path $PSScriptRoot 'Core.ps1')
$base=Join-Path $env:LOCALAPPDATA 'BlackReach\GraphicsConfigurator\Data'
[void][IO.Directory]::CreateDirectory($base)
$settingsFile=Join-Path $base 'last-path.txt'
$script:root=$null;$script:store=$null;$script:stateStore=$null;$script:state=$null;$script:plan=@();$script:fingerprint=$null;$script:hardware=$null
$dark=[Drawing.Color]::FromArgb(22,27,35);$panel=[Drawing.Color]::FromArgb(32,39,49);$white=[Drawing.Color]::FromArgb(236,240,245);$muted=[Drawing.Color]::FromArgb(166,181,196);$gold=[Drawing.Color]::FromArgb(213,172,83)
$form=New-Object Windows.Forms.Form
$form.Text='BlackReach | Star Citizen Graphics Configurator 0.2.0'
$form.Size=New-Object Drawing.Size(1240,900);$form.MinimumSize=New-Object Drawing.Size(1220,770)
$form.StartPosition='CenterScreen';$form.BackColor=$dark;$form.ForeColor=$white;$form.Font=New-Object Drawing.Font('Segoe UI',10)
function Label($text,$x,$y,$w,$h=24){$c=New-Object Windows.Forms.Label;$c.Text=$text;$c.Location=New-Object Drawing.Point($x,$y);$c.Size=New-Object Drawing.Size($w,$h);$c.ForeColor=$white;return $c}
function Button($text,$x,$y,$w,$h=32){$c=New-Object Windows.Forms.Button;$c.Text=$text;$c.Location=New-Object Drawing.Point($x,$y);$c.Size=New-Object Drawing.Size($w,$h);$c.FlatStyle='Flat';$c.BackColor=$panel;$c.ForeColor=$white;$c.FlatAppearance.BorderColor=[Drawing.Color]::FromArgb(78,94,112);return $c}
function Combo($items,$x,$y,$w){$c=New-Object Windows.Forms.ComboBox;$c.Location=New-Object Drawing.Point($x,$y);$c.Width=$w;$c.DropDownStyle='DropDownList';[void]$c.Items.AddRange([object[]]$items);$c.SelectedIndex=0;return $c}
function Check($text,$x,$y,$w){$c=New-Object Windows.Forms.CheckBox;$c.Text=$text;$c.Location=New-Object Drawing.Point($x,$y);$c.Size=New-Object Drawing.Size($w,24);$c.ForeColor=$white;return $c}
function Tell([string]$s){$status.Text=$s}
function Confirm([string]$s){return [Windows.Forms.MessageBox]::Show($form,$s,'BlackReach - confirm','YesNo','Warning') -eq 'Yes'}
function Fail($e){[void][Windows.Forms.MessageBox]::Show($form,[string]$e,'BlackReach','OK','Error')}
function Invoke-UiAction($action){try{& $action}catch{Fail $_.Exception.Message;Tell ('Not completed: '+$_.Exception.Message)}}
$head=New-Object Windows.Forms.Panel;$head.Dock='Top';$head.Height=260;$head.BackColor=$dark
$title=Label 'BLACKREACH   /   GRAPHICS CONFIGURATOR' 14 10 850 30;$title.Font=New-Object Drawing.Font('Segoe UI Semibold',16);$title.ForeColor=$gold
$sub=Label 'Scanning GPU / CPU / RAM...' 15 44 1180;$sub.ForeColor=$muted
$path=New-Object Windows.Forms.TextBox;$path.Location=New-Object Drawing.Point(15,77);$path.Width=780
$path.Anchor='Top, Left'
$browse=Button 'Browse...' 804 73 92;$browse.Anchor='Top, Left'
$load=Button 'Load / refresh' 904 73 120;$load.Anchor='Top, Left'
$mode=Combo @('VR','Desktop') 15 120 140
$preset=Combo @('Balanced','Quality','Performance') 165 120 155
$experimental=Check 'Use candidate tier codes (not LIVE-verified)' 332 119 370
$experimental.Checked=$true
$writeCfg=Check 'Apply recommended user.cfg (global)' 15 156 365
$writeCfg.Checked=$true
$suspend=Check 'Remove old shader/tier overrides (global)' 15 184 390
$suspend.Checked=$true
$ssdoLabel=Label 'SSDO (global)' 396 159 115
$ssdo=Combo @('Keep','0 - Off','2 - Optimized') 510 155 170
$fg=Label '' 710 118 490 100;$fg.ForeColor=$muted;$fg.Font=New-Object Drawing.Font('Segoe UI',9)
$recommend=Button 'Use recommended' 1028 73 170
$destination=Label 'Target: choose your LIVE or PTU installation.' 15 216 1180 38
$destination.ForeColor=$gold
$head.Controls.AddRange(@($title,$sub,$path,$browse,$load,$recommend,$mode,$preset,$experimental,$writeCfg,$suspend,$ssdoLabel,$ssdo,$fg,$destination))
$bottom=New-Object Windows.Forms.Panel;$bottom.Dock='Bottom';$bottom.Height=190;$bottom.BackColor=$dark
$apply=Button 'Apply VR Balanced' 14 8 250 34;$apply.BackColor=$gold;$apply.ForeColor=$dark
$capture=Button 'Save current as preset' 272 8 180 34
$forget=Button 'Use built-in preset' 460 8 165 34
$tier=Combo @('Low','Medium','High','Very High') 633 13 128
$calibrate=Button 'Capture selected tier' 769 8 175 34
$original=Button 'Restore original graphics' 14 53 205 34
$remove=Button 'Clear graphics overrides' 228 53 205 34
$restoreCfg=Button 'Restore original user.cfg' 442 53 210 34
$resetVR=Button 'Full VR defaults' 660 53 155 34
$backups=Button 'Open backups' 824 53 132 34
$restoreFull=Button 'Restore snapshot' 964 53 145 34
$verify=Button 'Verify last apply' 14 99 180 32
$openTarget=Button 'Open game folder' 202 99 180 32
$previewCfg=Button 'Preview user.cfg changes' 390 99 220 32
$status=Label 'Choose your installation. The game must be closed.' 14 138 1180 45;$status.Anchor='Top, Left, Right';$status.ForeColor=$muted
$bottom.Controls.AddRange(@($apply,$capture,$forget,$tier,$calibrate,$original,$remove,$restoreCfg,$resetVR,$backups,$restoreFull,$verify,$openTarget,$previewCfg,$status))
$grid=New-Object Windows.Forms.DataGridView;$grid.Dock='Fill';$grid.BackgroundColor=$panel;$grid.BorderStyle='None';$grid.ReadOnly=$true;$grid.AllowUserToAddRows=$false;$grid.AllowUserToDeleteRows=$false;$grid.MultiSelect=$false;$grid.SelectionMode='FullRowSelect';$grid.RowHeadersVisible=$false;$grid.AutoSizeColumnsMode='Fill';$grid.EnableHeadersVisualStyles=$false
$grid.ColumnHeadersDefaultCellStyle.BackColor=$dark;$grid.ColumnHeadersDefaultCellStyle.ForeColor=$white;$grid.DefaultCellStyle.BackColor=$panel;$grid.DefaultCellStyle.ForeColor=$white;$grid.DefaultCellStyle.SelectionBackColor=[Drawing.Color]::FromArgb(53,83,108);$grid.DefaultCellStyle.SelectionForeColor=$white;$grid.RowTemplate.Height=27
foreach($col in @(@('Label','Graphics option',25),@('Current','Current raw',12),@('Target','Target',16),@('Proposed','Proposed raw',14),@('Evidence','Evidence / status',33))){$i=$grid.Columns.Add($col[0],$col[1]);$grid.Columns[$i].FillWeight=$col[2];$grid.Columns[$i].SortMode='NotSortable'}
$form.Controls.Add($grid);$form.Controls.Add($bottom);$form.Controls.Add($head)
function Update-FG{
 if($mode.Text -eq 'VR'){$fg.Text= if($preset.Text -eq 'Quality'){'VR: NVIDIA Smooth Motion OFF. VectorXR FG optional. Pimax smoothing OFF when using VectorXR FG.'}else{'VR: NVIDIA Smooth Motion OFF. VectorXR FG ON if beneficial. Pimax smoothing OFF. Dream Air: 90 Hz / 0.60 scale starting point (manual).'}}
 else{$fg.Text=if($preset.Text -eq 'Quality'){'2D: NVIDIA Smooth Motion optional. Check HDR and latency. VectorXR FG not used in desktop.'}else{'2D: NVIDIA Smooth Motion ON (proposed). Check HDR and latency. Confirm in NVIDIA App.'}}
}
function Refresh-Grid{
 Update-FG
 $apply.Text='Apply '+$mode.Text+' '+$preset.Text
 if(-not $script:root){$apply.Enabled=$false;return}
 $apply.Enabled=$false
 if($path.Text -ine $script:root){Tell 'Path changed. Click Load / refresh before applying.';return}
 $target=Get-Target $script:root $mode.Text
 $destination.Text='XML: '+$target+"`r`n"+'CFG: '+(Join-Path $script:root 'user.cfg')+' (both modes)'

 $doc=Read-Profile (Get-Target $script:root $mode.Text)
 $apply.Enabled=$true
 $script:plan=@(Get-Plan $doc $mode.Text $preset.Text $script:state $experimental.Checked)
 $grid.Rows.Clear()
 foreach($r in $script:plan){$i=$grid.Rows.Add($r.Label,$r.Current,$r.Target,$r.Proposed,$r.Evidence);$grid.Rows[$i].Tag=$r.Key;if($r.Evidence -like 'UNVERIFIED*'){$grid.Rows[$i].DefaultCellStyle.ForeColor=$gold}}
 $n=@($script:plan | Where-Object {$null -ne $_.Proposed -and $_.Proposed -ne $_.Current}).Count
 $cfgPath=Join-Path $script:root 'user.cfg'
 $oldCfg=Get-CfgText $cfgPath;$newCfg=Get-ProposedCfg $oldCfg
 $cfgStatus=if($writeCfg.Checked){if($oldCfg -cne $newCfg){'user.cfg will be updated'}else{'user.cfg already matches'}}else{'user.cfg will not be changed'}
 $skipped=@($script:plan | Where-Object {$null -eq $_.Proposed}).Count
 Tell "$n XML changes | $skipped skipped/kept | $cfgStatus. Recommended: $(Get-Recommendation $script:hardware $mode.Text). Gold rows are trial codes."

}
function Load-Root{
 Assert-Closed
 $r=Resolve-GameRoot $path.Text;Assert-Root $r;$path.Text=$r
 $script:root=$r;$script:store=Get-Store $r $base
 $exe=Get-Item -LiteralPath (Join-Path $r 'Bin64\StarCitizen.exe')
 $fingerprint=$exe.LastWriteTimeUtc.Ticks.ToString()+'-'+$exe.Length
 $script:fingerprint=$fingerprint
 $script:stateStore=Join-Path $script:store ('build-'+$fingerprint)
 [void][IO.Directory]::CreateDirectory($script:stateStore)
 $script:state=Read-State $script:stateStore
 [IO.File]::WriteAllText($settingsFile,$r)
 Refresh-Grid
 $sub.Text=Get-HardwareCaption

}
function Ready{
 if(-not $script:root){throw 'Load the game installation first.'};Assert-Closed;Assert-Root $script:root
 if((Resolve-GameRoot $path.Text) -ine $script:root){throw 'The path has changed. Click Load / refresh before applying.'}
 $exe=Get-Item -LiteralPath (Join-Path $script:root 'Bin64\StarCitizen.exe')
 if(($exe.LastWriteTimeUtc.Ticks.ToString()+'-'+$exe.Length) -ne $script:fingerprint){throw 'Game executable changed. Reload installation to use a fresh calibration namespace.'}
}
function Current-Doc {Ready;return ,(Read-Profile (Get-Target $script:root $mode.Text))}
function Get-HardwareCaption {
 $h=$script:hardware
 return "$($h.GPU) | $($h.CPU) | RAM $($h.RAM) GB"
}
function Get-ProposedCfg([string]$old) {
 if(-not $writeCfg.Checked){return $old}
 return (Get-RecommendedCfg $old $mode.Text $preset.Text $suspend.Checked ($ssdo.Text.Split(' ')[0]))
}
function Select-Recommended {
 $preset.SelectedItem=Get-Recommendation $script:hardware $mode.Text
 $experimental.Checked=$true;$writeCfg.Checked=$true;$suspend.Checked=$true;$ssdo.SelectedIndex=0
 Refresh-Grid
 $runtime=if($script:hardware.Runtime -match 'pimax|piopenxr'){'Pimax OpenXR registry runtime found'}else{'OpenXR runtime not confirmed as Pimax'}
 if($script:root){Tell ($status.Text+" "+$runtime+".")}else{Tell ("Choose the actual LIVE folder. Recommended "+$mode.Text+" "+$preset.Text+" (not benchmarked). "+$runtime+".")}
}
function Review-Cfg([string]$old,[string]$new){
 if($old -ceq $new){return ''}
 $oldLines=@($old -split '\r?\n' | Where-Object {$_ -match '^\s*[\w.]+\s*='})
 $newLines=@($new -split '\r?\n' | Where-Object {$_ -match '^\s*[\w.]+\s*='})
 $removed=@($oldLines | Where-Object {$_ -cnotin $newLines})
 $added=@($newLines | Where-Object {$_ -cnotin $oldLines})
 # Only managed graphics lines can differ; avoid displaying any other keys or secrets.
 return ("`r`n`r`nGlobal user.cfg changes (also affect other mode):`r`nRemoved: "+($removed -join '; ')+"`r`nAdded: "+($added -join '; '))
}
$browse.Add_Click({$d=New-Object Windows.Forms.FolderBrowserDialog;$d.Description='Select StarCitizen\LIVE or PTU';if($d.ShowDialog() -eq 'OK'){$path.Text=$d.SelectedPath;Invoke-UiAction {Load-Root}}})
$load.Add_Click({Invoke-UiAction {Load-Root}})
$mode.Add_SelectedIndexChanged({Invoke-UiAction {$preset.SelectedItem=Get-Recommendation $script:hardware $mode.Text;Refresh-Grid}})
$preset.Add_SelectedIndexChanged({Invoke-UiAction {Refresh-Grid}})
$experimental.Add_CheckedChanged({Invoke-UiAction {Refresh-Grid}})
$writeCfg.Add_CheckedChanged({Invoke-UiAction {Refresh-Grid}})
$suspend.Add_CheckedChanged({Invoke-UiAction {Refresh-Grid}})
$ssdo.Add_SelectedIndexChanged({Invoke-UiAction {Refresh-Grid}})
$recommend.Add_Click({Invoke-UiAction {$script:hardware=Get-Hardware;$sub.Text=Get-HardwareCaption;Select-Recommended}})
$path.Add_TextChanged({if($script:root -and $path.Text -ine $script:root){$apply.Enabled=$false;Tell 'Path changed. Click Load / refresh before applying.'}})
$openTarget.Add_Click({Invoke-UiAction {Ready;Start-Process explorer.exe -ArgumentList ('"'+$script:root+'"')}})
$previewCfg.Add_Click({Invoke-UiAction {Ready;$old=Get-CfgText (Join-Path $script:root 'user.cfg');$new=Get-ProposedCfg $old
 $review=Review-Cfg $old $new
 if(-not $review){$review='No assignment changes. '+$(if($writeCfg.Checked){'The profile marker may be updated.'}else{'CFG writes disabled.'})}
 [void][Windows.Forms.MessageBox]::Show($form,((Join-Path $script:root 'user.cfg')+$review),'Global user.cfg preview','OK','Information')
}})
$verify.Add_Click({Invoke-UiAction {
 Ready;$target=Get-Target $script:root $mode.Text;$cfg=Join-Path $script:root 'user.cfg'
 $v=Test-ApplyReceipt $script:stateStore $mode.Text $target $cfg
 if($v.Issues.Count){$message="Settings differ from last applied $($v.Receipt.Preset):`r`n"+($v.Issues -join "`r`n");Tell 'Settings changed since apply. Review verification details.'}
 else{$message="All recorded XML values and selected CFG hash still match $($v.Receipt.Preset).`r`nThis confirms files only, not engine acceptance.";Tell 'Verification passed: applied values still on disk.'}
 [void][Windows.Forms.MessageBox]::Show($form,$message,'Last apply verification','OK','Information')
}})

$capture.Add_Click({Invoke-UiAction {
 $doc=Current-Doc;$values=Get-Values $doc $mode.Text
 if(Confirm "Save the current $($mode.Text) graphics values as $($preset.Text)? This replaces that saved preset for this game executable build."){$script:state.Saved["$($mode.Text)/$($preset.Text)"]=$values;Save-State $script:stateStore $script:state;Refresh-Grid;Tell 'Preset captured from actual game file.'}
}})
$forget.Add_Click({Invoke-UiAction {Ready;$script:state.Saved.Remove("$($mode.Text)/$($preset.Text)");Save-State $script:stateStore $script:state;Refresh-Grid}})
$calibrate.Add_Click({Invoke-UiAction {
 $doc=Current-Doc
 if($grid.SelectedRows.Count -ne 1){throw 'Select one graphics row.'}
 $key=[string]$grid.SelectedRows[0].Tag
 if($key -notlike 'SysSpec_*'){throw 'Tier capture is for graphics quality rows only.'}
 $n=Find-Attr $doc $key;if($null -eq $n){throw 'Attribute missing.'}
 $v=$n.GetAttribute('value')
 if(Confirm "Confirm that $($grid.SelectedRows[0].Cells[0].Value) is actually set to $($tier.Text) in your current game menu. Capture raw value $v?"){$script:state.Calibration["$($mode.Text)/$key/$($tier.Text)"]=$v;Save-State $script:stateStore $script:state;Refresh-Grid}
}})
$apply.Add_Click({Invoke-UiAction {
 $doc=Current-Doc;$target=Get-Target $script:root $mode.Text
 $plan=@(Get-Plan $doc $mode.Text $preset.Text $script:state $experimental.Checked)
 $vals=@{};$expected=@{};$desc=@()
 foreach($r in $plan){
  if($null -ne $r.Proposed){
   $expected[$r.Key]=$r.Proposed
   if($r.Proposed -ne $r.Current){$vals[$r.Key]=$r.Proposed;$desc+= "$($r.Label): $($r.Current) -> $($r.Proposed) [$($r.Evidence)]"}
  }
 }
 $cfgPath=Join-Path $script:root 'user.cfg';$old=Get-CfgText $cfgPath;$new=Get-ProposedCfg $old
 $writes=@{}
 if($vals.Count){Set-Values $doc $vals $mode.Text;$writes[$target]=$doc.OuterXml}
 if($writeCfg.Checked -and ($old -cne $new -or -not (Test-Path -LiteralPath $cfgPath))){$writes[$cfgPath]=$new}
 $uncertain=@($plan | Where-Object {$_.Evidence -like 'UNVERIFIED*' -and $null -ne $_.Proposed -and $_.Proposed -ne $_.Current}).Count
 $review=($desc -join "`r`n")+(Review-Cfg $old $new)
 $notice="Apply $($mode.Text) $($preset.Text)?`r`nXML: $target`r`nCFG: $cfgPath (global)`r`n$($vals.Count) XML changes; $uncertain trial tier codes. Trial codes are not verified against LIVE menu labels. Check the in-game graphics menu after launch.`r`n"
 if(-not $writes.Count){$notice+="No file changes needed; record and verify the current matching settings?`r`n"}
 if(-not (Confirm ($notice+"`r`n"+$review+"`r`n`r`n"+$fg.Text+"`r`nDriver/VectorXR settings are manual."))){return}
 $backup='No changes needed'
 if($writes.Count){$backup=Commit-Changes $script:root $script:store $writes}
 try{
  Save-ApplyReceipt $script:stateStore $mode.Text $preset.Text $target $cfgPath $expected $writeCfg.Checked $backup
  $verified=Test-ApplyReceipt $script:stateStore $mode.Text $target $cfgPath
  if($verified.Issues.Count){throw ($verified.Issues -join '; ')}
 }catch{Tell "File operation completed but receipt verification failed. Backup: $backup";throw}
 Refresh-Grid
 $changed=if($writes.ContainsKey($cfgPath)){'user.cfg written'}elseif($writeCfg.Checked){'user.cfg already matched'}else{'user.cfg left untouched'}
 $summary="Verified on disk: $($vals.Count) XML changes; $changed.`r`n$target`r`n$cfgPath`r`nBackup: $backup`r`n`r`nLaunch through the RSI Launcher, enter $($mode.Text) (immersive VR, not Theater, for VR), then check the graphics menu. After quitting, click Verify last apply to detect game overwrites."
 Tell "Verified on disk: $($vals.Count) XML changes; $changed. Backup: $backup"
 [void][Windows.Forms.MessageBox]::Show($form,$summary,'Profile applied - verified on disk','OK','Information')
}})
$original.Add_Click({Invoke-UiAction {
 $doc=Current-Doc;$target=Get-Target $script:root $mode.Text;$orig=Join-Path (Join-Path $script:store 'original') ([IO.Path]::GetFileName($target))
 if(-not (Test-Path -LiteralPath $orig)){throw 'Original backup not available for this mode. Apply or reset once to create it.'}
 $source=Read-Profile $orig;$saved=Get-Values $source $mode.Text;$vals=@{}
 foreach($s in $script:Settings){$k=Get-Key $s $mode.Text;if($k){$vals[$k]=if($saved.ContainsKey($k)){$saved[$k]}else{$null}}}
 if(Confirm "Restore the original managed graphics values for $($mode.Text)? Current unrelated settings remain intact. Global user.cfg is restored separately."){Set-Values $doc $vals $mode.Text;$w=@{};$w[$target]=$doc.OuterXml;$b=Commit-Changes $script:root $script:store $w;Refresh-Grid;Tell "Original graphics restored. Backup: $b"}
}})
$remove.Add_Click({Invoke-UiAction {
 $doc=Current-Doc;$target=Get-Target $script:root $mode.Text;$vals=@{}
 foreach($s in $script:Settings){$k=Get-Key $s $mode.Text;if($k){$vals[$k]=$null}}
 if(-not (Confirm "Remove managed graphics attributes for $($mode.Text) only? The game may regenerate or inherit settings on launch. This is NOT a verified exact factory preset. HMD depth-of-field is reset; other HMD and control values are preserved. The global CFG is unchanged.")){return}
 Set-Values $doc $vals $mode.Text;$w=@{};$w[$target]=$doc.OuterXml;$b=Commit-Changes $script:root $script:store $w;Refresh-Grid;Tell "Managed overrides cleared. Verify or choose the game's default preset next launch. Backup: $b"
}})
$restoreCfg.Add_Click({Invoke-UiAction {
 Ready;$p=Join-Path $script:root 'user.cfg';$dir=Join-Path $script:store 'original'
 if(-not (Test-Path -LiteralPath $dir)){throw 'No original backup yet.'}
 if(Confirm 'Restore the entire original user.cfg (or remove it if originally absent)? This affects both modes and replaces edits made since the first backup.'){
  $b=New-Snapshot $script:store @($p) 'backup'
  try{Restore-SnapshotFile $dir $p}catch{Restore-SnapshotFile $b $p;throw}
  Tell "Original user.cfg restored. Backup: $b"
 }
}})
$resetVR.Add_Click({Invoke-UiAction {
 Ready;$p=Get-Target $script:root 'VR'
 if(-not (Test-Path -LiteralPath $p)){throw 'VR profile is already absent.'}
 if(Confirm 'Full VR defaults: remove attributesVR.xml so Star Citizen recreates it from defaults/desktop settings. This also resets your HMD calibration, visor, cursor, UI and zoom preferences. The desktop and controls files stay untouched. A complete backup will be made.'){
  $w=@{};$w[$p]=$null;$b=Commit-Changes $script:root $script:store $w;Tell "VR file backed up and removed. Relaunch in VR. Backup: $b";$grid.Rows.Clear()
 }
}})
$backups.Add_Click({Invoke-UiAction {Ready;Start-Process explorer.exe -ArgumentList ('"'+$script:store+'"')}})
$restoreFull.Add_Click({Invoke-UiAction {
 Ready
 $d=New-Object Windows.Forms.FolderBrowserDialog
 $d.Description='Choose original or backup folder within this installation store'
 $d.SelectedPath=$script:store
 if($d.ShowDialog() -ne 'OK'){return}
 $dir=[IO.Path]::GetFullPath($d.SelectedPath)
 if([IO.Path]::GetDirectoryName($dir.TrimEnd('\')) -ine $script:store.TrimEnd('\')){throw 'Choose a direct backup subfolder of the current installation store.'}
 if((Split-Path $dir -Leaf) -notmatch '^(original|backup-|initial-)'){throw 'Not a recognised backup folder.'}
 $target=Get-Target $script:root $mode.Text
 if(Confirm "Restore the ENTIRE selected $($mode.Text) XML from this snapshot, including HMD or other profile preferences? Any current changes will first be backed up. user.cfg remains unchanged."){
  $b=New-Snapshot $script:store @($target) 'backup'
  try{Restore-SnapshotFile $dir $target}catch{Restore-SnapshotFile $b $target;throw}
  if(Test-Path -LiteralPath $target){Refresh-Grid}else{$grid.Rows.Clear()}
  Tell "Full profile restored. Previous state backed up: $b"
 }
}})
$script:hardware=Get-Hardware
$sub.Text=Get-HardwareCaption
$apply.Enabled=$false
Update-FG
if(Test-Path -LiteralPath $settingsFile){$path.Text=[IO.File]::ReadAllText($settingsFile)}
else{
 $found=@(Find-GameRoots)
 if($found.Count -eq 1){$path.Text=$found[0]}
 else{$path.Text='C:\Program Files\Roberts Space Industries\StarCitizen\LIVE';if($found.Count -gt 1){$path.Text='';Tell 'Multiple LIVE folders found. Browse to the one you actually launch.'}}
}
$form.Add_Shown({
 Write-Host 'Graphics Configurator window opened.'
 Invoke-UiAction {
  if(-not [string]::IsNullOrWhiteSpace($path.Text) -and (Test-Path -LiteralPath (Join-Path $path.Text 'Bin64\StarCitizen.exe'))){Load-Root}
  Select-Recommended
 }
})
[void]$form.ShowDialog()
