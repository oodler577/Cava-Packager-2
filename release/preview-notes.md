# Cava Packager 2 toolkit preview

The Windows desktop application opens from `perl/bin/cava.exe` after extracting a desktop ZIP. It includes its private Citrus runtime and the Inno Setup compiler. Open the desktop guide to create a project, test a script, and build a portable application ZIP and installer. [Desktop guide](https://github.com/oodler577/Cava-Packager-2/wiki/Windows-Desktop).

This preview contains the recovery project's command-line packaging toolkit for modern Citrus Perl on Windows x64. The toolkit uses Citrus's launcher template with a private Perl runtime to produce an application folder that can be distributed as a ZIP or compiled into an installer.

- **Desktop ZIPs** — use `perl/bin/cava.exe` to create, save and build a packaging project. Each desktop ZIP includes its own Perl, Wx, and a copy of the Inno Setup compiler.
- **Toolkit ZIP** — unpack it and run `tools/stage-citrus-app.pl` with Perl. It includes the documentation, example source, an installer recipe, and Inno Setup 6.5.4 under `inno/`. Use `inno/ISCC.exe` to compile the recipe. Obtain a matching Citrus runtime separately.
- **Demo ZIPs** — portable copies of the wxPerl sample application, each with its own Citrus runtime. Extract and run `perl/bin/app.exe`.
- **Demo Setup executables** — per-user Inno Setup installers for the same sample application. Install and open **Citrus Sample** from the Start menu.
- **SHA256SUMS.txt** — SHA-256 digests of the ZIPs and installers.

Choose either Perl 5.42.3 or 5.44.0 for the demo. The demo ZIP and Setup for a given Perl version come from the same staged application. The original Cava GUI and compiler remain available through the historical archive links documented in the recovery project.

[Modern packaging and verification guide](https://github.com/oodler577/Cava-Packager-2/wiki/Modern-Citrus-Application-Packaging) · [Citrus Perl 2 runtime preview](https://github.com/oodler577/Citrus-Perl-2/releases/tag/v0.1.0-runtime-preview.2) · [Original Cava release provenance](https://github.com/oodler577/Cava-Packager-2/wiki/Release-Provenance)

The toolkit includes the Inno Setup compiler and its matching support files from Jordan Russell and Martijn Laan. The bundled license is at `inno/license.txt`. [Inno Setup](https://jrsoftware.org/inno-setup)
