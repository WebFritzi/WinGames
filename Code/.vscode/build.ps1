param(
    [ValidateSet('All', 'Assemble', 'Disk')]
    [string]$Step = 'All',
    [string]$Assembler = 'acme',
    [string]$DiskTool = 'c1541',
    [switch]$Run,
    [string]$Vice = 'D:\Google Drive\Commodore 64\GTK3VICE-3.10-win64\bin\x64sc.exe'
)

$ErrorActionPreference = 'Stop'
$projectDir = Split-Path -Parent $PSScriptRoot
$buildDir = Join-Path $projectDir 'build'
$prgPath = Join-Path $buildDir 'WinGames.prg'
$diskPath = Join-Path $buildDir 'WinGames.d64'
$buildId = [guid]::NewGuid().ToString('N')
$tempPrg = Join-Path $buildDir "WinGames.$buildId.prg"
$tempReport = Join-Path $buildDir "WinGames.$buildId.report"
$tempLabels = Join-Path $buildDir "WinGames.$buildId.labels"
$tempDisk = Join-Path $buildDir "WinGames.$buildId.d64"
$verifyPrg = Join-Path $buildDir "WinGames.$buildId.verify.prg"

New-Item -ItemType Directory -Path $buildDir -Force | Out-Null
Push-Location -LiteralPath $projectDir
try {
    if ($Step -in 'All', 'Assemble') {
        & $Assembler -f cbm -r $tempReport --vicelabels $tempLabels -o $tempPrg 'WinGames.asm'
        if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath $tempPrg) -or
                -not (Test-Path -LiteralPath $tempReport) -or -not (Test-Path -LiteralPath $tempLabels)) {
            throw 'Assembly failed. No complete PRG/address report was produced.'
        }
        Move-Item -LiteralPath $tempPrg -Destination $prgPath -Force
        Move-Item -LiteralPath $tempLabels -Destination (Join-Path $buildDir 'WinGames.labels') -Force
        # Publish the report last so the address extension sees matching symbols.
        Move-Item -LiteralPath $tempReport -Destination (Join-Path $buildDir 'WinGames.report') -Force
        Write-Output "PRG created: $prgPath"
    }

    if ($Step -in 'All', 'Disk') {
        if (-not (Test-Path -LiteralPath $prgPath)) {
            throw 'build/WinGames.prg is missing. Run the Assemble task first.'
        }
        # Use the shared game build so the normal task always ships all games.
        & (Join-Path $projectDir 'Games/build.ps1') -Assembler $Assembler -DiskTool $DiskTool `
            -LauncherPrg $prgPath -OutputDisk $tempDisk
        if (-not (Test-Path -LiteralPath $tempDisk)) {
            throw 'D64 creation with the three games failed.'
        }
        & $DiskTool -attach $tempDisk -read wingames $verifyPrg
        if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath $verifyPrg)) {
            throw 'Could not read the PRG back from the D64.'
        }
        if ((Get-FileHash -LiteralPath $prgPath).Hash -ne (Get-FileHash -LiteralPath $verifyPrg).Hash) {
            throw 'The PRG in the D64 does not match the assembled PRG.'
        }
        Move-Item -LiteralPath $tempDisk -Destination $diskPath -Force
        Write-Output "D64 created and verified: $diskPath"
    }

    if ($Run) {
        if ($Step -eq 'Assemble') {
            throw 'VICE requires the D64 build. Use -Step All or -Step Disk with -Run.'
        }
        # Quote the image path because Start-Process joins ArgumentList into one string.
        Start-Process -FilePath $Vice -WorkingDirectory $projectDir -WindowStyle Normal `
            -ArgumentList @('-autostart', ('"{0}"' -f $diskPath))
        Write-Output "VICE started: $diskPath"
    }
}
catch {
    Write-Error -ErrorRecord $_ -ErrorAction Continue
    exit 1
}
finally {
    foreach ($tempPath in @($tempPrg, $tempReport, $tempLabels, $tempDisk, $verifyPrg)) {
        if (Test-Path -LiteralPath $tempPath) {
            Remove-Item -LiteralPath $tempPath -Force
        }
    }
    Pop-Location
}
