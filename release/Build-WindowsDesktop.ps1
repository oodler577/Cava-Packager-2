param(
    [Parameter(Mandatory)] [string] $RuntimeDirectory,
    [Parameter(Mandatory)] [string] $InnoDirectory,
    [Parameter(Mandatory)] [string] $OutputDirectory
)
$ErrorActionPreference = 'Stop'
$repo = Split-Path $PSScriptRoot -Parent
$runtime = (Resolve-Path -LiteralPath $RuntimeDirectory).Path
$inno = (Resolve-Path -LiteralPath $InnoDirectory).Path
$output = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutputDirectory)
if (Test-Path -LiteralPath $output) { throw "Output already exists: $output" }
foreach ($file in 'ISCC.exe', 'license.txt') {
    if (-not (Test-Path -LiteralPath (Join-Path $inno $file) -PathType Leaf)) {
        throw "Expected the Inno Setup compiler and license at $inno"
    }
}
$parent = Split-Path $output -Parent
$null = New-Item -ItemType Directory -Path $parent -Force
$work = Join-Path $parent ('.cava-desktop-' + [guid]::NewGuid())
$source = Join-Path $work 'source'
$desktop = Join-Path $work 'desktop'
try {
    $null = New-Item -ItemType Directory -Path $source
    Copy-Item -LiteralPath "$repo/desktop", "$repo/tools" -Destination $source -Recurse
    & "$runtime/perl/bin/perl.exe" -f "$repo/tools/stage-citrus-app.pl" $runtime $source 'desktop/cava.pl' $desktop
    if ($LASTEXITCODE -ne 0) { throw 'Cava desktop staging failed.' }
    Copy-Item -LiteralPath "$runtime/launcher-templates", $inno -Destination $desktop -Recurse
    if ((Split-Path $inno -Leaf) -ne 'inno') {
        Rename-Item -LiteralPath (Join-Path $desktop (Split-Path $inno -Leaf)) -NewName 'inno'
    }
    Get-ChildItem -LiteralPath "$desktop/inno" -Filter 'unins*' -File | Remove-Item
    Copy-Item -LiteralPath "$repo/docs/Windows-Desktop.md" -Destination "$desktop/README.md"
    Move-Item -LiteralPath $desktop -Destination $output
} finally {
    if (Test-Path -LiteralPath $work) { Remove-Item -LiteralPath $work -Recurse -Force }
}
