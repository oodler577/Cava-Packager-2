# Recovery log

## December 9, 2026 — Windows 2.0.80

Both archived Windows installers were downloaded on the DC VM. Their SHA-256 hashes and matching Wayback CDX SHA-1 values are recorded in [release provenance](https://github.com/oodler577/Cava-Packager-2/wiki/Release-Provenance).

The Windows x64 installer completed under Wine 9.0 and Xvfb in a fresh 64-bit Wine prefix on the Linux DC VM. The container had networking disabled and read-only installer inputs. Inno Setup reported success. The installed `cavapackager.exe` appeared in Wine's process list. The original `cavaconsole.exe --version` returned `2.0.80`. Its help confirmed that it can scan, build, make archives, and invoke installer generation for a project that already exists.

The installation contained bundled wxWidgets 2.8 DLLs for Cava's own interface, an Inno Setup compiler, help including the 2.0.80 release notes, and Cava Perl utility modules. These files come from the installed product. The recovery has found no upstream Cava source tree or source-control history. The program emitted a legacy Windows version warning under Wine. The x86 Cava installer has been checksum-verified.

A completed native Windows packaging run and a clean recipient install remain to be demonstrated. The [workflow guide](https://github.com/oodler577/Cava-Packager-2/wiki/Citrus-Perl-and-Cava) explains the first application test, the historical runtime candidates, and the output to capture. Linux and Mac OS X installers are still recovery leads.

## Keep repository and wiki pages in sync

Treat `README.md` and the pages in `docs/` on `current` as the editable copies. Run the following from the repository root with an existing checkout of the Cava wiki. Review its diff before committing and pushing the wiki.

```sh
./tools/sync-wiki.sh ../Cava-Packager-2.wiki
git -C ../Cava-Packager-2.wiki diff
```

Citrus Perl, the Strawberry Perl wxPerl fork, and Martha link to this guide from their own documentation.
