use strict;
use warnings;
use File::Spec;
use FindBin qw($Bin);
use Wx qw(wxDefaultPosition);
use Wx::Event qw(EVT_BUTTON);

$| = 1;

my $resource_dir = File::Spec->catdir($Bin, 'resources');
my $cava_resources = eval { require Cava::Packager; 1 };
Cava::Packager::SetResourcePath($resource_dir) if $cava_resources;

my $read_message = sub {
    my $filename = $cava_resources
        ? Cava::Packager::GetResource('message.txt')
        : File::Spec->catfile($resource_dir, 'message.txt');
    open my $file, '<', $filename or die "Cannot open $filename: $!";
    my $message = <$file>;
    close $file or die "Cannot close $filename: $!";
    chomp $message;
    return $message;
};

{
    package RecoveryApp;
    use base 'Wx::App';

    sub OnInit {
        my ($app) = @_;
        my $frame = Wx::Frame->new(undef, -1, 'Cava recovery example',
            Wx::wxDefaultPosition(), [340, 140]);
        my $button = Wx::Button->new($frame, -1, 'Load bundled message', [16, 12]);
        my $status = Wx::StaticText->new($frame, -1, 'Ready', [16, 50], [295, 24]);

        Wx::Event::EVT_BUTTON($frame, $button, sub {
            my $message = eval { $read_message->() };
            if ($@) {
                warn $@;
                $status->SetLabel('Could not read bundled message');
                return;
            }
            $status->SetLabel($message);
            print qq($message\n);
        });

        $app->SetTopWindow($frame);
        $frame->Show(1);
        return 1;
    }
}

my $app = RecoveryApp->new;
$app->MainLoop;
