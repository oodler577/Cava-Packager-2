# Citrus Perl and Cava

Citrus Perl gives the developer a Perl installation with wxPerl and its native libraries. Cava takes the working application's scripts, selected Perl, and resources and builds a distribution for the user. Dootson recommended Citrus Perl for Cava, and Johan Vromans reported delivering wxPerl applications this way on Windows, Linux, and Mac OS X. The separate Citrus Utilities workflow creates a dependent launcher and packages a customized Citrus tree. [Dootson's recommendation](https://groups.google.com/g/cava-packager/c/vXxli5h5WqY) · [Vromans's account](https://www.mail-archive.com/par@perl.org/msg06000.html) · [Citrus Utilities instructions](https://github.com/oodler577/Citrus-Perl-2/wiki/Use-the-Original-Release)

## Reproduce the historical Windows workflow

These steps follow the bundled Cava 2.0.80 help. The DC VM reproduced the folder build and opened its wxPerl window in a clean Wine prefix. The [recovery log](https://github.com/oodler577/Cava-Packager-2/wiki/Recovery-Log) records the steps verified so far.

1. Download the Windows x64 installer and check its SHA-256. Install it in a disposable Windows test environment. This guide uses `C:\Cava` as the installation directory. `C:\Cava\bin\cavaconsole.exe --version` should report `2.0.80`. [Original downloads and checksums](https://github.com/oodler577/Cava-Packager-2/wiki/Release-Provenance)
2. Select a historical Citrus release with matching architecture. Dootson announced Citrus Perl 5.16.1 and Cava 2.0.80 on August 30, 2012. The 5.16.1 announcement offers wxWidgets 2.8.12 and 2.9.4 variants, and the Cava release notes mention updated rules for Wx against 2.9.x. The bundled Quick Start still lists Perl through 5.14, so check what the selected Perl reports and what Cava accepts. The recovery ran the example directly under Citrus 5.16.3 x64 release 018 with Wx 0.9918 and wxWidgets 2.8.12. SourceForge retains that archive. [Citrus 5.16.1 announcement](https://www.nntp.perl.org/group/perl.wxperl.users/2012/08/msg8533.html) · [Citrus 5.16.3 for Windows](https://sourceforge.net/projects/citrusperl/files/Perl%205.16.3/Windows/)
3. Relocate the historical Citrus tree, open `citrusterm.bat`, and run the example below. The commands assume the Cava recovery repository is checked out at `C:\cava-recovery`. The button should replace **Ready** with **Resource loaded successfully.** Record `perl -V` and the Wx and wxWidgets versions. [Example source](https://github.com/oodler577/Cava-Packager-2/tree/current/examples/wx-resource)

   ```bat
   where perl
   perl -V
   perl -MWx -e "print qq(Wx $Wx::VERSION\n); print Wx::wxVERSION_STRING(), qq(\n)"
   perl C:\cava-recovery\examples\wx-resource\app.pl
   ```

4. Start `C:\Cava\bin\cavapackager.exe` from that Citrus shell. In **File → Preferences**, select the specific Citrus `perl.exe` and open its properties to see compatibility warnings. If you need the Cava Perl utilities for resource lookup, use **File → Install Cava Packager Utilities** against that same Perl. Dootson confirmed a historical tool lookup bug where starting Cava from the Citrus shell was the workaround. In the offline Wine test, dismissing the rule-update error let the new-project dialog open. [Citrus support thread](https://groups.google.com/g/citrus-perl/c/QYC4qH3OSks)
5. In **File → Create Project**, choose **Windows Application**, an empty project directory, and the example's `app.pl` as the first script. Point the **Resources** node at the example's `resources` directory. Review the generated executable, scanned modules, shared libraries and any explicit includes. Include the supplied `Cava::Packager` utility where Cava requires an explicit inclusion for the example's conditional load.
6. Choose **Project → Scan & Build Project** and inspect **Project Release**. Once the project exists, the original console supports running the same stages directly. Review the output and `cava20-logs\scan.log` and `cava20-logs\build.log` before producing an installer.

   ```bat
   C:\Cava\bin\cavaconsole.exe --project="C:\CavaProjects\ResourceDemo" --scan --build
   C:\Cava\bin\cavaconsole.exe --project="C:\CavaProjects\ResourceDemo" --makezip
   C:\Cava\bin\cavaconsole.exe --project="C:\CavaProjects\ResourceDemo" --makeins
   ```

   Use Cava's project export and import when moving a project between machines. A copied `cava20.cpkgproj` kept a machine-specific script mapping in the Wine test, so the new prefix reported the entry script missing. The installer command requires an installer-capable project. The recovered Windows installation includes Inno Setup. Inventory the release tree, including the launcher, Perl runtime, Wx/XS libraries, native DLLs, and resources.

7. In a separate clean Windows VM, install or extract the deliverable and start the application from outside the build directory. Click **Load bundled message** and verify the result without the developer's Citrus tree or Cava installation present. Record the actual output artifact, the target OS and architecture, and any required includes.

## Linux and macOS

The original project offered Linux installers and a Mac OS X Universal DMG. The shipped guide lists Linux application projects and separate Mac app-bundle and Darwin executable project types. It also describes export and import of a project between platforms. When the installers are recovered, repeat the same application test on each matching host and record the actual target. [Original user guide](https://web.archive.org/web/20161025035158/http://www.cavapackager.com:80/appdocs/contents.htm) · [Recovery leads](https://github.com/oodler577/Cava-Packager-2/wiki/Release-Provenance)
