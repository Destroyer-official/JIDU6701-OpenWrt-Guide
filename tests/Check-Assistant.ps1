$ErrorActionPreference='Stop'
. (Join-Path $PSScriptRoot '..\tools\Assistant.ps1') -Action Library
$script:Count=0
function Expect-Stop([scriptblock]$Case) {
    $rejected=$false
    try { & $Case } catch { $rejected=$true }
    if (!$rejected) { throw "Accepted unsafe case: $Case" }
    $script:Count++
}
$sample=[pscustomobject]@{
    board_name='jiorouter,ax6000-jidu6j01'
    rootfs_type='squashfs'
    release=[pscustomobject]@{target='mediatek/filogic';distribution='OpenWrt';version='25.12.6';revision='r33311-981c978eff'}
}
Assert-Transition $sample
$sample.release.revision='different'
Expect-Stop {Assert-Transition $sample}
$sample.release.revision='r33311-981c978eff'
$reply='{"valid":true,"allow_backup":true,"tests":{"fwtool_device_match":true,"fwtool_signature":true}}' | ConvertFrom-Json
Assert-Validation $reply
foreach ($value in @('true','false',1,$null,$false)) {
    $reply.valid=$value
    Expect-Stop {Assert-Validation $reply}
}
$reply.valid=$true
$reply.tests.fwtool_signature=$false
Expect-Stop {Assert-Validation $reply}
Expect-Stop {Assert-Validation ([pscustomobject]@{valid=$true})}
$sample.release.version='25.12.7'
Expect-Stop { Assert-Transition $sample }
$sample.release.version='25.12.8'
Expect-Stop { Assert-Transition $sample }
$sample.release.version='25.12.6'
$sample.rootfs_type='tmpfs'
Expect-Stop { Assert-Transition $sample }
$sample.rootfs_type='squashfs'
$sample.board_name='jiorouter,ax6000-jidu6101'
Expect-Stop { Assert-Transition $sample }
$sample.board_name='jiorouter,ax6000-jidu6j01'
$sample.release.target='generic'
Expect-Stop { Assert-Transition $sample }
$sample.release.target='mediatek/filogic'
$sample.release.distribution='other'
Expect-Stop { Assert-Transition $sample }
foreach ($addr in '10.1.0.1','172.16.0.1','172.31.1.1','192.168.50.1') {Assert-Address $addr}
foreach ($addr in '8.8.8.8','127.0.0.1','host','192.168.50.1 -o option','172.32.0.1','192.168.0.999','10.0.0.01') {Expect-Stop {Assert-Address $addr}}
Expect-Stop { Test-Archive ([byte[]](0,1,2)) }
Expect-Stop { Assert-Image (Join-Path $PSScriptRoot 'Check-Assistant.ps1') }
Expect-Stop { Test-StockFiles $PSScriptRoot }
Write-Host "PASS: Valid transition and addresses. $Count negative cases rejected. No network access."
