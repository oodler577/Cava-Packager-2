#!/usr/bin/env perl
use strict;
use warnings;
use Cwd qw(abs_path);
use File::Copy qw(copy);
use File::Find qw(find);
use File::Path qw(make_path);
use File::Spec;
use File::Temp qw(tempdir);

@ARGV == 4 or die "Usage: $0 RUNTIME_DIR APP_DIR ENTRY_SCRIPT NEW_OUTPUT_DIR\n";
my ($runtime, $app, $entry, $output) = @ARGV;

$runtime = abs_path($runtime) or die "Runtime directory does not exist\n";
$app = abs_path($app) or die "Application directory does not exist\n";
die "Runtime and application inputs must be directories\n"
    unless -d $runtime && -d $app;

# The Citrus launcher stores a short ASCII path relative to the Perl root.
die "Use an ASCII relative entry path such as app.pl or bin/app.pl\n"
    unless $entry =~ m{\A[A-Za-z0-9_-]+(?:[.][A-Za-z0-9_-]+)*(?:/[A-Za-z0-9_-]+(?:[.][A-Za-z0-9_-]+)*)*\z};
my ($name) = $entry =~ m{(?:\A|/)([A-Za-z0-9_-]+)[.]pl\z};
die "The entry script must have a .pl filename using letters, digits, _ or -\n"
    unless defined $name;
die "The application entry script does not exist: $entry\n"
    unless -f File::Spec->catfile($app, split m{/}, $entry);

$output = File::Spec->rel2abs($output);
my ($volume, $parent, $leaf) = File::Spec->splitpath($output);
die "Supply a new output directory without a trailing slash\n" unless length $leaf;
$parent = abs_path(File::Spec->catpath($volume, $parent, ''))
    or die "The parent of the output directory must already exist\n";
$output = File::Spec->catfile($parent, $leaf);
die "The output already exists: $output\n" if -e $output || -l $output;
for my $input ($runtime, $app) {
    my $relative = File::Spec->abs2rel($parent, $input);
    die "Keep the output outside the two input directories\n"
        unless File::Spec->file_name_is_absolute($relative)
            || $relative =~ m{\A[.][.](?:[\\/]|$)};
}

my $perl = File::Spec->catdir($runtime, 'perl');
my $templates = File::Spec->catdir($runtime, 'launcher-templates');
my $licenses = File::Spec->catdir($runtime, 'licenses');
die "Expected an extracted Citrus Windows runtime with licenses and launcher templates\n"
    unless -f File::Spec->catfile($perl, 'bin', 'perl.exe')
        && -d $licenses;

my $template = File::Spec->catfile($templates, 'citrusexec.exe');
open my $input, '<:raw', $template or die "Read $template: $!\n";
my $launcher = do { local $/; <$input> };
close $input or die "Close $template: $!\n";

# Windows PE32+ header. Make the generated application a GUI executable.
my $pe = length($launcher) >= 64 ? unpack('V', substr($launcher, 60, 4)) : 0;
die "Expected a Windows x64 Citrus launcher template\n"
    unless $pe >= 64 && length($launcher) >= $pe + 94
        && substr($launcher, 0, 2) eq 'MZ'
        && substr($launcher, $pe, 6) eq "PE\0\0\x64\x86"
        && unpack('v', substr($launcher, $pe + 20, 2)) >= 70
        && unpack('v', substr($launcher, $pe + 24, 2)) == 0x20b
        && unpack('v', substr($launcher, $pe + 92, 2)) == 3;
substr($launcher, $pe + 92, 2) = pack('v', 2);

# The two fixed fields and the flag values come from Citrus Perl's citrusexec/main.c.
my @fields = (
    ['CITRUSRELATIVESCRIPT' x 6, '/apps/application/' . $entry],
    ['CITRUSRUNTIMEFLAGS' x 2, '' . (2 | 4 | 8)],
);
for my $field (@fields) {
    my ($marker, $value) = @$field;
    my $offset = index($launcher, $marker . "\0");
    die "The Citrus launcher template does not have the expected fields\n"
        if $offset < 0 || index($launcher, $marker . "\0", $offset + 1) >= 0
            || length($value) > length($marker);
    substr($launcher, $offset, length($marker)) = pack('a' . length($marker), $value);
}

my $stage = tempdir('.citrus-stage-XXXXXXXX', DIR => $parent, CLEANUP => 1);
copy_tree($perl, File::Spec->catdir($stage, 'perl'));
copy_tree($licenses, File::Spec->catdir($stage, 'licenses'));

my $application = File::Spec->catdir($stage, 'perl', 'apps', 'application');
my $executable = File::Spec->catfile($stage, 'perl', 'bin', "$name.exe");
die "The application directory or launcher collides with a runtime file\n"
    if -e $application || -e $executable;
copy_tree($app, $application);

my $helper_bin = File::Spec->catdir($stage, 'perl', 'vendor', 'bin');
make_path($helper_bin);
my $helper = File::Spec->catfile($templates, 'cpwinhelper.exe');
my $helper_target = File::Spec->catfile($helper_bin, 'cpwinhelper.exe');
# Some runtime bundles already include the helper for their own Utilities launcher.
copy($helper, $helper_target) or die "Copy $helper: $!\n" unless -f $helper_target;

open my $launcher_file, '>:raw', $executable or die "Write $executable: $!\n";
print {$launcher_file} $launcher or die "Write $executable: $!\n";
close $launcher_file or die "Close $executable: $!\n";

die "The output already exists: $output\n" if -e $output || -l $output;
chmod(0777 & ~umask(), $stage) or die "Set permissions on $stage: $!\n";
rename $stage, $output or die "Publish $output: $!\n";
print File::Spec->catfile($output, 'perl', 'bin', "$name.exe"), "\n";

sub copy_tree {
    my ($source, $destination) = @_;
    find({
        no_chdir => 1,
        wanted => sub {
            my $from = $File::Find::name;
            my $to = File::Spec->catfile($destination, File::Spec->abs2rel($from, $source));
            die "Unsupported symbolic link: $from\n" if -l $from;
            if (-d $from) {
                make_path($to);
            } elsif (-f $from) {
                copy($from, $to) or die "Copy $from: $!\n";
            } else {
                die "Unsupported file type: $from\n";
            }
        },
    }, $source);
}
