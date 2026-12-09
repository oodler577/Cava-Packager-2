# Release provenance

Mark Dootson's Cava Packager assembled Perl applications, their Perl runtime, native libraries, and application resources for distribution. It was available for Windows, Linux, and Mac OS X. The surviving evidence here consists of original release links, verified Windows installers, and historical documentation. No original Cava source repository, revision history, or upstream Git or SVN tags have been recovered. Dootson discussed a prospective open-source Citrus Packager in 2012. The recovered Citrus Perl source has a Citrus::Packager stub and a separate, documented Citrus Utilities workflow. [Dootson's account](https://binaryperl.blogspot.com/2011/) · [Citrus Packager discussion](https://groups.google.com/g/citrus-perl/c/QYC4qH3OSks) · [Citrus source overview](https://github.com/oodler577/Citrus-Perl-2/wiki/History-and-Architecture)

## Windows 2.0.80

The files below were downloaded on the DC VM and hashed on December 9, 2026. Both SHA-1 digests, encoded in base32, matched the Internet Archive CDX records. The digest records archive integrity for the recovered bytes. The two installers identify as Inno Setup PE32 GUI executables. The x86 setup stubs are distinct from the target architecture identified by each release filename. [Internet Archive CDX index](https://web.archive.org/cdx/search/cdx?url=www.cavapackager.com/download/*&output=json&filter=statuscode:200&collapse=digest)

| Target | Wayback capture UTC | Bytes | Archive SHA-1 in base32 |
| --- | --- | ---: | --- |
| [Windows x64](https://web.archive.org/web/20161010135143id_/http://www.cavapackager.com/download/release-2.0.80/cava-packager-msw-x64-2-0-80.exe) | 2016-10-10 13:51:43 | 12,941,215 | `VQLHOXG45K45QH6TPJ6RY6ZEW7WDRXDZ` |
| [Windows x86](https://web.archive.org/web/20161010135158id_/http://www.cavapackager.com/download/release-2.0.80/cava-packager-msw-x86-2-0-80.exe) | 2016-10-10 13:51:58 | 12,585,210 | `CJGUU4DKEHX4L64NLEO6JVK7PIKOA5WP` |

[SHA-256 checksums](https://github.com/oodler577/Cava-Packager-2/blob/main/SHA256SUMS.txt) are available for both files. On Linux, save the downloads with their original names and run `sha256sum -c SHA256SUMS.txt` in the same directory. In PowerShell, run `Get-FileHash -Algorithm SHA256 .\cava-packager-msw-x64-2-0-80.exe` or the equivalent x86 filename and compare the result.

## Linux and macOS

The original download page listed the files below. The Wayback availability check returned no capture for these exact download URLs. Keep these filenames as leads if another archive or an original copy surfaces. Record its origin and checksum before testing. Linux and Mac OS X were working delivery targets in Johan Vromans's account. [Archived download page](https://web.archive.org/web/20140925071422/http://www.cavapackager.com/download.html) · [Vromans's account](https://www.mail-archive.com/par@perl.org/msg06000.html)

| Target | Original filename |
| --- | --- |
| Linux x86, 2.0.81 | `cava-packager-linux-x86-2-0-81` |
| Linux x86_64, 2.0.81 | `cava-packager-linux-x86_64-2-0-81` |
| Linux RHEL 3/4 x86, 2.0.80 | `cava-packager-el3-linux-x86-2-0-80` |
| Mac OS X Universal, 2.0.80 | `cava_packager-osx-uni-2-0-80.dmg` |

## Original documentation and terms

The archived user guide and support threads provide the historical workflow. The archived Cava license grants use for packaging and distributing one's own applications and contains restrictions covering alteration and use to create an equivalent packager. The repository publishes recovery notes and links to the original archive. The original executables and software remain subject to their own terms. [User guide](https://web.archive.org/web/20161025035158/http://www.cavapackager.com:80/appdocs/contents.htm) · [License](https://web.archive.org/web/20160920200752/http://www.cavapackager.com:80/appdocs/license-license.htm) · [Cava support archive](https://groups.google.com/g/cava-packager)
