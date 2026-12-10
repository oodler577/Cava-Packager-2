# Modern Citrus application packaging

This Windows x64 workflow stages an application and a complete private Citrus Perl runtime. It uses the launcher template shipped by Citrus Perl 2. The recipient launches the application through the generated EXE in the staged directory.

Start with the [beginner Windows tutorial](https://github.com/oodler577/Cava-Packager-2/wiki/Windows-Beginner-Tutorial) for direct downloads and a full example from source to installer.

## Original Cava compatibility

The original Cava Packager 2.0.80 scans and builds the recovery example with historical Citrus 5.16.3. The 5.42.3 and 5.44.0 runtimes from the Citrus Windows preview both loaded Wx 3.010 and wxWidgets 3.2.8, ran the GUI event loop, and queried SQLite. Cava rejected each modern Perl version before scanning application code or applying its Wx module rules. [Historical recovery](https://github.com/oodler577/Cava-Packager-2/wiki/Recovery-Log) · [Citrus runtime build](https://github.com/oodler577/Citrus-Perl-2/actions/runs/48419301042)

To repeat the Cava compatibility test, open or create the resource example project in Cava and select the extracted runtime's `perl/bin/perl.exe` as its Perl interpreter. First verify that the selected Perl runs the runtime's `test-wx-sqlite.pl`. Then run this in the same test environment. Keep the scan log alongside the runtime release or build reference.

```powershell
& 'C:\Cava\bin\cavaconsole.exe' '--project=C:/CavaProjects/ResourceDemo' --scan --build
$LASTEXITCODE
```

For both modern versions, the console returned 105 and reported the selected Perl version unsupported. See `cava20-logs/scan.log` in the Cava project.

## Build a relocatable Windows app folder

Start with an extracted [Citrus Perl 2 Windows runtime](https://github.com/oodler577/Citrus-Perl-2/releases/tag/v0.1.0-runtime-preview.1). Its top-level directory must contain the `perl`, `launcher-templates`, and `licenses` folders. Put the application scripts, modules, resources, and their notices in an application directory. Install any additional XS or CPAN dependencies into that same Citrus runtime before staging.

Run this in PowerShell from a checkout of this repository. Set `$runtime` to match the actual extracted runtime directory.

```powershell
$runtime = 'C:\Perls\citrus-perl-2-windows-x64-perl-5.44.0'
$fixture = (Resolve-Path '.\examples\wx-resource').Path
$stage = 'C:\Build\CitrusSample'

New-Item -ItemType Directory -Force (Split-Path $stage) | Out-Null
& "$runtime\perl\bin\perl.exe" '.\tools\stage-citrus-app.pl' $runtime $fixture 'app.pl' $stage
if ($LASTEXITCODE -ne 0) { throw 'Citrus application staging failed.' }
```

The four arguments are the extracted runtime directory, application source directory, relative entry script, and new output directory. Use forward slashes for a nested entry path. The stage preserves the application directory under `perl/apps/application`, so scripts can locate their resources relative to their own location. The generated launcher is `perl/bin/app.exe` for an entry script named `app.pl`. This recipe copies the complete supplied runtime and its license notices and writes the launcher using the fields documented in Citrus Perl's own launcher implementation. [Citrus launcher source](https://github.com/oodler577/Citrus-Perl-2/blob/current/citrusexec/main.c) · [Original Citrus executable generator](https://github.com/oodler577/Citrus-Perl-2/blob/current/perllib/citrus/Citrus/Utils/Executable.pm)

Open the generated EXE from outside the build directory and click **Load bundled message**. The window should show **Resource loaded successfully.** Archive the entire stage so that the launcher, private runtime, and application files keep their relative paths.

```powershell
tar.exe -a -cf 'C:\Build\CitrusSample.zip' -C 'C:\Build' 'CitrusSample'
if ($LASTEXITCODE -ne 0) { throw 'Could not archive the application folder.' }
```

On the recipient machine, extract the ZIP and run `CitrusSample\perl\bin\app.exe`. The launcher's private runtime comes from the staged directory. Retain the licenses when sharing the application.

## Build the example installer

The same stage works with the supplied Inno Setup script. This example installs per user and writes a Start menu shortcut. The [toolkit ZIP](https://github.com/oodler577/Cava-Packager-2/releases/tag/v0.1.0-preview.3) includes the Inno Setup 6.5.4 compiler, its matching support files, and license notices under `inno`. Run the command from the unpacked toolkit. If you are working from a source checkout, set the compiler path to an installed copy of Inno Setup. [Compiler command-line reference](https://jrsoftware.org/inno-setup/documentation/topic_compilercmdline.htm)

```powershell
$compiler = (Resolve-Path '.\inno\ISCC.exe').Path
& $compiler "/DStageDir=$stage" '/OC:\Build' '.\examples\installer\CitrusSample.iss'
if ($LASTEXITCODE -ne 0) { throw 'Inno Setup compilation failed.' }
```

The compiler writes `C:\Build\CitrusSample-Setup.exe`. Use the **Citrus Sample** Start menu entry after installation. For your own installer, set its application name, unique AppId, output filename, and shortcut target in a copy of the script. [Inno Setup AppId](https://jrsoftware.org/inno-setup/documentation/topic_setup_appid.htm)

## Verified on the DC VM

With Citrus 5.42.3 and 5.44.0, the sample ZIP opened its GUI in clean offline Wine prefixes with no Citrus or Cava installation. The application loaded its text resource with an unrelated working directory and an intentionally invalid `PERL5OPT` in the caller's environment. Both per-user Inno Setup builds installed in separate clean prefixes. Each Start menu shortcut opened the GUI and its resource button displayed the expected text. Staging was also tested with the Windows 5.44.0 Perl executable in Wine, including refusal to overwrite an existing stage. Native Windows desktop acceptance remains open.

## Platform scope

The staging tool handles the Windows x64 Citrus launcher from the runtime preview. Linux and macOS remain part of the recovery and design scope. A matching runtime, native launcher, and recipient test are needed for each platform. The archived Linux and Mac OS X Cava download records are listed in [release provenance](https://github.com/oodler577/Cava-Packager-2/wiki/Release-Provenance).
