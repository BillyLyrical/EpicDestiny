#!/usr/bin/env perl
#
# run-spark-prompts.pl
# Assemble and run Spark prompts in a defined order using local prompt templates.


use strict;
use warnings;
use utf8;
use open qw(:std :utf8);
use lib '/home/banjo/lib/perl';
use My::File qw{ slurp splat };

my $verbose    = 0;
my $debug      = 0;
my $dry_run    = 0;
my $prompt_dir = '.';
my $order_file = '';
my $world_file = '';
my @tables     = ();


my $noslop - <<EOF;
Conversion / Cleanup Rules (De-Slop & Ground):
- Strip out overused RPG/LLM slop words and stock dark-fantasy/sci-fi theatrics: no "void", "abyssal", "ashen", "shadow-", "blood-", "dread", "eldritch", "maw", "fang", "fathomless", "whispering", or "eternal" unless explicitly required by $WORLD and grounded in a concrete detail.
- Replace melodramatic, gothic, or cosmic-edgelord labels with plain, specific, tactile things, people, places, or pressures that fit $WORLD.
- Keep the original spark or function of an entry where possible, but rewrite its phrasing so it sounds lived-in and specific rather than recycled from a generic trope .
- Do not invent ornate lore or purple prose to pad short entries. Keep each item lean, grounded, and ready to use.
EOF



# Default order if no --order file or table args are given
my @default_order = qw(
	World
	Roles
	Ties
	Needs
	Things
	Places
	Foes
	Sides
	Twists
	Rides
	Vibes
	Plot
	Adventure
);

while (@ARGV && $ARGV[0] =~ m/^-/) {
	my $arg = shift @ARGV;
	if ($arg eq '--verbose') {
		$verbose = 1;
	} elsif ($arg eq '--debug') {
		$debug = 1;
	} elsif ($arg eq '--dry-run') {
		$dry_run = 1;
	} elsif ($arg eq '--prompt-dir') {
		$prompt_dir = shift @ARGV // die "--prompt-dir requires a path\n";
	} elsif ($arg eq '--order') {
		$order_file = shift @ARGV // die "--order requires a file path\n";
	} elsif ($arg eq '--world') {
		$world_file = shift @ARGV // die "--world requires a file path\n";
	} else {
		die "Got unknown argument '$arg'\n";
	}
}

# Build ordered list of tables from --order file, CLI args, or default list
if ($order_file) {
	my $raw = slurp($order_file);
	for my $line (split /\n/, $raw) {
		$line =~ s/#.*$//;
		$line =~ s/^\s+//;
		$line =~ s/\s+$//;
		push @tables, $line if length $line;
	}
} elsif (@ARGV) {
	@tables = @ARGV;
} else {
	@tables = @default_order;
}

my $world_text = $world_file ? slurp($world_file) : '';

for my $table_name (@tables) {
	my $tpl_file = prompt_file_for($table_name, $prompt_dir);
	my $prompt   = slurp($tpl_file);

	# Swap placeholders in your prompt files
	$prompt =~ s/\$WORLD\b/$world_text/g;
	$prompt =~ s/\$TABLE\b/$table_name/g;

	debug("TABLE: $table_name -> $tpl_file\n");

	if ($dry_run || $verbose) {
		print "=== PROMPT FOR [$table_name] ($tpl_file) ===\n";
		print "$prompt\n\n";
	}

	next if $dry_run;

	# --- PLACEHOLDER: call your local LLM function here ---
	my $response = call_local_llm($prompt, $table_name);

	# Optional: keep $WORLD updated if this step generated the world seed
	if ($table_name =~ m/^world$/i && $response) {
		$world_text = $response;
	}

	# Optional: save raw output per table
	my $out_file = "out-$table_name.txt";
	$out_file =~ s/\s+/_/g;
	splat($out_file, $response);
}

sub prompt_file_for {
	my ($name, $dir) = @_;
	my $lc = lc($name);

	my $file;
	if ($lc eq 'world') {
		$file = 'Spark-WORLD-prompt.txt';
	} elsif ($lc eq 'plot' || $lc =~ m/plot/) {
		$file = 'Spark-D66PLOT-prompt.txt';
	} elsif ($lc eq 'adventure' || $lc =~ m/adventure|quest/) {
		$file = 'Spark-Adventure-prompt.txt';
	} elsif ($lc =~ m/names|list|bullet/) {
		$file = 'Spark-D66LIST-prompt.txt';
	} else {
		$file = 'Spark-D66TABLE-prompt.txt';
	}

	my $path = "$dir/$file";
	die "Missing prompt file: $path\n" unless -e $path;
	return $path;
}

sub call_local_llm {
	my ($prompt, $table_name) = @_;

	# Replace this stub with your local LLM client / HTTP / CLI call
	# e.g. POST to llama-server or run your local runner script
	die "call_local_llm() is not wired up yet for '$table_name'\n";
}

sub debug {
	my $msg = shift;
	print $msg if $debug;
}

exit 0;
