#!/bin/perl
#
# fix-6x6.pl <list to fix>
# fix 1..6 numbers in 6x6 lists
# and turn into a json file

use strict;
use warnings;
use utf8;
use open qw(:std :utf8);
use lib '/home/banjo/lib/perl';
use My::File qw{ slurp splat };

my $verbose = 0;
my $debug   = 0;

while ($ARGV[0] =~ m/^\-/) {
	my $arg = shift;
	if ($arg eq '--verbose') {
		$verbose = 1;
	} elsif ($arg eq '--debug'  ) {
		$debug = 1;
	} else {
		die "Got unknown argument '$arg'\n";
	}
}

my $out = '';
for my $file (@ARGV) {
	my ($sect, $subsect, $item) = (0, 0, 0); # track 
	my $got_title = 0;  # we have our title
	my $need_desc = 0;  # now we need the multi-line description
	my $got_descr = 0;  # we have our description
	my $first_sec = 0;  # this is the first section
	my $need_subs = 0;  # we need new subsection header
	my $is_block  = 0;  # inside a d66Block (6 lines of 6 items delimited by •)

	$out = '';
	my $t = slurp($file);
	my $ln = 0;
	px("{\n");
	for my $l (split /\n/, $t) {
		$ln++;

		# clean ups
		$l =~ s{[\#\=\*]}{}g;
		$l =~ s{^\s*}{};
		$l =~ s{\`}{}g;
		$l =~ s{\s*$}{};
		$l =~ s{\/\/}{}g;
		$l =~ s{–}{-}g;
		$l =~ s{"}{\\"}g;
		$l =~ s{\s\s+}{ }g;
		$l =~ s{^[\s\-\•]+}{}g;
		next if ($l =~ m{^\s*$} and not $need_desc);
	
		# Title
		unless ($got_title) {
			debug("TITLE: $l\n");
			px("  \"title\": \"$l\",\n");
			$got_title = $l;
			$need_desc = 1;
			next;
		}
	
		# description
		if ($need_desc) {
			debug("DESCRIPTION: '$l' -");
			if ($l =~ m{^\s*1\D}) {
				debug("NO TITLE\n"); # No Title & Description Block
				$out = '';
				$sect = $got_title;
				px("{\n  \"sections\": {\n    \"$sect\": {\n");
				$need_desc = 0;
				$first_sec = 0;
				$need_subs = 1;
			} elsif ($l =~ m{^\s*$} and $got_descr) { # End of description!!
				debug("-> END DESC\n");
				$need_desc = 0;
				$first_sec = 1;
				px("\",\n  \"sections\": {");
				next;
			} elsif ($got_descr) { # we got a line of description, there may be more
				debug("-> GOT SOME DESC\n");
				px(" $l");
				next;
			} elsif ($l =~ m{^\s*$}) { # haven't got description yet
				debug("SKIP EMPTY LINE\n");
				next;
			} else { # Yes we are reading a description block
				debug("-> START DESC\n");
				px("  \"description\": \"$l");
				$got_descr = 1;
				next;
			}
		}
	
		# section
		unless ($sect) {
			debug("SECTION: $l\n");
			die "[$file:$ln] Unexpected digit : '$l'\n"
			 if $l =~ m{^\d};
			my $c = ($first_sec == 1) ? '' : ',';
			px("$c\n    \"$l\": {\n");
			$sect = $l;
			debug("SECT = $sect\n");
			$need_subs = 1;
			$first_sec = 0;
			next;
		}

		# is it a Block
		if ($need_subs and $l =~ m/^.+? • .+? • .+? • .+? • .+? • .+$/) {
			debug("STARTBLOCK: $l\n");
			$need_subs = 0;
			$is_block = 1;
			px( "      \"d66block\": [\n");
		}
	
		# we are in a Block
		if ($is_block) {
			die "[$file:$ln] expected d66block line: '$l'"
			  unless ($l =~ m/^.+? • .+? • .+? • .+? • .+? • .+$/);
			debug("DOBLOCK: $l\n");

			my $i = 0;
			for my $x (split(/\s+\•\s+/, $l)) {
				$i++;
				my $cc = ($is_block == 6 and $i == 6)? '' : ',';
				px( "        \"$x\"$cc\n");
			}
			$is_block++;
	
			if ($is_block > 6) {
				px( "      ]\n    }");
				$is_block = 0;
				$sect = 0;
			}
			next;
		}
	
		# subsection
		if ($need_subs) {
			debug("SUBSECT: '$l'\n");
			$subsect++;
			die "[$file:$ln] Too many subsections: '$got_title : $sect'"
			  if $subsect > 6;
			die "[$file:$ln] expected digit $subsect: '$l'"
			 unless $l =~ s{^\s*$subsect\.?\s*}{};
			if ($subsect == 1) {
				px( "      \"subsections\": [\n");
			}
			px("        {\n"
			 . "          \"name\": \"$l\",\n"
			 . "          \"items\": [\n");
			$need_subs = 0;
			next;
		}
	
		# items
		{
			debug("ITEM: $l\n");
			$item++;
			die "[$file:$ln] Too many items '$got_title : $sect $subsect'"
			  if $item > 6;		
			die "[$file:$ln] expected digit $item: '$l'"
			  unless $l =~ s{^\s*$item[\.\,\:\)]*\s*}{};
			my $c = ($item < 6) ? ',' : '';
			px("            \"$l\"$c\n");
		}
	
		# end items
		if ($item == 6) {
			$item = 0;
			if ($subsect == 6) {
				$subsect = 0;
				$sect = 0;
				px("          ]\n        }\n      ]\n    }");
			} else {
				px("          ]\n        },\n");
				$need_subs = 1;
			}
		}
	}
	
	px("\n  }\n}\n");
	
	$file =~ s{\.\w+$}{.json};
	splat($file, $out);
}

sub px {
	my $t = shift;
	print $t if $verbose;
	$out .= $t;
}

sub debug {
	my $t = shift;
	print $t if $debug;
}

# thankyouverymuchgoodnight
exit 0;

