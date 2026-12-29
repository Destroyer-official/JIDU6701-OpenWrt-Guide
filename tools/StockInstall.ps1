#Requires -Version 5.1
<#
StockInstall.ps1 - Windows menu for installing OpenWrt on a stock JIDU6701.

It only runs the bundled, unmodified wpfyorg/idu-unlock scripts in stock-install\
with the JIDU6701 options documented in docs/stock.md. It never adds a forced-write
or skip-confirmation switch. Ethernet only. Read GUIDE.html -> Install from stock
first. Use only on a router you own or have explicit permission to change.
#>
$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $PSScriptRoot
$Stock = Join-Path $Root 'stock-install'
$Key = Join-Path $HOME '.ssh\idu_rsa'
$PowerShell = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
$Flash = Join-Path $Stock 'flash.ps1'
$FwFlash = Join-Path $Stock 'firmware\fwflash.ps1'
$BackupDone = $false

function Test-BundledFiles {
    $required = @($Flash, $FwFlash, (Join-Path $Stock 'idu.py'),
                  (Join-Path $Stock 'firmware\manifest.json'),
                  (Join-Path $Stock 'firmware\onrouter\6j01.sh'))
    foreach ($path in $required) {
        if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
            Write-Host "STOP: missing bundled installer file: $path" -ForegroundColor Red
            Write-Host 'Extract the whole JIDU6701-Guide.zip again and keep the stock-install folder together.'
            exit 1
        }
    }
}

function Test-Key {
    return ((Test-Path -LiteralPath $Key -PathType Leaf) -and (Test-Path -LiteralPath ($Key + '.pub') -PathType Leaf))
}

function Invoke-StockScript {
    param([string]$Script, [string[]]$ScriptArgs)
    Push-Location -LiteralPath $Stock
    try {
        # A child PowerShell keeps the menu alive even when the upstream script calls exit.
        & $PowerShell -NoProfile -ExecutionPolicy Bypass -File $Script @ScriptArgs | Out-Host
        return $LASTEXITCODE
    }
    finally {
        Pop-Location
    }
}

function Show-Menu {
    Write-Host ''
    Write-Host ('=' * 74) -ForegroundColor DarkCyan
    Write-Host 'JIDU6701  /  Install OpenWrt from Jio stock  /  Windows menu' -ForegroundColor Cyan
    Write-Host 'Ethernet only. Use only on a JIDU6701 you own. Never force-flash.' -ForegroundColor Yellow
    if (Test-Key) {
        Write-Host "SSH key: found at $Key"
    } else {
        Write-Host 'SSH key: not created yet (choose 1 first)' -ForegroundColor Yellow
    }
    Write-Host 'Read GUIDE.html -> "Install from stock" before starting.'
    Write-Host ''
    Write-Host '  1  Step 3.2  Create SSH key (once; safe to repeat)'
    Write-Host '  2  Step 4    Detect stock router (read only; asks for the Jio admin password)'
    Write-Host '  3  Step 4    Check stock firmware compatibility (read only)'
    Write-Host '  4  Step 5    Unlock and save the private stock backup (required before 5)'
    Write-Host '  5  Step 6    Install OpenWrt (destructive; asks you to type INSTALL, then 6j01)'
    Write-Host '  G            Open the step-by-step chapter in GUIDE.html'
    Write-Host '  Q            Quit'
    Write-Host ''
}

function New-StockKey {
    if (Test-Key) {
        Write-Host "SSH key already exists at $Key. Nothing to do." -ForegroundColor Green
        return
    }
    if ((Test-Path -LiteralPath $Key) -or (Test-Path -LiteralPath ($Key + '.pub'))) {
        Write-Host "STOP: only one of the two key files exists at $Key (.pub)." -ForegroundColor Red
        Write-Host 'Move or remove that incomplete pair yourself, then choose 1 again. Nothing was changed.'
        return
    }
    if (-not (Get-Command ssh-keygen -ErrorAction SilentlyContinue)) {
        Write-Host 'STOP: ssh-keygen was not found. Enable the Windows OpenSSH Client and try again.' -ForegroundColor Red
        return
    }
    Write-Host 'Creating one RSA key at the prompts. Press Enter twice to leave the passphrase empty,'
    Write-Host 'so the installer can use the key automatically.'
    $sshDir = Split-Path -Parent $Key
    if (-not (Test-Path -LiteralPath $sshDir)) {
        New-Item -ItemType Directory -Path $sshDir -Force | Out-Null
    }
    & ssh-keygen -t rsa -b 2048 -f $Key
    if ($LASTEXITCODE -ne 0 -or -not (Test-Key)) {
        Write-Host 'STOP: the SSH key was not created. Read the message above and try again.' -ForegroundColor Red
        return
    }
    Write-Host "SSH key ready at $Key." -ForegroundColor Green
}

function Confirm-Key {
    if (Test-Key) { return $true }
    Write-Host 'STOP: create the SSH key first (menu choice 1).' -ForegroundColor Yellow
    return $false
}

Test-BundledFiles
while ($true) {
    Show-Menu
    $answer = Read-Host 'Choose 1, 2, 3, 4, 5, G or Q'
    if ($null -eq $answer) { return }
    $choice = ([string]$answer).Trim().ToUpperInvariant()
    if ($choice -eq 'Q') { return }
    if ($choice -eq 'G') {
        $guide = Join-Path $Root 'GUIDE.html'
        if (Test-Path -LiteralPath $guide) { Start-Process -FilePath $guide }
        else { Write-Host 'GUIDE.html was not found next to this helper.' -ForegroundColor Red }
        continue
    }
    if ($choice -eq '1') {
        New-StockKey
    }
    elseif ($choice -eq '2') {
        Write-Host 'Running: .\flash.ps1 detect' -ForegroundColor DarkGray
        $code = Invoke-StockScript $Flash @('detect')
        if ($code -ne 0) { Write-Host "Detect stopped with exit code $code. Read the message above." -ForegroundColor Red }
    }
    elseif ($choice -eq '3') {
        Write-Host 'Running: .\flash.ps1 check' -ForegroundColor DarkGray
        $code = Invoke-StockScript $Flash @('check')
        if ($code -ne 0) { Write-Host "Check stopped with exit code $code. Read the message above; 'NO' means STOP." -ForegroundColor Red }
    }
    elseif ($choice -eq '4') {
        if (-not (Confirm-Key)) {
            Write-Host ''
            [void](Read-Host 'Press Enter to return to the menu')
            continue
        }
        Write-Host 'Running: .\flash.ps1 backup --key $HOME\.ssh\idu_rsa' -ForegroundColor DarkGray
        Write-Host 'The private backup folder will appear inside the stock-install folder.' -ForegroundColor Yellow
        $code = Invoke-StockScript $Flash @('backup', '--key', $Key)
        if ($code -eq 0) {
            $BackupDone = $true
            Write-Host 'Backup step finished. Keep that folder private and unchanged.' -ForegroundColor Green
            Write-Host 'Choice 5 can now run in this menu session.'
        } else {
            Write-Host "Backup stopped with exit code $code. Read the message above before retrying." -ForegroundColor Red
        }
    }
    elseif ($choice -eq '5') {
        if (-not (Confirm-Key)) {
            Write-Host ''
            [void](Read-Host 'Press Enter to return to the menu')
            continue
        }
        if (-not $BackupDone) {
            Write-Host 'STOP: run choice 4 first in this menu. It unlocks the router and saves the private stock backup.' -ForegroundColor Yellow
            Write-Host 'If you restarted the menu after backing up, choose 4 again so this unit is backed up and ready.'
            Write-Host ''
            [void](Read-Host 'Press Enter to return to the menu')
            continue
        }
        Write-Host 'WARNING: This erases the Jio software and writes OpenWrt.' -ForegroundColor Red
        Write-Host 'Use it only after choices 2, 3 and 4 succeeded, with Ethernet and mains power connected.'
        if ((Read-Host 'Type INSTALL and press Enter to continue, or just press Enter to cancel') -ne 'INSTALL') {
            Write-Host 'Cancelled. Nothing was run.'
        } else {
            Write-Host 'Running: .\firmware\fwflash.ps1 6j01 -Router 192.168.31.1 -Key $HOME\.ssh\idu_rsa' -ForegroundColor DarkGray
            Write-Host 'The installer shows the files and asks you to type 6j01. Do not close this window.' -ForegroundColor Yellow
            $code = Invoke-StockScript $FwFlash @('6j01', '-Router', '192.168.31.1', '-Key', $Key)
            if ($code -eq 0) {
                Write-Host 'Installer finished. Open http://192.168.1.1 and follow Step 7 in the chapter.' -ForegroundColor Green
            } else {
                Write-Host "Installer stopped with exit code $code. Read the message above and the troubleshooting table before doing anything else." -ForegroundColor Red
            }
        }
    }
    else {
        Write-Host 'Choose 1, 2, 3, 4, 5, G or Q.' -ForegroundColor Yellow
        continue
    }
    Write-Host ''
    [void](Read-Host 'Press Enter to return to the menu')
}
