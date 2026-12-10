# Build your first wxPerl app for Windows with Cava

You will open a small wxPerl app that displays a message when you click a button. Then you will use the Cava Packager 2 toolkit to make a Windows application EXE and use Inno Setup to make an installer for it.

**Use a Windows x64 PC.** You can write and run the Perl source with either Citrus Perl or Strawberry Perl + wxPerl. The Cava preview packages the app with **Citrus Perl 5.42.3** in this walkthrough. You also need that Citrus download if you develop with Strawberry. The toolkit uses the launcher and runtime supplied in the Citrus ZIP. [Modern packaging guide](https://github.com/oodler577/Cava-Packager-2/wiki/Modern-Citrus-Application-Packaging)

## 1. Download the files

Save the files in Downloads and keep their original filenames.

| Download | What it does |
| --- | --- |
| [Cava Packager 2 toolkit ZIP](https://github.com/oodler577/Cava-Packager-2/releases/download/v0.1.0-preview.1/Cava-Packager-2-v0.1.0-preview.1-toolkit.zip) | Contains the packaging script, example app, and installer recipe. |
| [Citrus Perl 5.42.3 for Windows x64](https://github.com/oodler577/Citrus-Perl-2/releases/download/v0.1.0-runtime-preview.1/citrus-perl-2-windows-x64-perl-5.42.3.zip) | Contains Perl, wxPerl, and the launcher used to build the application EXE. |
| [Inno Setup 6.5.4 installer](https://github.com/jrsoftware/issrc/releases/download/is-6_5_4/innosetup-6.5.4.exe) | Installs the compiler that turns the application folder into a Setup EXE. |
| [Strawberry Perl 5.42.3.1 + wxPerl 3.011 portable ZIP](https://github.com/oodler577/Perl-Dist-Strawberry/releases/download/community-wx-5.42.3.1-3/strawberry-perl-5.42.3.1-64bit-wx-3.011-portable.zip) | Optional. This community build already has wxPerl, so you can run the source in Strawberry without installing Wx yourself. |

If you just want to see what the finished app looks like, try the [ready-made demo installer](https://github.com/oodler577/Cava-Packager-2/releases/download/v0.1.0-preview.1/Cava-Demo-win-x64-perl-5.42.3-Setup.exe). The steps below show how to build your own copy.

## 2. Unpack Cava and Citrus

Open **PowerShell** from the Start menu. Paste this block. If your browser saved the files somewhere else, change `$downloads` to that folder first. Keep using this PowerShell window for the rest of the tutorial.

```powershell
$downloads = Join-Path $HOME 'Downloads'
$lab = Join-Path $HOME 'CavaLab'
New-Item -ItemType Directory -Path $lab -Force | Out-Null

Expand-Archive -LiteralPath "$downloads\Cava-Packager-2-v0.1.0-preview.1-toolkit.zip" -DestinationPath $lab
Expand-Archive -LiteralPath "$downloads\citrus-perl-2-windows-x64-perl-5.42.3.zip" -DestinationPath $lab

$kit = Join-Path $lab 'Cava-Packager-2-v0.1.0-preview.1'
$citrus = Join-Path $lab 'citrus-perl-2-windows-x64-perl-5.42.3'
$citrusPerl = Join-Path $citrus 'perl\bin\perl.exe'
$app = Join-Path $lab 'MyApp'
Copy-Item -LiteralPath "$kit\examples\wx-resource" -Destination $app -Recurse
```

`$lab` is the working folder, `$kit` is the unpacked Cava toolkit, and `$app` is your editable copy of the demo. The app starts in `MyApp\app.pl` and gets its button message from `MyApp\resources\message.txt`.

## 3. Run the app from source

Choose either of the two ways to run the same file.

### Option A. Use Citrus Perl

```powershell
& $citrusPerl -v
& $citrusPerl "$app\app.pl"
```

### Option B. Use Strawberry Perl + wxPerl

If you downloaded the optional Strawberry ZIP, unpack it and use its portable shell to run the app. The batch file selects Strawberry's own Perl and libraries for this run.

```powershell
$strawberry = Join-Path $lab 'Strawberry'
Expand-Archive -LiteralPath "$downloads\strawberry-perl-5.42.3.1-64bit-wx-3.011-portable.zip" -DestinationPath $strawberry
& "$strawberry\portableshell.bat" -v
& "$strawberry\portableshell.bat" "$app\app.pl"
```

In either case, a window titled **Cava recovery example** should open. Click **Load bundled message** and look for **Resource loaded successfully.** Close the window before continuing. To make the app your own, open `MyApp\resources\message.txt` in Notepad, change the first line, save it, and run the app again.

## 4. Make the application EXE

Use this same command after either option above. Cava copies the app, Citrus runtime, and license files into a new folder, then writes a launcher named `app.exe`.

```powershell
$stage = Join-Path $lab 'MyApp-for-Windows'
& $citrusPerl "$kit\tools\stage-citrus-app.pl" $citrus $app 'app.pl' $stage
if ($LASTEXITCODE -ne 0) { throw 'Cava could not build the application folder.' }

$appExe = Join-Path $stage 'perl\bin\app.exe'
Start-Process -FilePath $appExe -WorkingDirectory $lab
```

Click the button again and verify the message. Close the app before making the installer. The launcher lives at `MyApp-for-Windows\perl\bin\app.exe`, and it needs the rest of `MyApp-for-Windows` beside it. For a portable download, ZIP the whole folder. If you rebuild, give `$stage` a new folder name. The script expects a new output folder.

## 5. Make and try the installer

1. Run the downloaded `innosetup-6.5.4.exe` and complete its setup. Leave the default installation path for the commands below.
2. In the same PowerShell window, run the block below. If you installed Inno Setup in a different place, edit the first line to point to the full path of its `ISCC.exe`.

   ```powershell
   $iscc = "${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe"
   if (-not (Test-Path -LiteralPath $iscc)) {
       $iscc = "$env:LOCALAPPDATA\Programs\Inno Setup 6\ISCC.exe"
   }
   if (-not (Test-Path -LiteralPath $iscc)) {
       throw 'Set $iscc to the full path of the installed ISCC.exe.'
   }

   & $iscc "/DStageDir=$stage" "/O$lab" "$kit\examples\installer\CitrusSample.iss"
   if ($LASTEXITCODE -ne 0) { throw 'Inno Setup could not build the installer.' }
   ```

3. In File Explorer, open your home folder, open `CavaLab`, and double-click **CitrusSample-Setup.exe**.
4. After setup finishes, open **Citrus Sample** from the Start menu and click **Load bundled message** again. Send `CitrusSample-Setup.exe` to someone who wants to install your app. The installer carries the private Citrus runtime, so they can open the app without setting up Perl or wxPerl.

For your own project, put your `.pl` file and resources in the source folder you pass to Cava. Make sure the source runs with the same Citrus runtime before packaging, including any additional CPAN modules the app needs. The sample Inno Setup recipe expects `app.exe`. If you change the entry filename, also change the shortcut and uninstall icon paths in a copy of the `.iss` recipe. Give your application its own name and AppId. [Inno Setup command-line compiler](https://jrsoftware.org/inno-setup/documentation/topic_compilercmdline.htm) · [Inno Setup AppId documentation](https://jrsoftware.org/inno-setup/documentation/topic_setup_appid.htm)

The Strawberry source run and its resource button were checked under Wine with the linked portable build. The published release build uses this same sample and installer recipe. Windows Server 2022 CI verified that the sample window opens from both the extracted portable ZIP and the installed copy. [Release test run](https://github.com/oodler577/Cava-Packager-2/actions/runs/48455488945)
