$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $PSScriptRoot
$Script = Join-Path $Root 'tools\StockInstall.ps1'
$StockDir = Join-Path $Root 'stock-install'
$PowerShell = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'

function Assert([bool]$Condition, [string]$Message) {
    if (-not $Condition) { throw $Message }
}

# ---- static checks and the real bundled files (no router access) ---------- #
$tokens = $null
$errors = $null
[void][System.Management.Automation.Language.Parser]::ParseFile($Script, [ref]$tokens, [ref]$errors)
if ($errors.Count) { throw "StockInstall.ps1 syntax error: $($errors[0].Message)" }
$text = Get-Content -LiteralPath $Script -Raw -Encoding UTF8
foreach ($bad in '--force','-Yes','--yes','--password') {
    if ($text.Contains($bad)) { throw "StockInstall.ps1 must not contain or pass $bad" }
}
foreach ($needed in "'detect'", "'check'", "'backup', '--key'", "'6j01', '-Router', '192.168.31.1', '-Key'",
                   "'6j01', '-DownloadOnly'", 'Type INSTALL', 'firmware\fwflash.ps1', 'run choice 4 first',
                   '$BackupDone', "Key + '.pub'", 'Test-BundledIntegrity', 'Get-FileHash',
                   'does not match its recorded SHA-256', 'already ran in this menu session',
                   'Test-InstallStoppedBeforeWrite', 'writing the idle UBI slot') {
    if (-not $text.Contains($needed)) { throw "StockInstall.ps1 is missing expected text: $needed" }
}
$out = 'Q' | & $PowerShell -NoProfile -ExecutionPolicy Bypass -File $Script 2>&1 | Out-String
if ($LASTEXITCODE -ne 0) { throw "StockInstall.ps1 menu exited $LASTEXITCODE on Q" }
Assert ($out -match 'Bundled installer integrity: 40 files match') 'Menu did not verify the real bundled installer hashes.'
foreach ($label in 'Create SSH key','Detect stock router','Check stock firmware compatibility',
                   'Download and verify the OpenWrt images now','Unlock and save the private stock backup',
                   'Install OpenWrt (destructive') {
    if ($out -notmatch [regex]::Escape($label)) { throw "Menu is missing: $label" }
}

# The real pinned fwflash.ps1 must run under Windows PowerShell 5.1 and still print
# the write-stage line that the menu classification relies on. DryRun with an empty
# cache downloads nothing and touches no router.
$dryCache = Join-Path $env:TEMP ('jiduguide-dryrun-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
try {
    $dry = & $PowerShell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $StockDir 'firmware\fwflash.ps1') 6j01 -DryRun -Cache $dryCache 2>&1 | Out-String
    Assert ($LASTEXITCODE -eq 0) "Bundled fwflash.ps1 -DryRun exited $LASTEXITCODE under Windows PowerShell 5.1."
    Assert ($dry -match '\[\*\] writing the idle UBI slot') 'fwflash.ps1 -DryRun did not print the write-stage marker.'
    Assert ($dry -match 'nothing was downloaded, written or flashed') 'fwflash.ps1 -DryRun did not finish its dry-run checks.'
    Assert (-not (Test-Path -LiteralPath $dryCache)) 'fwflash.ps1 -DryRun created a cache directory.'
}
finally {
    if (Test-Path -LiteralPath $dryCache) { Remove-Item -LiteralPath $dryCache -Recurse -Force -ErrorAction SilentlyContinue }
}

# ---- real menu refusals with a throwaway HOME ------------------------------ #
$oldProfile = $env:USERPROFILE
$tmpProfile = Join-Path $env:TEMP ('jiduguide-stock-check-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
try {
    New-Item -ItemType Directory -Path (Join-Path $tmpProfile '.ssh') -Force | Out-Null
    $env:USERPROFILE = $tmpProfile
    Set-Content -LiteralPath (Join-Path $tmpProfile '.ssh\idu_rsa') -Value 'test-only' -NoNewline
    Set-Content -LiteralPath (Join-Path $tmpProfile '.ssh\idu_rsa.pub') -Value 'test-only' -NoNewline

    $refuse = "5`n`nQ`n" | & $PowerShell -NoProfile -ExecutionPolicy Bypass -File $Script 2>&1 | Out-String
    if ($LASTEXITCODE -ne 0) { throw "StockInstall.ps1 exited $LASTEXITCODE while refusing install before backup" }
    if ($refuse -notmatch 'Run choice 4 first') { throw 'Install was not refused before the backup step ran in this session.' }
    if ($refuse -match 'Running: \.\\firmware') { throw 'Install command was started without a completed backup.' }
    if ($refuse -match 'WARNING: This erases') { throw 'Install confirmation was shown without a completed backup.' }

    Remove-Item -LiteralPath (Join-Path $tmpProfile '.ssh\idu_rsa.pub') -Force
    $partial = "1`n`nQ`n" | & $PowerShell -NoProfile -ExecutionPolicy Bypass -File $Script 2>&1 | Out-String
    if ($LASTEXITCODE -ne 0) { throw "StockInstall.ps1 exited $LASTEXITCODE on an incomplete key pair" }
    if ($partial -notmatch 'only one of the two key files exists') { throw 'Incomplete key pair was not refused.' }
    if ($partial -notmatch 'Nothing was changed') { throw 'Incomplete key pair refusal did not confirm that nothing changed.' }
}
finally {
    $env:USERPROFILE = $oldProfile
    Remove-Item -LiteralPath $tmpProfile -Recurse -Force -ErrorAction SilentlyContinue
}

# ---- behaviour against a temporary stub bundle ----------------------------- #
# The menu is copied into a temp folder next to stub flash.ps1 and fwflash.ps1
# files with their own SHA256SUMS.txt. No real installer script, router, key or
# backup is involved.
function New-StubBundle([string]$BundleDir) {
    $tools = Join-Path $BundleDir 'tools'
    $st = Join-Path $BundleDir 'stock-install'
    New-Item -ItemType Directory -Path $tools -Force | Out-Null
    New-Item -ItemType Directory -Path (Join-Path $st 'firmware\onrouter') -Force | Out-Null
    Copy-Item -LiteralPath $Script -Destination (Join-Path $tools 'StockInstall.ps1')

    $flashStub = @'
$ErrorActionPreference = 'Stop'
$log = $env:JIDU_STUB_LOG
Add-Content -LiteralPath $log -Value ('flash ' + ($args -join ' '))
if ($args.Count -gt 0 -and $args[0] -eq 'backup' -and $env:JIDU_STUB_MODE -eq 'backup-second-fails') {
    $counter = $log + '.backup'
    $n = 0
    if (Test-Path -LiteralPath $counter) { $n = [int](Get-Content -LiteralPath $counter -Raw) }
    $n = $n + 1
    Set-Content -LiteralPath $counter -Value $n
    if ($n -ge 2) {
        Write-Host '[-] backup failed (test stub)'
        exit 2
    }
}
Write-Host ('[*] stub flash ' + ($args -join ' '))
exit 0
'@
    $fwStub = @'
$ErrorActionPreference = 'Stop'
$log = $env:JIDU_STUB_LOG
Add-Content -LiteralPath $log -Value ('fwflash ' + ($args -join ' '))
if ($args -contains '-DownloadOnly') {
    Write-Host '[+] stub images cached'
    exit 0
}
$counter = $log + '.fw'
$n = 0
if (Test-Path -LiteralPath $counter) { $n = [int](Get-Content -LiteralPath $counter -Raw) }
$n = $n + 1
Set-Content -LiteralPath $counter -Value $n
if ($env:JIDU_STUB_MODE -eq 'ok') {
    Write-Host '[*] writing the idle UBI slot (the unit reboots itself)'
    Write-Host '[+] done. Permanent OpenWrt is up at http://192.168.1.1 (test stub).'
    exit 0
}
if ($env:JIDU_STUB_MODE -eq 'benign-then-risky') {
    if ($n -eq 1) {
        Write-Host '[*] about to flash:'
        Write-Host '[-] download failed: test stub'
        exit 1
    }
    Write-Host '[*] writing the idle UBI slot (the unit reboots itself)'
    Write-Host '[-] the slot was not written (exit 1); the unit is still on stock firmware'
    exit 1
}
Write-Host '[-] unexpected stub mode'
exit 9
'@
    Set-Content -LiteralPath (Join-Path $st 'flash.ps1') -Value $flashStub -Encoding ASCII
    Set-Content -LiteralPath (Join-Path $st 'firmware\fwflash.ps1') -Value $fwStub -Encoding ASCII
    Set-Content -LiteralPath (Join-Path $st 'idu.py') -Value '# test stub' -Encoding ASCII
    Set-Content -LiteralPath (Join-Path $st 'firmware\manifest.json') -Value '{}' -Encoding ASCII
    Set-Content -LiteralPath (Join-Path $st 'firmware\onrouter\6j01.sh') -Value '# test stub' -Encoding ASCII
    $rows = foreach ($rel in 'flash.ps1','firmware\fwflash.ps1','firmware\manifest.json','firmware\onrouter\6j01.sh','idu.py') {
        $hash = (Get-FileHash -LiteralPath (Join-Path $st $rel) -Algorithm SHA256).Hash.ToLowerInvariant()
        "$hash $($rel -replace '\\', '/')"
    }
    Set-Content -LiteralPath (Join-Path $st 'SHA256SUMS.txt') -Value $rows -Encoding ASCII
}

function Invoke-StubMenu([string]$MenuScript, [string[]]$Lines, [string]$LogPath, [string]$Mode) {
    $env:JIDU_STUB_LOG = $LogPath
    $env:JIDU_STUB_MODE = $Mode
    $inputText = ($Lines -join "`n") + "`n"
    $menuOut = $inputText | & $PowerShell -NoProfile -ExecutionPolicy Bypass -File $MenuScript 2>&1 | Out-String
    return [pscustomobject]@{ ExitCode = $LASTEXITCODE; Output = $menuOut }
}

$oldProfile = $env:USERPROFILE
$tmpRoot = Join-Path $env:TEMP ('jiduguide stock behaviour ' + [guid]::NewGuid().ToString('N').Substring(0, 8))
$tmpBundle = Join-Path $tmpRoot 'bundle'
$tmpBundle2 = Join-Path $tmpRoot 'bundle2'
$tmpStubProfile = Join-Path $tmpRoot 'profile'
try {
    New-Item -ItemType Directory -Path (Join-Path $tmpStubProfile '.ssh') -Force | Out-Null
    Set-Content -LiteralPath (Join-Path $tmpStubProfile '.ssh\idu_rsa') -Value 'test-only' -NoNewline
    Set-Content -LiteralPath (Join-Path $tmpStubProfile '.ssh\idu_rsa.pub') -Value 'test-only' -NoNewline
    $env:USERPROFILE = $tmpStubProfile
    $keyPath = Join-Path $tmpStubProfile '.ssh\idu_rsa'
    New-StubBundle $tmpBundle
    $stubMenu = Join-Path $tmpBundle 'tools\StockInstall.ps1'

    # A: pre-download, detect, check, backup, install, then the in-session retry lock.
    $logA = Join-Path $tmpRoot 'calls-a.log'
    $a = Invoke-StubMenu $stubMenu @('D','','2','','3','','4','','5','INSTALL','','5','','Q') $logA 'ok'
    Assert ($a.ExitCode -eq 0) "Stub menu A exited $($a.ExitCode)."
    Assert ($a.Output -match 'Bundled installer integrity: 5 files match') 'Stub menu did not report its integrity check.'
    Assert ($a.Output -match 'Images are downloaded and verified') 'Choice D did not report downloaded images.'
    Assert ($a.Output -match 'Backup step finished') 'Choice 4 did not report a completed backup.'
    Assert ($a.Output -match 'Installer finished\. Open http://192\.168\.1\.1') 'Choice 5 did not report installer success.'
    Assert ($a.Output -match 'STOP: the installer already ran in this menu session') 'Second install attempt was not refused.'
    $logAItems = @(Get-Content -LiteralPath $logA)
    $expected = @(
        'fwflash 6j01 -DownloadOnly',
        'flash detect',
        'flash check',
        "flash backup --key $keyPath",
        "fwflash 6j01 -Router 192.168.31.1 -Key $keyPath"
    )
    Assert ($logAItems.Count -eq $expected.Count) "Unexpected stub calls: $($logAItems -join ' | ')"
    for ($i = 0; $i -lt $expected.Count; $i++) {
        Assert ($logAItems[$i] -eq $expected[$i]) "Call $i was '$($logAItems[$i])', expected '$($expected[$i])'."
    }
    foreach ($entry in $logAItems) {
        foreach ($bad in '--force','-Force','-Yes','--yes','--password','-password') {
            Assert (-not $entry.Contains($bad)) "Menu passed forbidden argument text: $entry"
        }
    }
    $installRuns = ([regex]::Matches($a.Output, [regex]::Escape('Running: .\firmware\fwflash.ps1 6j01 -Router'))).Count
    Assert ($installRuns -eq 1) "Install command ran $installRuns times; expected once."

    # B: cancel, benign stop (backup stays valid and retry runs), risky stop (locked).
    $logB = Join-Path $tmpRoot 'calls-b.log'
    $b = Invoke-StubMenu $stubMenu @('4','','5','','','5','INSTALL','','5','INSTALL','','5','','Q') $logB 'benign-then-risky'
    Assert ($b.ExitCode -eq 0) "Stub menu B exited $($b.ExitCode)."
    Assert ($b.Output -match 'Cancelled\. Nothing was run\.') 'Blank INSTALL answer did not cancel.'
    Assert ($b.Output -match 'stopped before writing anything to flash \(exit code 1\)') 'Benign stop was not classified as before-write.'
    Assert ($b.Output -match 'Your choice 4 backup still counts') 'Benign stop did not keep the backup gate open.'
    Assert ($b.Output -match 'Do NOT choose 5 again and do NOT cut power') 'Write-stage stop did not show the strong warning.'
    Assert ($b.Output -match 'STOP: the installer already ran in this menu session') 'Attempt after a write-stage stop was not refused.'
    $logBItems = @(Get-Content -LiteralPath $logB)
    Assert ($logBItems.Count -eq 3) "Unexpected stub calls in B: $($logBItems -join ' | ')"
    Assert (@($logBItems | Where-Object { $_ -like 'flash backup --key *' }).Count -eq 1) 'Backup should run once in B.'
    Assert (@($logBItems | Where-Object { $_ -like 'fwflash 6j01 -Router 192.168.31.1 -Key *' }).Count -eq 2) 'Benign stop should allow exactly one retry in B.'
    $warnB = ([regex]::Matches($b.Output, [regex]::Escape('WARNING: This erases'))).Count
    Assert ($warnB -eq 3) "Expected 3 install warnings (cancel, benign retry, risky attempt); got $warnB."

    # C: a failed backup attempt clears an earlier backup success.
    $logC = Join-Path $tmpRoot 'calls-c.log'
    $c = Invoke-StubMenu $stubMenu @('4','','4','','5','','Q') $logC 'backup-second-fails'
    Assert ($c.ExitCode -eq 0) "Stub menu C exited $($c.ExitCode)."
    Assert ($c.Output -match 'Backup step finished') 'First backup in C did not succeed.'
    Assert ($c.Output -match 'Backup stopped with exit code 2') 'Second backup in C did not report failure.'
    Assert ($c.Output -match 'STOP: run choice 4 first in this menu') 'Install was not refused after the latest backup failed.'
    Assert ($c.Output -notmatch 'WARNING: This erases') 'Install warning was shown after the latest backup failed.'
    $logCItems = @(Get-Content -LiteralPath $logC)
    Assert ($logCItems.Count -eq 2) "Unexpected stub calls in C: $($logCItems -join ' | ')"
    Assert (@($logCItems | Where-Object { $_ -like 'fwflash *' }).Count -eq 0) 'fwflash ran after the latest backup failed.'

    # D: a changed bundled file must stop the menu before it reads any choice.
    Add-Content -LiteralPath (Join-Path $tmpBundle 'stock-install\flash.ps1') -Value '# changed after hashing'
    $logT = Join-Path $tmpRoot 'calls-t.log'
    $t = Invoke-StubMenu $stubMenu @('Q') $logT 'ok'
    Assert ($t.ExitCode -ne 0) 'Tampered bundled file was not refused.'
    Assert ($t.Output -match 'does not match its recorded SHA-256') 'Tamper refusal did not name the hash mismatch.'
    Assert ($t.Output -notmatch 'Install OpenWrt from Jio stock') 'Menu started with a tampered bundled file.'
    Assert (-not (Test-Path -LiteralPath $logT)) 'A bundled script ran despite the integrity failure.'

    # E: a missing listed file is refused too.
    New-StubBundle $tmpBundle2
    Remove-Item -LiteralPath (Join-Path $tmpBundle2 'stock-install\idu.py') -Force
    $logM = Join-Path $tmpRoot 'calls-m.log'
    $m = Invoke-StubMenu (Join-Path $tmpBundle2 'tools\StockInstall.ps1') @('Q') $logM 'ok'
    Assert ($m.ExitCode -ne 0) 'Missing bundled file was not refused.'
    Assert ($m.Output -match 'missing bundled installer file') 'Missing file refusal did not say a file was missing.'
    Assert (-not (Test-Path -LiteralPath $logM)) 'A bundled script ran despite a missing file.'
}
finally {
    $env:USERPROFILE = $oldProfile
    $env:JIDU_STUB_LOG = $null
    $env:JIDU_STUB_MODE = $null
    Remove-Item -LiteralPath $tmpRoot -Recurse -Force -ErrorAction SilentlyContinue
}

# ---- the .cmd launcher itself with Q only ---------------------------------- #
Push-Location -LiteralPath $Root
try {
    $cmdOut = "Q`n" | & cmd.exe /d /c 'Stock-Install.cmd' 2>&1 | Out-String
    if ($cmdOut -notmatch 'Install OpenWrt from Jio stock') { throw 'Stock-Install.cmd did not start the stock-install menu.' }
}
finally {
    Pop-Location
}

Write-Host 'PASS: Stock installer menu syntax, arguments, integrity refusals, backup gate, install retry rules, cancel path, dry-run marker and quit path. No router access.'
