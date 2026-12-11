param(
    [Parameter(Mandatory)] [ValidateSet('5.42.3', '5.44.0')] [string] $PerlVersion,
    [Parameter(Mandatory)] [string] $OutputDirectory
)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$PSNativeCommandUseErrorActionPreference = $true

$runtimeRelease = 'https://github.com/oodler577/Citrus-Perl-2/releases/download/v0.1.0-runtime-preview.1'
$runtimeHashes = @{
    '5.42.3' = '1e47b415a7c20fa663dc00d2b7503b9ffb7dfcb22d3b785c63418e723e44a281'
    '5.44.0' = 'fc69da8453268abb7775c8f76eb1b54bc42491a024017548b7df340e207ce3bb'
}
$innoUrl = 'https://github.com/jrsoftware/issrc/releases/download/is-6_5_4/innosetup-6.5.4.exe'
$innoHash = 'fa73bf47a4da250d185d07561c2bfda387e5e20db77e4570004cf6a133cc10b1'
$repo = Split-Path -Parent $PSScriptRoot
$work = Join-Path $env:RUNNER_TEMP "cava-build-$PerlVersion"
$tar = Join-Path $env:SystemRoot 'System32\tar.exe'
$null = New-Item -ItemType Directory -Path $work, $OutputDirectory
$OutputDirectory = (Resolve-Path -LiteralPath $OutputDirectory).Path

function Get-VerifiedFile([string] $Url, [string] $Path, [string] $ExpectedHash) {
    & curl.exe --fail --silent --show-error --location --retry 3 -o $Path $Url
    if ((Get-FileHash -Algorithm SHA256 -LiteralPath $Path).Hash -ne $ExpectedHash) {
        throw "SHA-256 mismatch for $Path"
    }
}

function Test-ExampleWindow([string] $Path, [string] $WorkingDirectory, [string] $Title = 'Cava recovery example') {
    $process = Start-Process -FilePath $Path -WorkingDirectory $WorkingDirectory -PassThru
    try {
        $deadline = [DateTime]::UtcNow.AddSeconds(25)
        do {
            Start-Sleep -Milliseconds 250
            $process.Refresh()
            if ($process.HasExited) {
                throw "$Path exited before opening its window (exit $($process.ExitCode))."
            }
            if ($process.MainWindowTitle -eq $Title) {
                Write-Host "Opened the sample window from $Path"
                return
            }
        } while ([DateTime]::UtcNow -lt $deadline)
        throw "The sample window did not open from $Path."
    } finally {
        $process.Refresh()
        if (-not $process.HasExited) {
            if ($process.CloseMainWindow()) {
                $null = $process.WaitForExit(3000)
            }
            if (-not $process.HasExited) {
                Stop-Process -Id $process.Id
            }
            $process.WaitForExit()
        }
        $process.Dispose()
    }
}

$runtimeName = "citrus-perl-2-windows-x64-perl-$PerlVersion"
$runtimeZip = Join-Path $work "$runtimeName.zip"
Get-VerifiedFile "$runtimeRelease/$runtimeName.zip" $runtimeZip $runtimeHashes[$PerlVersion]
& $tar -xf $runtimeZip -C $work

$runtime = Join-Path $work $runtimeName
$stage = Join-Path $work "Citrus Demo $PerlVersion"
$perl = Join-Path $runtime 'perl\bin\perl.exe'
$example = Join-Path $repo 'examples\wx-resource'
& $perl (Join-Path $repo 'tools\stage-citrus-app.pl') $runtime $example app.pl $stage

$base = "Cava-Demo-win-x64-perl-$PerlVersion"
$zip = Join-Path $OutputDirectory "$base-portable.zip"
& $tar -a -cf $zip -C $work (Split-Path -Leaf $stage)

$innoInstaller = Join-Path $work 'innosetup-6.5.4.exe'
Get-VerifiedFile $innoUrl $innoInstaller $innoHash
$inno = Join-Path $work 'Inno Setup'
$setup = Start-Process -FilePath $innoInstaller -ArgumentList @(
    '/VERYSILENT', '/SUPPRESSMSGBOXES', '/NORESTART', '/SP-', ('/DIR="{0}"' -f $inno)
) -Wait -PassThru
if ($setup.ExitCode -ne 0) { throw "Inno Setup installation exit code $($setup.ExitCode)." }
# Preserve matching support files, signatures, and license notices.
$bundleRoot = Join-Path $work 'Relocated compiler bundle'
$null = New-Item -ItemType Directory -Path $bundleRoot
$bundledInno = Join-Path $bundleRoot 'inno'
Copy-Item -LiteralPath $inno -Destination $bundledInno -Recurse
Get-ChildItem -LiteralPath $bundledInno -File | Where-Object {
    $_.Name -match '^unins\d{3}\.(exe|dat|msg)$'
} | Remove-Item -Force
foreach ($name in 'ISCC.exe', 'ISCmplr.dll', 'ISPP.dll', 'Setup.e32', 'SetupLdr.e32', 'Default.isl', 'license.txt') {
    if (-not (Test-Path -LiteralPath (Join-Path $bundledInno $name) -PathType Leaf)) {
        throw "The compiler bundle is missing $name."
    }
}
Move-Item -LiteralPath $inno -Destination (Join-Path $work 'original-inno')
if ($PerlVersion -eq '5.42.3') {
    $bundleZip = Join-Path $OutputDirectory 'inno-bundle.zip'
    & $tar -a -cf $bundleZip -C $bundleRoot inno
}
$recipe = Join-Path $repo 'examples\installer\CitrusSample.iss'
$desktop = Join-Path $work 'Cava Desktop'
& "$PSScriptRoot/Build-WindowsDesktop.ps1" -RuntimeDirectory $runtime -InnoDirectory $bundledInno -OutputDirectory $desktop
& $tar -a -cf (Join-Path $OutputDirectory "Cava-Desktop-win-x64-perl-$PerlVersion.zip") -C $work 'Cava Desktop'
$desktopRecipient = Join-Path $work 'Desktop recipient'
$null = New-Item -ItemType Directory -Path $desktopRecipient
& $tar -xf (Join-Path $OutputDirectory "Cava-Desktop-win-x64-perl-$PerlVersion.zip") -C $desktopRecipient
$received = Join-Path $desktopRecipient 'Cava Desktop'
Test-ExampleWindow "$received/perl/bin/cava.exe" $work 'Cava Packager 2'

$project = Join-Path $work 'Desktop verification project.json'
$desktopOutput = Join-Path $work 'Desktop project output'
$null = New-Item -ItemType Directory -Path $desktopOutput
@{
    format = 1; runtime = $runtime; application = $example; entry = 'app.pl'
    output = $desktopOutput; name = 'Cava Desktop Sample'; version = '1.0.0'
    id = 'org.example.cava-desktop-ci'
} | ConvertTo-Json | Set-Content -LiteralPath $project -Encoding utf8NoBOM
$desktopLog = Join-Path $work 'desktop-build.log'
$desktopWorker = "$received/perl/apps/application/tools/build-desktop-project.pl"
try {
    & "$received/perl/bin/perl.exe" -f $desktopWorker build $project $desktopLog
} finally {
    if (Test-Path -LiteralPath $desktopLog) { Get-Content -LiteralPath $desktopLog }
}
foreach ($asset in 'app-1.0.0-portable.zip', 'app-1.0.0-Setup.exe') {
    if (-not (Test-Path -LiteralPath (Join-Path $desktopOutput $asset))) { throw "Missing $asset" }
}
Test-ExampleWindow "$desktopOutput/app-1.0.0/perl/bin/app.exe" $work
$projectRecipient = Join-Path $work 'Desktop project ZIP recipient'
$null = New-Item -ItemType Directory -Path $projectRecipient
& $tar -xf "$desktopOutput/app-1.0.0-portable.zip" -C $projectRecipient
Move-Item -LiteralPath "$desktopOutput/app-1.0.0" -Destination (Join-Path $work 'Original desktop project stage')
Test-ExampleWindow "$projectRecipient/app-1.0.0/perl/bin/app.exe" $work
$projectInstall = Join-Path $work 'Desktop project installed recipient'
$projectSetup = Start-Process -FilePath "$desktopOutput/app-1.0.0-Setup.exe" -ArgumentList @(
    '/VERYSILENT', '/SUPPRESSMSGBOXES', '/NORESTART', '/SP-', ('/DIR="{0}"' -f $projectInstall)
) -Wait -PassThru
if ($projectSetup.ExitCode -ne 0) { throw "Desktop project installer exited with $($projectSetup.ExitCode)." }
Test-ExampleWindow "$projectInstall/perl/bin/app.exe" $work


& (Join-Path $bundledInno 'ISCC.exe') "/DStageDir=$stage" "/O$OutputDirectory" "/F$base-Setup" $recipe

# Check the distributed copies without the build or staging trees at their old paths.
Move-Item -LiteralPath $runtime (Join-Path $work 'original-runtime')
Move-Item -LiteralPath $stage (Join-Path $work 'original-stage')
$recipient = Join-Path $work 'Portable recipient'
$installed = Join-Path $work 'Installed recipient'
$null = New-Item -ItemType Directory -Path $recipient
& $tar -xf $zip -C $recipient
$env:Path = "$env:SystemRoot\System32;$env:SystemRoot"
$env:PERL5OPT = '-MIntentionalMissingModule'
Test-ExampleWindow (Join-Path $recipient "Citrus Demo $PerlVersion\perl\bin\app.exe") $work

$setup = Start-Process -FilePath (Join-Path $OutputDirectory "$base-Setup.exe") -ArgumentList @(
    '/VERYSILENT', '/SUPPRESSMSGBOXES', '/NORESTART', '/SP-', ('/DIR="{0}"' -f $installed)
) -Wait -PassThru
if ($setup.ExitCode -ne 0) { throw "Demo installation exit code $($setup.ExitCode)." }
Test-ExampleWindow (Join-Path $installed 'perl\bin\app.exe') $work
