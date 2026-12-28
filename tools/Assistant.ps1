# JIDU6701 offline assistant. No administrator privileges required.
[CmdletBinding()]
param(
    [ValidateSet('Menu','Build','Verify','Check','Backup','Preflight','RestoreFile','Library','AuditStock','Hardware','Network')]
    [string]$Action='Menu',
    [string]$Router,
    [string]$IdentityFile,
    [string]$KnownHostsFile,
    [string]$BackupFile,
    [string]$StockFolder,
    [ValidateSet('hotspot','gateway','bridge')]
    [string]$Layout
)
Set-StrictMode -Version Latest
$ErrorActionPreference='Stop'
$Root=Split-Path $PSScriptRoot -Parent
$ImageName='openwrt-25.12.7-mediatek-filogic-jiorouter_ax6000-jidu6j01-squashfs-sysupgrade.bin'
$Expected='c2792d7071bfc94512d43771676e73b42f4522c6a03de70ed05c8db44e288ddb'
$Image=Join-Path $Root "firmware\$ImageName"
$Source="https://downloads.openwrt.org/releases/25.12.7/targets/mediatek/filogic/$ImageName"
$Private=Join-Path $env:LOCALAPPDATA 'JIDU6701\Private'
$SSH=Join-Path $env:SystemRoot 'System32\OpenSSH\ssh.exe'
$Tar=Join-Path $env:SystemRoot 'System32\tar.exe'
Add-Type -AssemblyName System.Security

function Assert-Image([string]$Path) {
    if (!(Test-Path -LiteralPath $Path -PathType Leaf)) {throw 'Image missing. Use Build once online or copy the verified image into firmware.'}
    if ((Get-Item -LiteralPath $Path).Length -ne 10096930) {throw 'Incorrect image length.'}
    if ((Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash -ne $Expected) {throw 'SHA-256 mismatch. Discard this file.'}
    Write-Host 'Verified 25.12.7 JIDU6J01 sysupgrade size and SHA-256.' -ForegroundColor Green
}
function New-OfflineKit {
    if (!(Test-Path -LiteralPath $Image)) {
        Write-Host 'Downloading one pinned OpenWrt file from downloads.openwrt.org...'
        [Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12
        [void][IO.Directory]::CreateDirectory((Split-Path $Image -Parent))
        $part=$Image+'.'+[guid]::NewGuid().ToString('N')+'.part'
        try {
            Invoke-WebRequest -Uri $Source -OutFile $part -UseBasicParsing -MaximumRedirection 0 -TimeoutSec 180
            Assert-Image $part
            [IO.File]::Move($part,$Image)
        } finally {if(Test-Path -LiteralPath $part){Remove-Item -LiteralPath $part}}
    }
    Assert-Image $Image
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $out=Join-Path $Root ('JIDU6701-offline-25.12.7-'+[guid]::NewGuid().ToString('N').Substring(0,8)+'.zip')
    $zip=[IO.Compression.ZipFile]::Open($out,'Create')
    try {
        $entries=Get-Content -LiteralPath (Join-Path $Root 'KIT.txt')
        foreach ($entry in $entries) {
            if ($entry -cnotmatch '^(KIT\.txt|START\.cmd|README\.md|GUIDE\.html|(?:docs|tools|tests)/[A-Za-z0-9_-]+\.(?:md|js|css|ps1|py|sh))$') {throw 'Invalid public file list.'}
        }
        foreach ($file in @($entries)+"firmware/$ImageName") {
            [void][IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip,(Join-Path $Root $file),$file)
        }
    } finally {$zip.Dispose()}
    Write-Host "Personal offline ZIP ready: $out"
}
function Test-StockFiles([string]$Folder) {
    if (!$Folder) {$Folder=(Read-Host 'Path to the folder with your eight existing .bin dumps').Trim('"')}
    if (!(Test-Path -LiteralPath $Folder -PathType Container)) {throw 'Folder missing.'}
    $sizes=[ordered]@{
        'mtd1_BL2.bin'=1048576
        'mtd2_u-boot-env.bin'=524288
        'mtd3_Factory.bin'=2097152
        'mtd4_FIP.bin'=2097152
        'mtd5_ubi.bin'=146800640
        'mtd6_ubi2.bin'=94371840
        'mtd7_MFG.bin'=2097152
        'mtd8_Jio-Reserved.bin'=2097152
    }
    $rows=foreach ($name in $sizes.Keys) {
        $file=Join-Path $Folder $name
        if (!(Test-Path -LiteralPath $file -PathType Leaf)) {throw "Missing: $name. Do not substitute another unit's file."}
        if ((Get-Item -LiteralPath $file).Length -ne $sizes[$name]) {throw "Unexpected size: $name"}
        ((Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash.ToLowerInvariant()+'  '+$name)
    }
    [void][IO.Directory]::CreateDirectory($Private)
    $manifest=Join-Path $Private ('stock-'+[guid]::NewGuid().ToString('N')+'.sha256')
    [IO.File]::WriteAllLines($manifest,[string[]]$rows)
    Write-Host "Eight expected sizes. New private checksum baseline: $manifest"
    Write-Host 'File lengths alone cannot establish authenticity, completeness or restorability.'
}
function Assert-Address([string]$Value) {
    if ($Value -notmatch '^(10\.|192\.168\.|172\.(1[6-9]|2[0-9]|3[01])\.)' -or $Value -notmatch '^\d{1,3}(\.\d{1,3}){3}$' -or ([ipaddress]$Value).ToString() -cne $Value) {throw 'Use the numeric private IPv4 address of your own router.'}
}
function Connect-Local {
    if (!(Test-Path $SSH)) {throw 'Windows OpenSSH client unavailable. Use the manual LuCI guide.'}
    if (!$Router) {$script:Router=Read-Host 'Your OpenWrt LAN gateway IPv4 (see ipconfig)'}
    Assert-Address $Router
    $script:Options=@('-o','ConnectTimeout=8','-o','StrictHostKeyChecking=ask','-o','NumberOfPasswordPrompts=1')
    if ($IdentityFile) {$script:Options+=@('-o','IdentitiesOnly=yes','-i',(Resolve-Path -LiteralPath $IdentityFile).Path)}
    if ($KnownHostsFile) {$script:Options+=@('-o',('UserKnownHostsFile='+(Resolve-Path -LiteralPath $KnownHostsFile).Path.Replace('\','/')))}
    Write-Host 'Only sign into your own OpenWrt router. Verify any new SSH fingerprint independently. Stop on a changed host key.'
}
function Invoke-Router([string]$Command) {
    $result=& $SSH @Options "root@$Router" $Command
    if ($LASTEXITCODE -ne 0) {throw 'SSH command failed. Check the LAN address and login. No automatic retry.'}
    return ($result -join [Environment]::NewLine)
}
function Show-Hardware {
    $probe=Join-Path $PSScriptRoot 'hardware.sh'
    if (!(Test-Path -LiteralPath $probe -PathType Leaf)) {throw 'Missing tools/hardware.sh. Extract the full kit.'}
    $lines=@(Get-Content -LiteralPath $probe -Encoding ASCII | & $SSH @Options "root@$Router" "tr -d '\015' | sh -s")
    if ($LASTEXITCODE -ne 0 -or !$lines.Count -or $lines[-1] -ne 'END OF HARDWARE SNAPSHOT') {
        throw 'Hardware check stopped. Check the JIDU6J01 board, SSH connection and OpenWrt tools. No report saved.'
    }
    [void][IO.Directory]::CreateDirectory($Private)
    $path=Join-Path $Private ("hardware-$(Get-Date -Format yyyyMMdd-HHmmss)-$([guid]::NewGuid().ToString('N').Substring(0,6)).txt")
    $lines | Set-Content -LiteralPath $path -Encoding UTF8
    $lines | ForEach-Object {Write-Host $_}
    Write-Host "Local hardware report: $path" -ForegroundColor Cyan
}
function Show-Network {
    if (!$Layout) {
        switch (Read-Host '1 Phone hotspot   2 Ethernet gateway   3 Bridged AP or switch') {
            '1' {$script:Layout='hotspot'}
            '2' {$script:Layout='gateway'}
            '3' {$script:Layout='bridge'}
            default {throw 'Select one of the three layouts.'}
        }
    }
    $mode=$Layout.ToLowerInvariant()
    if ($mode -cnotin @('hotspot','gateway','bridge')) {throw 'Unknown layout.'}
    $probe=Join-Path $PSScriptRoot 'network.sh'
    if (!(Test-Path -LiteralPath $probe -PathType Leaf)) {throw 'Extract the entire kit first.'}
    $lines=@(Get-Content -LiteralPath $probe -Encoding ASCII | & $SSH @Options "root@$Router" "tr -d '\015' | sh -s -- $mode")
    $code=$LASTEXITCODE
    if ($code -notin @(0,3) -or !$lines.Count -or $lines[-1] -ne 'END OF NETWORK SNAPSHOT') {
        throw 'Network check incomplete. Verify SSH access, board and OpenWrt tools.'
    }
    [void][IO.Directory]::CreateDirectory($Private)
    $path=Join-Path $Private ("network-$(Get-Date -Format yyyyMMdd-HHmmss)-$([guid]::NewGuid().ToString('N').Substring(0,6)).txt")
    $lines | Set-Content -LiteralPath $path -Encoding UTF8
    $lines | ForEach-Object {Write-Host $_}
    Write-Host "Local network report: $path" -ForegroundColor Cyan
    if ($code -eq 3) {exit 3}
}
function Assert-Board($Board) {
    if ($Board.board_name -cne 'jiorouter,ax6000-jidu6j01' -or $Board.release.target -cne 'mediatek/filogic' -or $Board.release.distribution -cne 'OpenWrt') {throw 'Unexpected board, distribution or target. Stop.'}
}
function Get-Board {
    $board=Invoke-Router 'ubus call system board' | ConvertFrom-Json
    Assert-Board $board
    Write-Host "JIDU6J01 | OpenWrt $($board.release.version) | Linux $($board.kernel)"
    if ($board.release.version -eq '25.12.7') {Write-Host 'Already at the bundled version. No upgrade needed.'}
    return $board
}
function Test-Archive([byte[]]$Bytes) {
    if ($Bytes.Length -lt 100 -or $Bytes[0] -ne 31 -or $Bytes[1] -ne 139) {throw 'Invalid gzip header.'}
    $proc=New-Object Diagnostics.Process
    $proc.StartInfo.FileName=$Tar
    $proc.StartInfo.Arguments='-tzf -'
    $proc.StartInfo.UseShellExecute=$false
    $proc.StartInfo.RedirectStandardInput=$true
    $proc.StartInfo.RedirectStandardOutput=$true
    [void]$proc.Start()
    $list=$proc.StandardOutput.ReadToEndAsync()
    $proc.StandardInput.BaseStream.Write($Bytes,0,$Bytes.Length)
    $proc.StandardInput.Close()
    $proc.WaitForExit()
    if ($proc.ExitCode -ne 0) {throw 'Archive listing failed.'}
    $names=$list.Result.Split([char]10) | ForEach-Object {$_.Trim() -replace '^\./',''}
    foreach($file in @('etc/config/network','etc/config/wireless','etc/config/firewall','etc/config/dhcp','etc/shadow')) {
        if($names -cnotcontains $file) {throw "Expected setting missing: $file"}
    }
}
function Read-Private([string]$Path) {
    $data=[Security.Cryptography.ProtectedData]::Unprotect([IO.File]::ReadAllBytes($Path),$null,[Security.Cryptography.DataProtectionScope]::CurrentUser)
    Test-Archive $data
    return ,$data
}
function Save-Private {
    if (!(Test-Path $Tar)) {throw 'Windows tar unavailable. Use the LuCI manual backup section.'}
    [void][IO.Directory]::CreateDirectory($Private)
    $id=[guid]::NewGuid().ToString('N')
    $dest=Join-Path $Private ("settings-$(Get-Date -Format yyyyMMdd-HHmmss)-$id.dpapi")
    # The normal SSH client handles passwords via the console. No password in arguments.
    $proc=New-Object Diagnostics.Process
    $proc.StartInfo.FileName=$SSH
    $parts=@($Options)+@("root@$Router",'sysupgrade -b -')
    $proc.StartInfo.Arguments=($parts | ForEach-Object {'"'+$_+'"'}) -join ' '
    $proc.StartInfo.UseShellExecute=$false
    $proc.StartInfo.RedirectStandardOutput=$true
    $stream=New-Object IO.MemoryStream
    [void]$proc.Start()
    $proc.StandardOutput.BaseStream.CopyTo($stream)
    $proc.WaitForExit()
    if ($proc.ExitCode -ne 0) {throw 'Backup failed. Stop.'}
    $raw=$stream.ToArray()
    $stream.Dispose()
    Test-Archive $raw
    $scope=[Security.Cryptography.DataProtectionScope]::CurrentUser
    [IO.File]::WriteAllBytes($dest,[Security.Cryptography.ProtectedData]::Protect($raw,$null,$scope))
    $again=Read-Private $dest
    $sha=[Security.Cryptography.SHA256]::Create()
    if ([BitConverter]::ToString($sha.ComputeHash($raw)) -ne [BitConverter]::ToString($sha.ComputeHash($again))) {throw 'Backup verification failed.'}
    Write-Host "Encrypted, verified settings backup: $dest" -ForegroundColor Green
}
function Export-Private {
    if(!$BackupFile){$script:BackupFile=(Read-Host "Full path to your .dpapi file under $Private").Trim('"')}
    $path=(Resolve-Path -LiteralPath $BackupFile).Path
    if (![string]::Equals([IO.Path]::GetDirectoryName($path),$Private,[StringComparison]::OrdinalIgnoreCase) -or $path -notlike '*.dpapi') {throw 'Select a settings backup from the private folder.'}
    $out=$path+'.tar.gz'
    if (Test-Path -LiteralPath $out) {throw 'Decrypted copy already exists. No overwrite.'}
    if ((Read-Host 'Type EXPORT to create a plaintext archive containing passwords locally') -cne 'EXPORT') {throw 'Cancelled'}
    [IO.File]::WriteAllBytes($out,(Read-Private $path))
    Write-Host "Private archive: $out. No router settings changed. Follow GUIDE.html."
}
function Assert-Transition($Board) {
    Assert-Board $Board
    if($Board.release.version -cne '25.12.6' -or $Board.rootfs_type -cne 'squashfs' -or $Board.release.revision -cne 'r33311-981c978eff') {throw 'Automated preflight covers only the recorded 25.12.6 SquashFS revision to 25.12.7. Do not downgrade or force.'}
}
function Assert-Validation($reply) {
    foreach ($test in @($reply.valid,$reply.allow_backup,$reply.tests.fwtool_device_match,$reply.tests.fwtool_signature)) {
        if ($test -isnot [bool] -or !$test) {throw 'Firmware validation did not pass.'}
    }
}
function Test-Upgrade {
    Assert-Image $Image
    $remote='/tmp/jidu-'+[guid]::NewGuid().ToString('N')+'.bin'
    $scp=Join-Path (Split-Path $SSH) 'scp.exe'
    if (!(Test-Path $scp)) {throw 'Windows scp unavailable. Follow the LuCI guide.'}
    $room=Invoke-Router 'df -k /tmp | tail -1'
    if([int](($room.Trim() -split '\s+')[-3]) -lt 32768){throw 'Less than 32 MiB free in /tmp. Stop.'}
    if ((Invoke-Router 'uci changes | wc -l').Trim() -ne '0') {throw 'Resolve pending LuCI changes first.'}
    try {
        & $scp -O @Options $Image "root@${Router}:$remote"
        if ($LASTEXITCODE -ne 0) {throw 'Transfer failed. Use the LuCI guide.'}
        $hash=Invoke-Router "sha256sum $remote"
        if (($hash -split '\s+')[0] -ne $Expected) {throw 'Router copy mismatch.'}
        [void](Invoke-Router "sysupgrade -T $remote")
        $reply=Invoke-Router ('ubus call system validate_firmware_image ''{\"path\":\"'+$remote+'\"}''') | ConvertFrom-Json
        Assert-Validation $reply
        Write-Host 'Router validation passed. Nothing flashed. Complete the final check in LuCI using GUIDE.html.' -ForegroundColor Green
    } finally { [void](Invoke-Router "rm -f $remote") }
}
if ($Action -eq 'Library') {return}
try {
    if($Action -eq 'Menu'){
        Write-Host 'JIDU6701  /  OpenWrt helper     |     No automatic flash or reset' -ForegroundColor Cyan
        Write-Host 'Stock Jio screen? Choose 1 and read "Install from stock" first. This helper never flashes from Jio firmware.'
        Write-Host '1  Open offline handbook        2  Prepare offline ZIP (one download)'
        Write-Host '3  Verify cached image          4  Check OpenWrt board and version'
        Write-Host '5  Save encrypted settings      6  Backup + router upgrade dry run'
        Write-Host '7  Decrypt a private backup     8  Open private backup folder'
        Write-Host '9  Audit existing stock files locally (no router connection)'
        Write-Host 'H  Hardware check and local report (OpenWrt, read only)'
        Write-Host 'N  Network check (DNS and HTTPS to downloads.openwrt.org)'
        switch (Read-Host 'Select one action, or Enter to exit') {
            'H' {$Action='Hardware'}
            'N' {$Action='Network'}
            '1' {Start-Process (Join-Path $Root 'GUIDE.html');return}
            '2' {$Action='Build'}
            '3' {$Action='Verify'}
            '4' {$Action='Check'}
            '5' {$Action='Backup'}
            '6' {$Action='Preflight'}
            '7' {$Action='RestoreFile'}
            '8' {[void][IO.Directory]::CreateDirectory($Private);Invoke-Item -LiteralPath $Private;return}
            '9' {$Action='AuditStock'}
            default {return}
        }
    }
    switch($Action){
        'Hardware' {Connect-Local;Show-Hardware}
        'Network' {Connect-Local;Show-Network}
        'Build' {New-OfflineKit}
        'AuditStock' {Test-StockFiles $StockFolder}
        'Verify' {Assert-Image $Image}
        'RestoreFile' {Export-Private}
        default {
            Connect-Local
            $info=Get-Board
            if($Action -eq 'Preflight'){Assert-Transition $info;Assert-Image $Image}
            if($Action -in @('Backup','Preflight')){Save-Private}
            if($Action -eq 'Preflight'){Test-Upgrade}
        }
    }
} catch {Write-Host "STOP: $($_.Exception.Message)" -ForegroundColor Red;exit 1}
