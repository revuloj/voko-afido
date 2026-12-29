#!/usr/bin/perl

use strict; use warnings;
use utf8; use open ':std', ':encoding(UTF-8)';
use Test::More;
use File::Temp qw(tempdir);

use lib('./bin');
use process;

my $dir = tempdir(CLEANUP => 1);
my $art = "$dir/test.xml";
my $msg = "$dir/shanghoj.msg";
process::write_file('>', $art, <<'XML');
<vortaro>
<art mrk="$Id$"/>
<!--
$Log$
-->
</vortaro>
XML

process::write_file('>', $msg, 'A--B: nova artikolo');
ok(process::init_ver($art, $msg), 'unua versio');
is(system('rxp', '-s', $art), 0, 'valida XML post init_ver');
like(process::read_file($art), qr/A- -B: nova artikolo/, 'du streketoj en la nomo');

my $shg = 'A-B: ŝanĝo --- ekzemplo --> fino';
process::write_file('>', $msg, $shg);
ok(process::incr_ver($art, $msg), 'sekva versio');
is(system('rxp', '-s', $art), 0, 'valida XML post incr_ver');
like(process::read_file($art), qr/A-B: ŝanĝo - - - ekzemplo - -> fino/,
    'nek tri streketoj nek fino de komento en la priskribo');
is(process::read_file($msg), $shg, 'la mesaĝo por Git restas senŝanĝa');

done_testing();
