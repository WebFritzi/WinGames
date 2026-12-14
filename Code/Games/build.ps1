param([switch]$Run,
      [string]$Assembler = 'acme',
      [string]$DiskTool = 'c1541',
      [string]$LauncherPrg,
      [string]$OutputDisk,
      [string]$Vice = 'D:\Google Drive\Commodore 64\GTK3VICE-3.10-win64\bin\x64sc.exe')
$ErrorActionPreference = 'Stop'
$gamesDir = $PSScriptRoot
$projectDir = Split-Path -Parent $gamesDir
$buildDir = Join-Path $gamesDir 'build'
New-Item -ItemType Directory -Path $buildDir -Force | Out-Null
foreach ($game in @('Solitaire','Freecell','Minesweep')) {
    Push-Location -LiteralPath (Join-Path $gamesDir $game)
    try {
        $runtime = Join-Path $gamesDir "$game/$game.prg"
        & $Assembler -f cbm -o $runtime --vicelabels (Join-Path $buildDir "$game.labels") -r (Join-Path $buildDir "$game.report") "$game.asm"
        if ($LASTEXITCODE -ne 0) { throw "Assembly failed: $game" }
    } finally { Pop-Location }
    $gamePrg = [IO.File]::ReadAllBytes($runtime)
    if ($gamePrg[0] -ne 0 -or $gamePrg[1] -ne 0x40 -or $gamePrg.Length-2 -gt 0x6000) {
        throw "$game PRG must load directly at `$4000 and end below `$a000"
    }
}
if (-not $LauncherPrg) {
    $LauncherPrg = Join-Path $buildDir 'WinGames.prg'
    Push-Location -LiteralPath $projectDir
    try {
        & $Assembler -f cbm -o $LauncherPrg --vicelabels (Join-Path $buildDir 'WinGames.labels') 'WinGames.asm'
        if ($LASTEXITCODE -ne 0) { throw 'WinGames assembly failed.' }
    } finally { Pop-Location }
}

$files = @(
    @{ Path = $LauncherPrg; Name = 'WINGAMES' },
    @{ Path = (Join-Path $gamesDir 'Solitaire/Solitaire.prg'); Name = 'SOLITAIRE' },
    @{ Path = (Join-Path $gamesDir 'Freecell/Freecell.prg'); Name = 'FREECELL' },
    @{ Path = (Join-Path $gamesDir 'Minesweep/Minesweep.prg'); Name = 'MINESWEEP' }
)
$diskPath = if ($OutputDisk) { $OutputDisk } else { Join-Path $gamesDir 'WinGames.d64' }
$tempDisk = Join-Path $buildDir ('WinGames.'+[guid]::NewGuid().ToString('N')+'.d64')
$verify = Join-Path $buildDir 'disk-verify.prg'
try {
    & $DiskTool -format 'wingames,id' d64 $tempDisk
    if ($LASTEXITCODE -ne 0) { throw 'D64 creation failed.' }
    foreach ($file in $files) {
        # c1541 maps host lowercase to PETSCII $41-$5a, matching !text names.
        $diskName = $file.Name.ToLowerInvariant()
        & $DiskTool -attach $tempDisk -write $file.Path $diskName
        if ($LASTEXITCODE -ne 0) { throw "D64 write failed: $($file.Name)" }
        & $DiskTool -attach $tempDisk -read $diskName $verify
        if ($LASTEXITCODE -ne 0 -or (Get-FileHash -LiteralPath $file.Path).Hash -ne (Get-FileHash -LiteralPath $verify).Hash) {
            throw "D64 verification failed: $($file.Name)"
        }
    }
    $image = [IO.File]::ReadAllBytes($tempDisk)
    for ($i=0; $i -lt $files.Count; $i++) {
        $expected = [Text.Encoding]::ASCII.GetBytes($files[$i].Name)
        for ($j=0; $j -lt $expected.Length; $j++) {
            if ($image[0x16600+5+32*$i+$j] -ne $expected[$j]) { throw 'Directory name does not match the launcher SETNAM bytes.' }
        }
    }
    & $DiskTool -attach $tempDisk -list
    Move-Item -LiteralPath $tempDisk -Destination $diskPath -Force
} finally {
    foreach ($path in @($tempDisk,$verify)) { if (Test-Path -LiteralPath $path) { Remove-Item -LiteralPath $path -Force } }
}
Write-Output "Built and verified: $diskPath (WinGames and all three games)"
if ($Run) {
    Start-Process -FilePath $Vice -WorkingDirectory $projectDir -WindowStyle Normal -ArgumentList @('-autostart',('"'+$diskPath+'"'))
}
