# Cava Packager 2 desktop preview

Download [Cava Packager 2 desktop for Windows x64](https://github.com/oodler577/Cava-Packager-2/releases/tag/v0.1.0-preview.4). Unpack the desktop ZIP and double-click `perl\bin\cava.exe`. The desktop build carries a private Citrus Perl and Inno Setup.

1. Extract a [target Citrus runtime](https://github.com/oodler577/Citrus-Perl-2/releases/tag/v0.1.0-runtime-preview.2). In Cava, select that runtime and the folder containing your application, modules and resources. Use a clean Citrus runtime bundle for the target. The desktop application's own runtime is reserved for Cava.
2. Browse to the entry script inside the application folder. Use a relative path such as `bin/app.pl`.
3. Choose an existing output folder outside the runtime and application folders. Enter an application name, a version such as `1.0.0`, and a unique installer ID such as `org.example.myapp`. Keep the ID when you release upgrades.
4. Save the project outside the application source if you want to reopen it. Use **Test Source** to run the application with the selected Perl. Close its window to complete the test.
5. Use **Build ZIP and Installer** and review the log. The output includes a staged folder, a portable ZIP and a per-user Inno Setup installer. **Run Built EXE** starts the staged copy.

The staged application's private Perl carries the target runtime's installed dependencies. Install any additional modules into that target runtime before building. The ZIP recipient extracts the complete folder and runs the EXE under `perl\bin`. The installer creates a Start menu shortcut.

## Build the desktop package

On Windows, extract a [Citrus Perl 2 runtime](https://github.com/oodler577/Citrus-Perl-2/releases) and the toolkit containing the bundled Inno Setup compiler. From a checkout of the desktop branch, run the following using PowerShell.

```powershell
./release/Build-WindowsDesktop.ps1 -RuntimeDirectory C:\Perls\Citrus -InnoDirectory C:\Toolkit\inno -OutputDirectory C:\Build\CavaDesktop
```

The build procedure uses the same staging CLI as the packaged applications. The Source, ZIP and installer workflow is Windows x64. The separate historical and CLI guides are linked from the project README.
