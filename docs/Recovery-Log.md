# Recovery log

## December 9, 2026 — Windows 2.0.80

Both archived Windows installers were downloaded on the DC VM. Their SHA-256 hashes and matching Wayback CDX SHA-1 values are recorded in [release provenance](https://github.com/oodler577/Cava-Packager-2/wiki/Release-Provenance).

The Windows x64 installer completed under Wine 9.0 and Xvfb in a fresh 64-bit Wine prefix on the Linux DC VM. The container had networking disabled and read-only installer inputs. Inno Setup reported success. The installed `cavapackager.exe` appeared in Wine's process list. The original `cavaconsole.exe --version` returned `2.0.80`. Its help confirmed that it can scan, build, make archives, and invoke installer generation for a project that already exists.

The installation contained bundled wxWidgets 2.8 DLLs for Cava's own interface, an Inno Setup compiler, help including the 2.0.80 release notes, and Cava Perl utility modules. These files come from the installed product. The recovery has found no upstream Cava source tree or source-control history. The program emitted a legacy Windows version warning under Wine. The x86 Cava installer has been checksum-verified.

The SourceForge archive `citrusperl-standard-51603-msw-x64-018.zip` passed a ZIP integrity check. Its SHA-256 was `836280a488d72662d8d0d3eb4697958b8518ef0057f86a28d13cd8120da3aad3`. The relocated interpreter reported Perl 5.16.3, Wx 0.9918, and wxWidgets 2.8.12. The sample GUI opened under that Perl in Wine. Clicking its button read the bundled text resource successfully when running the example from source. [Original Citrus archive](https://sourceforge.net/projects/citrusperl/files/Perl%205.16.3/Windows/)

Cava opened the main window and displayed a rule-update error while offline. After dismissing the error, its New Project dialog opened. With the Wine prefix set to report Windows 7, Cava created the recovery project as `cava20.cpkgproj`. The console identified build 2.0.80.699 and recognized Citrus Perl 5.16.3 x64. Its Wx module rule added the wxWidgets 2.8 base, core, and advanced DLLs to the scan.

The original console completed the scan and build in about one minute. Cava produced a 46-file application tree under `release/MyApp` with an x64 `bin/app.exe`, private `perl516.dll`, the three wxWidgets DLLs, virtualized Perl code, and XS libraries including `Wx.dll`. The application tree was copied to a different path in a fresh offline Wine prefix with neither Citrus nor Cava installed. With the working directory outside the application tree, the launcher opened the sample wxPerl window. That verified the private runtime and GUI startup. The source run verified the resource button. The packaged resource test and a native Windows installer run remain open. The [workflow guide](https://github.com/oodler577/Cava-Packager-2/wiki/Citrus-Perl-and-Cava) explains the first application test, the historical runtime candidates, and the output to capture. Linux and Mac OS X installers are still recovery leads.

## Modern runtime follow-up

The original Cava x64 console rejected both Citrus Perl 5.42.3 and 5.44.0 when starting the scan. The maintained guide shows how to stage a separate private modern runtime with the Citrus launcher. [Modern Citrus application packaging](https://github.com/oodler577/Cava-Packager-2/wiki/Modern-Citrus-Application-Packaging)

## Keep repository and wiki pages in sync

Treat `README.md` and the pages in `docs/` on `current` as the editable copies. Run the following from the repository root with an existing checkout of the Cava wiki. Review its diff before committing and pushing the wiki.

```sh
./tools/sync-wiki.sh ../Cava-Packager-2.wiki
git -C ../Cava-Packager-2.wiki diff
```

Citrus Perl, the Strawberry Perl wxPerl fork, and Martha link to this guide from their own documentation.
