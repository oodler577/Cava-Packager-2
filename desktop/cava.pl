use strict;
use warnings;
use Wx;

use File::Basename ();
use File::Spec;
use File::Temp ();
use FindBin;
use JSON::PP ();
use POSIX ();

package Cava::Desktop;
use base 'Wx::App';
use Wx qw(:everything);
use Wx::Event qw(EVT_BUTTON EVT_CLOSE EVT_TIMER);

sub OnInit {
    my ($self) = @_;
    my $frame = Wx::Frame->new(undef, wxID_ANY, 'Cava Packager 2', wxDefaultPosition, [850, 590]);
    my $panel = Wx::Panel->new($frame);
    my $layout = Wx::BoxSizer->new(wxVERTICAL);
    my $fields = Wx::FlexGridSizer->new(0, 3, 8, 8);
    $fields->AddGrowableCol(1);
    my @fields = (
        ['runtime', 'Target Citrus runtime', 'directory'],
        ['application', 'Application folder', 'directory'],
        ['entry', 'Entry script relative to application folder', 'entry'],
        ['output', 'Output folder', 'directory'],
        ['name', 'Application name'],
        ['version', 'Application version'],
        ['id', 'Installer ID (for example com.example.myapp)'],
    );
    my %control;
    my @buttons;
    for my $field (@fields) {
        my ($key, $label, $picker) = @$field;
        $fields->Add(Wx::StaticText->new($panel, wxID_ANY, $label), 0, wxALIGN_CENTER_VERTICAL);
        my $text = $control{$key} = Wx::TextCtrl->new($panel, wxID_ANY, '');
        $fields->Add($text, 1, wxEXPAND);
        if ($picker) {
            my $button = Wx::Button->new($panel, wxID_ANY, 'Browse...');
            push @buttons, $button;
            $fields->Add($button, 0);
            EVT_BUTTON($self, $button, sub {
                if ($picker eq 'directory') {
                    my $dialog = Wx::DirDialog->new($frame, $label, $text->GetValue,
                        wxDD_DEFAULT_STYLE | wxDD_DIR_MUST_EXIST);
                    $text->SetValue($dialog->GetPath) if $dialog->ShowModal == wxID_OK;
                    $dialog->Destroy;
                    return;
                }
                my $root = $control{application}->GetValue;
                my $dialog = Wx::FileDialog->new($frame, $label, $root, '', 'Perl scripts (*.pl)|*.pl',
                    wxFD_OPEN | wxFD_FILE_MUST_EXIST);
                if ($dialog->ShowModal == wxID_OK) {
                    my $relative = File::Spec->abs2rel($dialog->GetPath, $root);
                    $relative =~ tr{\\}{/};
                    $text->SetValue($relative);
                }
                $dialog->Destroy;
            });
        } else {
            $fields->Add(0, 0);
        }
    }
    $control{version}->SetValue('1.0.0');
    $layout->Add($fields, 0, wxEXPAND | wxALL, 12);
    my $actions = Wx::BoxSizer->new(wxHORIZONTAL);
    $layout->Add($actions, 0, wxLEFT | wxRIGHT | wxBOTTOM, 12);
    my $log = Wx::TextCtrl->new($panel, wxID_ANY, '', wxDefaultPosition, wxDefaultSize,
        wxTE_MULTILINE | wxTE_READONLY);
    $layout->Add($log, 1, wxEXPAND | wxLEFT | wxRIGHT | wxBOTTOM, 12);
    $panel->SetSizer($layout);
    my $timer = Wx::Timer->new($self, wxID_ANY);
    my ($project_path, $pid, $snapshot, $log_path, $built_exe);
    my $json = JSON::PP->new->utf8->canonical->pretty;
    my $read = sub {
        my ($path) = @_;
        open my $file, '<:raw', $path or die "Read $path: $!\n";
        return do { local $/; <$file> } // '';
    };
    my $values = sub {
        return {format => 1, map { $_ => $control{$_}->GetValue } keys %control};
    };
    my $write = sub {
        my ($file, $data) = @_;
        binmode $file, ':raw' or die "Set project encoding: $!\n";
        print {$file} $json->encode($data) or die "Write project: $!\n";
        close $file or die "Close project: $!\n";
    };
    my $add_action = sub {
        my ($label, $handler) = @_;
        my $button = Wx::Button->new($panel, wxID_ANY, $label);
        $actions->Add($button, 0, wxRIGHT, 6);
        push @buttons, $button;
        EVT_BUTTON($self, $button, sub {
            eval { $handler->(); 1 } or Wx::MessageBox("$@", 'Cava Packager 2', wxOK | wxICON_ERROR, $frame);
        });
    };
    $add_action->('Open Project...', sub {
        my $dialog = Wx::FileDialog->new($frame, 'Open project', '', '', 'Cava projects (*.json)|*.json',
            wxFD_OPEN | wxFD_FILE_MUST_EXIST);
        my $path = $dialog->ShowModal == wxID_OK ? $dialog->GetPath : undef;
        $dialog->Destroy;
        return unless defined $path;
        my $project = $json->decode($read->($path));
        die "Expected a Cava desktop project, version 1\n"
            unless ref($project) eq 'HASH' && ($project->{format} // '') eq '1';
        $control{$_}->SetValue($project->{$_} // '') for keys %control;
        $project_path = $path;
        undef $built_exe;
        $frame->SetTitle("Cava Packager 2 - $path");
    });
    $add_action->('Save Project...', sub {
        my $dialog = Wx::FileDialog->new($frame, 'Save project', '',
            defined $project_path ? File::Basename::basename($project_path) : 'project.json',
            'Cava projects (*.json)|*.json', wxFD_SAVE | wxFD_OVERWRITE_PROMPT);
        my $path = $dialog->ShowModal == wxID_OK ? $dialog->GetPath : undef;
        $dialog->Destroy;
        return unless defined $path;
        my ($file, $temp) = File::Temp::tempfile(DIR => File::Basename::dirname($path), UNLINK => 1);
        $write->($file, $values->());
        rename $temp, $path or die "Save $path: $!\n";
        $project_path = $path;
        $frame->SetTitle("Cava Packager 2 - $path");
    });
    my $start = sub {
        my ($operation) = @_;
        undef $built_exe if $operation eq 'build';
        my ($file, $temp) = File::Temp::tempfile(UNLINK => 1);
        $write->($file, $values->());
        my ($report, $path) = File::Temp::tempfile(UNLINK => 1);
        close $report or die "Close temporary log: $!\n";
        my $perl = File::Spec->catfile(File::Basename::dirname($^X), 'perl.exe');
        my $worker = File::Spec->catfile($FindBin::Bin, '..', 'tools', 'build-desktop-project.pl');
        local %ENV = %ENV;
        delete @ENV{qw(PERL5LIB PERLLIB PERL5OPT PERL_LOCAL_LIB_ROOT)};
        my $child = system 1, $perl, '-f', $worker, $operation, $temp, $path;
        die "Could not start the build process: $!\n" if $child <= 0;
        ($pid, $snapshot, $log_path) = ($child, $temp, $path);
        $_->Disable for (@buttons, values %control);
        $log->SetValue("Running $operation. Close the application window when you finish testing.\n");
        $timer->Start(300);
    };
    $add_action->('Test Source', sub { $start->('test') });
    $add_action->('Build ZIP and Installer', sub { $start->('build') });
    $add_action->('Run Built EXE', sub {
        die "Build this project first.\n" unless defined $built_exe && -f $built_exe;
        die "Could not launch $built_exe: $!\n" if system(1, $built_exe) <= 0;
    });
    $add_action->('Open Output', sub {
        my $path = $control{output}->GetValue;
        die "Choose an existing output folder.\n" unless -d $path;
        my $explorer = File::Spec->catfile($ENV{SystemRoot}, 'explorer.exe');
        system 1, $explorer, $path;
    });
    EVT_TIMER($self, $timer->GetId, sub {
        my $done = waitpid($pid, POSIX::WNOHANG());
        my $status = $?;
        my $contents = eval { $read->($log_path) } // '';
        if ($done != 0) {
            $timer->Stop;
            $contents .= $done > 0 && !$status ? "\nFinished successfully.\n" : "\nOperation failed.\n";
            $built_exe = $1 if $done > 0 && !$status && $contents =~ /^EXE: (.+?)\r?$/m;
            unlink $snapshot, $log_path;
            undef $pid;
            $_->Enable for (@buttons, values %control);
        }
        if (length $contents && $contents ne $log->GetValue) {
            $log->ChangeValue($contents);
            $log->ShowPosition($log->GetLastPosition);
        }
    });
    EVT_CLOSE($frame, sub {
        my (undef, $event) = @_;
        if (defined $pid && $event->CanVeto) {
            $event->Veto;
            Wx::MessageBox('Wait for the current operation to finish before closing Cava.',
                'Cava Packager 2', wxOK | wxICON_INFORMATION, $frame);
            return;
        }
        $event->Skip;
    });
    $frame->Show;
    return 1;
}

package main;
Cava::Desktop->new->MainLoop;
