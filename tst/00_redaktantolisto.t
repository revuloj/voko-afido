#!/usr/bin/perl

use strict;
use warnings;
use utf8;
use open ':std', ':encoding(UTF-8)';
use Test::More;
use File::Temp qw(tempdir);
use File::Path qw(make_path);
use File::Copy qw(copy);
use File::Glob qw(bsd_glob);

# Provu ambaŭ poŝtajn vojojn sen servilo kaj sen vera poŝtkesto.
my $home = tempdir(TMPDIR => 1, CLEANUP => 1);
my $bin = "$home/voko-afido/bin";
my $listo = "$home/etc/voko.redaktantoj";
make_path($bin, "$home/etc", "$home/log");
local $ENV{HOME} = $home;
local $ENV{PATH} = "$bin:/usr/bin:/bin";
local $ENV{ADM_USER} = '';
local $ENV{ADM_PASSWORD} = '';

sub skribu {
    my ($nomo, $enhavo) = @_;
    open my $fh, '>', $nomo or die "$nomo: $!";
    print $fh $enhavo;
    close $fh or die "$nomo: $!";
}

copy('bin/prenu_redaktantoliston.sh', "$bin/prenu_redaktantoliston.sh") or die $!;
skribu("$bin/setup_env.sh", "export ADM_URL=/cgi-bin/admin\n");
skribu("$bin/curl", <<'CURL');
#!/bin/bash
while [[ $# -gt 0 ]]; do
    case $1 in
        -o) shift; celo=$1 ;;
        --fail) haltu=jes ;;
    esac
    shift
done
case $respondo in
    404) [[ $haltu ]] && exit 22; echo 404 > "$celo" ;;
    parto) echo 'Parto <p@example.org>' > "$celo"; exit 18 ;;
    malplena) : > "$celo" ;;
    html) echo '<html>Eraro</html>' > "$celo" ;;
    komento) echo '# Malnova <m@example.org>' > "$celo" ;;
    bona) echo 'Nova <n@example.org> <n@example.net>' > "$celo" ;;
esac
CURL
for my $ilo (qw(fetchmail processmail.pl sendmail)) {
    skribu("$bin/$ilo", "#!/bin/bash\ntouch \"\$HOME/posxto\"\n");
}
for my $ilo (qw(curl fetchmail processmail.pl sendmail prenu_redaktantoliston.sh)) {
    chmod 0755, "$bin/$ilo" or die "$ilo: $!";
}

for my $skripto ('bin/afido mail', 'bin/redaktoservo.sh') {
    for my $kazo (qw(404 parto malplena html komento bona)) {
        local $ENV{respondo} = $kazo;
        skribu($listo, "Antaua <a\@example.org>\n");
        unlink "$home/posxto";
        my $rc = system("bash $skripto >/dev/null 2>&1");
        my $bona = $kazo eq 'bona';
        is($rc == 0, $bona, "$skripto, $kazo: elirstato");
        is(!!(-e "$home/posxto"), $bona, "$skripto, $kazo: poŝttraktado");
        open my $fh, '<', $listo or die $!;
        my $enhavo = do { local $/; <$fh> };
        is($enhavo, $bona ? "Nova <n\@example.org> <n\@example.net>\n" : "Antaua <a\@example.org>\n",
           "$skripto, $kazo: enhavo de la listo");
        close $fh;
        is_deeply([bsd_glob("$listo.*")], [], "$skripto, $kazo: neniu provizora dosiero");
    }
}
done_testing();
