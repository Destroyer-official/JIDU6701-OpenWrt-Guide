$ErrorActionPreference='Stop'
$Root = Split-Path -Parent $PSScriptRoot
$Script = Join-Path $Root 'tools\StockInstall.ps1'
$PowerShell = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
$tokens = $null
$errors = $null
[void][System.Management.Automation.Language.Parser]::ParseFile($Script, [ref]$tokens, [ref]$errors)
if ($errors.Count) { throw "StockInstall.ps1 syntax error: $($errors[0].Message)" }
$text = Get-Content -LiteralPath $Script -Raw -Encoding UTF8
foreach ($bad in '--force','-Yes','--yes','--password') {
    if ($text.Contains($bad)) { throw "StockInstall.ps1 must not contain or pass $bad" }
}
foreach ($needed in "'detect'", "'check'", "'backup', '--key'", "'6j01', '-Router', '192.168.31.1', '-Key'", 'Type INSTALL', 'firmware\fwflash.ps1', 'run choice 4 first', '$BackupDone', "Key + '.pub'") {
    if (-not $text.Contains($needed)) { throw "StockInstall.ps1 is missing expected text: $needed" }
}
$out = 'Q' | & $PowerShell -NoProfile -ExecutionPolicy Bypass -File $Script 2>&1 | Out-String
if ($LASTEXITCODE -ne 0) { throw "StockInstall.ps1 menu exited $LASTEXITCODE on Q" }
foreach ($label in 'Create SSH key','Detect stock router','Check stock firmware compatibility','Unlock and save the private stock backup','Install OpenWrt (destructive') {
    if ($out -notmatch [regex]::Escape($label)) { throw "Menu is missing: $label" }
}

# Exercise the menu's own refusals with a throwaway HOME, so no real key, router or backup is touched.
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

# Run the .cmd launcher itself with Q only: it must find and quit the menu without touching a router.
Push-Location -LiteralPath $Root
try {
    $cmdOut = "Q`n" | & cmd.exe /d /c 'Stock-Install.cmd' 2>&1 | Out-String
    if ($cmdOut -notmatch 'Install OpenWrt from Jio stock') { throw 'Stock-Install.cmd did not start the stock-install menu.' }
}
finally {
    Pop-Location
}

Write-Host 'PASS: Stock installer menu syntax, required commands, refusal switches, backup gate, incomplete-key guard and quit path. No router access.'
