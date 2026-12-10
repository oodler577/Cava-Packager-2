# Cava Packager 2 toolkit preview

This preview contains the recovery project's command-line packaging toolkit for modern Citrus Perl on Windows x64. The toolkit uses Citrus's launcher template with a private Perl runtime to produce an application folder that can be distributed as a ZIP or compiled into an installer.

- **Toolkit ZIP** — unpack it and run `tools/stage-citrus-app.pl` with Perl. It includes the documentation, example source, and an Inno Setup example script. Obtain a matching Citrus runtime separately.
- **Demo ZIPs** — portable copies of the wxPerl sample application, each with its own Citrus runtime. Extract and run `perl/bin/app.exe`.
- **Demo Setup executables** — per-user Inno Setup installers for the same sample application. Install and open **Citrus Sample** from the Start menu.
- **SHA256SUMS.txt** — SHA-256 digests of the five downloads.

Choose either Perl 5.42.3 or 5.44.0 for the demo. The demo ZIP and Setup for a given Perl version come from the same staged application. The original Cava GUI and compiler remain available through the historical archive links documented in the recovery project.

[Modern packaging and verification guide](https://github.com/oodler577/Cava-Packager-2/wiki/Modern-Citrus-Application-Packaging) · [Citrus Perl 2 runtime preview](https://github.com/oodler577/Citrus-Perl-2/releases/tag/v0.1.0-runtime-preview.1) · [Original Cava release provenance](https://github.com/oodler577/Cava-Packager-2/wiki/Release-Provenance)
