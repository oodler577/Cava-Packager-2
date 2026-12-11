#!/usr/bin/env perl
use strict;
use warnings;
use File::Spec;
use File::Temp qw(tempdir);
use FindBin;
use JSON::PP qw(decode_json);

my ($action, $project_path, $log) = @ARGV;
die "Usage: $0 test|build PROJECT.json LOG\n"
    unless @ARGV == 3 && $action =~ /\A(?:test|build)\z/;
open STDOUT, '>:raw', $log or die "Write log $log: $!\n";
open STDERR, '>&', \*STDOUT or die "Redirect errors: $!\n";
$| = 1;
open my $project_file, '<:raw', $project_path or die "Read project: $!\n";
my $project = decode_json(do { local $/; <$project_file> });
close $project_file or die "Close project: $!\n";
die "Expected a Cava desktop project, version 1\n"
    unless ref($project) eq 'HASH' && ($project->{format} // '') eq '1';

my ($runtime, $app, $entry, $output, $name, $version, $id) =
    @{$project}{qw(runtime application entry output name version id)};
for ($runtime, $app, $output) {
    die "Use absolute runtime, application and output paths\n"
        unless defined && File::Spec->file_name_is_absolute($_);
}
my ($entry_name) = ($entry // '') =~ m{\A(?:[A-Za-z0-9_-]+(?:[.][A-Za-z0-9_-]+)*/)*([A-Za-z0-9_-]+)[.]pl\z};
die "Choose a relative .pl entry path using letters, digits, underscores or hyphens\n"
    unless defined $entry_name;
die "Use a name of up to 64 letters, digits, spaces, dots, underscores or hyphens\n"
    unless ($name // '') =~ /\A[A-Za-z0-9](?:[A-Za-z0-9 ._-]{0,62}[A-Za-z0-9_-])?\z/;
die "Use a numeric version such as 1.0.0\n"
    unless ($version // '') =~ /\A[0-9]+(?:[.][0-9]+){0,3}\z/;
die "Use a unique installer ID such as com.example.myapp, and keep it for upgrades\n"
    unless ($id // '') =~ /\A[A-Za-z0-9_-]+(?:[.][A-Za-z0-9_-]+)+\z/;
my $perl = File::Spec->catfile($runtime, 'perl', 'bin', 'perl.exe');
my $script = File::Spec->catfile($app, split m{/}, $entry);
die "Could not find Citrus Perl at $perl\n" unless -f $perl;
die "Could not find the entry script at $script\n" unless -f $script;

delete @ENV{qw(PERL5LIB PERLLIB PERL5OPT PERL_LOCAL_LIB_ROOT)};
if ($action eq 'test') {
    chdir $app or die "Open application folder: $!\n";
    run($perl, '-f', $script);
    print "Source application exited successfully.\n";
    exit;
}

die "Choose an existing output folder\n" unless -d $output;
my $build_name = "$entry_name-$version";
my $stage = File::Spec->catdir($output, $build_name);
my $zip = File::Spec->catfile($output, "$build_name-portable.zip");
my $setup = File::Spec->catfile($output, "$build_name-Setup.exe");
for ($stage, $zip, $setup) {
    die "Output already exists: $_\n" if -e $_ || -l $_;
}
my $compiler = File::Spec->catfile($FindBin::Bin, '..', 'inno', 'ISCC.exe');
unless (-f $compiler) {
    require File::Basename;
    $compiler = File::Spec->catfile(File::Basename::dirname($^X), '..', '..', 'inno', 'ISCC.exe');
}
die "Bundled Inno Setup compiler is missing: $compiler\n" unless -f $compiler;
my $tar = File::Spec->catfile($ENV{SystemRoot}, 'System32', 'tar.exe');
my $work = tempdir('.cava-build-XXXXXXXX', DIR => $output, CLEANUP => 1);
my $stage_work = File::Spec->catdir($work, $build_name);
my $zip_work = File::Spec->catfile($work, "$build_name-portable.zip");
my $setup_work = File::Spec->catfile($work, "$build_name-Setup.exe");
run($perl, File::Spec->catfile($FindBin::Bin, 'stage-citrus-app.pl'),
    $runtime, $app, $entry, $stage_work);
run($tar, '-a', '-cf', $zip_work, '-C', $work, $build_name);
run($compiler, "/DStageDir=$stage_work", "/DProjectId=$id", "/DProjectName=$name",
    "/DProjectVersion=$version", "/DEntryName=$entry_name", "/O$work",
    "/F$build_name-Setup", File::Spec->catfile($FindBin::Bin, '..', 'desktop', 'application.iss'));
for my $pair ([$stage_work, $stage], [$zip_work, $zip], [$setup_work, $setup]) {
    my ($from, $to) = @$pair;
    die "Output already exists: $to\n" if -e $to || -l $to;
    rename $from, $to or die "Publish $to: $!\n";
}
print "EXE: $stage\\perl\\bin\\$entry_name.exe\nZIP: $zip\nInstaller: $setup\n";

sub run {
    my ($program, @arguments) = @_;
    print "$program\n";
    system { $program } $program, @arguments;
    die "Could not launch $program: $!\n" if $? == -1;
    die "$program failed with status $?\n" if $?;
}
