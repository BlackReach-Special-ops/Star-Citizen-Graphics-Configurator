. (Join-Path $PSScriptRoot 'Core.ps1')
$test=Join-Path ([IO.Path]::GetTempPath()) ('BR-Test-'+[guid]::NewGuid().ToString('N'))
function Check($ok,$message){if(-not $ok){throw "FAIL: $message"};Write-Host "PASS: $message"}
try{
 $root=Join-Path $test 'LIVE';$p=Join-Path $root 'USER\Client\0\Profiles\default'
 [void][IO.Directory]::CreateDirectory($p);[void][IO.Directory]::CreateDirectory((Join-Path $root 'Bin64'))
 [IO.File]::WriteAllText((Join-Path $root 'Bin64\StarCitizen.exe'),'test fixture only')
 $desktop=Get-Target $root 'Desktop';$vr=Get-Target $root 'VR';$cfg=Join-Path $root 'user.cfg'
 [IO.File]::WriteAllText($desktop,'<Attributes Version="35"><Attr name="SysSpec_ObjectDetail" value="4"/><Attr name="OtherSetting" value="9"/></Attributes>')
 [IO.File]::WriteAllText($vr,'<Attributes Version="35"><Attr name="SysSpec_ObjectDetail_VR" value="4"/><Attr name="MotionBlur_VR" value="1"/><Attr name="HmdIPDScale" value="0.7"/><Attr name="HmdDepthOfField" value="0.36"/></Attributes>')
 [IO.File]::WriteAllText($cfg,("r_ssdo = 2"+[Environment]::NewLine+"g_language = english"+[Environment]::NewLine+"server.game.telemetry.enabled = 1"))
 $store=Get-Store $root (Join-Path $test 'data')
 $doc=Read-Profile $vr;$s=Read-State $store
 $plan=@(Get-Plan $doc 'VR' 'Balanced' $s $false)
 Check ($null -eq ($plan|Where-Object Key -eq 'SysSpec_ObjectDetail_VR').Proposed) 'No unverified tier by default'
 $s.Calibration['VR/SysSpec_ObjectDetail_VR/Medium']='2'
 Save-State $store $s;$s=Read-State $store
 $plan=@(Get-Plan $doc 'VR' 'Balanced' $s $false)
 Check (($plan|Where-Object Key -eq 'SysSpec_ObjectDetail_VR').Proposed -eq '2') 'Capture persists and resolves tier'
 Set-Values $doc @{'SysSpec_ObjectDetail_VR'='2'} 'VR'
 Check ((Find-Attr $doc 'HmdIPDScale').GetAttribute('value') -eq '0.7') 'Headset calibration preserved'
 $before=[IO.File]::ReadAllText($desktop)
 $w=@{};$w[$vr]=$doc.OuterXml;$b=Commit-Changes $root $store $w
 Check ([IO.File]::ReadAllText($desktop) -ceq $before) 'Desktop unchanged by VR apply'
 Check ((Find-Attr (Read-Profile $vr) 'SysSpec_ObjectDetail_VR').GetAttribute('value') -eq '2') 'VR applied'
 Restore-SnapshotFile $b $vr
 Check ((Find-Attr (Read-Profile $vr) 'SysSpec_ObjectDetail_VR').GetAttribute('value') -eq '4') 'Snapshot restored'
 $updated=Edit-Cfg (Get-CfgText $cfg) $true '0'
 Check ($updated -match 'r_ssdo = 0' -and $updated -match 'g_language = english' -and $updated -match 'server.game.telemetry.enabled = 1') 'CFG preserves unrelated lines'
 $doc=Read-Profile $vr;Set-Values $doc @{'SysSpec_ObjectDetail_VR'=$null} 'VR'
 Check ($null -eq (Find-Attr $doc 'SysSpec_ObjectDetail_VR')) 'Reset removes managed attribute'
 Check ($null -ne (Find-Attr $doc 'HmdIPDScale')) 'Reset retains unrelated attribute'
 $w=@{};$w[$vr]=$null;$b=Commit-Changes $root $store $w
 Check (-not (Test-Path -LiteralPath $vr)) 'Full VR reset removes file'
 Restore-SnapshotFile $b $vr
 Check (Test-Path -LiteralPath $vr) 'Full VR backup recovery'

 $recommended=Get-RecommendedCfg "q_ShaderFX = 3`r`nr.graphicsRenderer = 1`r`nr_StereoDepthComposition = 1`r`nserver.game.telemetry.enabled = 1`r`nr_MotionBlur = 1" 'VR' 'Balanced' $true 'Keep'
 Check ($recommended -match 'r_MotionBlur = 0' -and $recommended -notmatch 'q_ShaderFX' -and $recommended -match 'r.graphicsRenderer = 1' -and $recommended -match 'r_StereoDepthComposition = 1' -and $recommended -match 'server.game.telemetry.enabled = 1') 'Recommended CFG removes old shader override and preserves Vulkan, stereo and telemetry'
 Check ((Get-RecommendedCfg $recommended 'VR' 'Balanced' $true 'Keep') -ceq $recommended) 'Recommended CFG is idempotent'
 $ssdoSet=Get-RecommendedCfg $recommended 'VR' 'Performance' $true '0'
 Check ((Get-RecommendedCfg $ssdoSet 'VR' 'Balanced' $true 'Keep') -match 'r_ssdo = 0') 'Keep SSDO preserves last explicit choice'
 $trial=@(Get-Plan (Read-Profile $vr) 'VR' 'Balanced' (Read-State (Join-Path $test 'empty')) $true)
 Check (($trial | Where-Object Key -eq 'SysSpec_ObjectDetail_VR').Proposed -eq '2') 'Trial profile proposes actual tier write'
 $doc=Read-Profile $vr;Set-Values $doc @{'SysSpec_ObjectDetail_VR'='2'} 'VR'
 $writes=@{};$writes[$vr]=$doc.OuterXml;$writes[$cfg]=$recommended
 $b=Commit-Changes $root $store $writes
 Check ((Get-CfgText $cfg) -ceq $recommended) 'CFG saved and read back from game root'
 Save-ApplyReceipt $store 'VR' 'Balanced' $vr $cfg @{'SysSpec_ObjectDetail_VR'='2'} $true $b
 $receipt=Test-ApplyReceipt $store 'VR' $vr $cfg
 Check ($receipt.Issues.Count -eq 0) 'Applied values and CFG digest verified'
 [IO.File]::AppendAllText($cfg,"`r`n; simulated later change")
 $receipt=Test-ApplyReceipt $store 'VR' $vr $cfg
 Check ($receipt.Issues.Count -eq 1) 'Later CFG modification detected'
 $doc=Read-Profile $vr;Set-Values $doc @{'SysSpec_ObjectDetail_VR'='4'} 'VR';Write-AtomicText $vr $doc.OuterXml
 $receipt=Test-ApplyReceipt $store 'VR' $vr $cfg
 Check ($receipt.Issues.Count -eq 2) 'Later game XML modification detected'
 $hardware=[pscustomobject]@{GPU='NVIDIA GeForce RTX 5080';CPU='AMD Ryzen 7 5800X3D';RAM=64}
 Check ((Get-Recommendation $hardware 'VR') -eq 'Balanced' -and (Get-Recommendation $hardware 'Desktop') -eq 'Balanced') '5080 and 5800X3D start with Balanced'
 Check ((Resolve-GameRoot $test) -eq $root) 'Parent installation path resolved to unique LIVE'

 Write-Host 'All Windows fixture tests passed.'
}finally{if(Test-Path -LiteralPath $test){Remove-Item -LiteralPath $test -Recurse -Force}}
