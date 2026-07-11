filtlong 0.3.1-r1

Purpose:
  Filtlong filters Nanopore and PacBio long reads by length and quality. It can
  use FASTQ qualities directly or an optional assembly/short-read reference for
  k-mer based quality scoring, then writes the retained reads to stdout.

Usage:
  taf-filtlong filtlong --version
  taf-filtlong filtlong --help
  taf-filtlong filtlong --min_length 1kb --keep_percent 90 reads.fastq.gz > filtered.fastq
  taf-filtlong filtlong --assembly assembly.fa --trim --split 500 reads.fastq.gz > filtered.fastq
  taf-filtlong filtlong -1 short_R1.fq.gz -2 short_R2.fq.gz reads.fastq.gz > filtered.fastq

Common workflows:
  taf-filtlong filtlong --min_length 1000 --target_bases 500mb reads.fastq.gz > best.fastq
  taf-filtlong filtlong --min_mean_q 90 --min_length 1kb reads.fastq.gz > high_quality.fastq
  taf-filtlong filtlong --assembly contigs.fa --trim --split 1kb reads.fa > trimmed.fa

Packaged command:
  filtlong   Upstream Filtlong CLI built from tag v0.3.1.

Command-mode note:
  Prefer explicit command-mode calls such as:
    taf-filtlong filtlong --min_length 1kb reads.fastq.gz > filtered.fastq
  Option-leading shorthand also works for the default command:
    taf-filtlong -- --help

Inputs:
  long reads FASTQ     Primary Nanopore/PacBio input; gzip-compressed FASTQ is supported.
  long reads FASTA     Allowed only when an external reference is provided.
  assembly FASTA       Optional reference through --assembly.
  short-read FASTQ     Optional reference through -1/--short_1 and -2/--short_2.

Key outputs:
  stdout FASTQ/FASTA   Filtered reads in the same broad format as the accepted input.
  stderr log           Progress, scoring, and verbose read-level details.

Platform and resources:
  This app builds Filtlong from source for native linux/amd64 and linux/arm64.
  It requires no bundled database, network service, GPU, MPI runtime, or license
  server. Memory use depends on read count, read length, and external reference
  size, especially for k-mer reference scoring.

Boundaries:
  This app packages the upstream Filtlong CLI only. It does not bundle long-read
  basecalling, aligners, assemblies, short-read data, plotting notebooks, or
  downstream QC reports.
  External reference scoring can be useful, but upstream warns that incomplete
  or biologically mismatched short-read references can incorrectly penalize real
  long-read sequence.

Detailed documentation:
  https://github.com/rrwick/Filtlong
  https://github.com/rrwick/Filtlong/tree/v0.3.1

Wrapper options:
  taf-filtlong --help       Show this TAFFISH help.
  taf-filtlong --version    Show TAFFISH wrapper version.
  taf-filtlong --compile    Compile the TAFFISH wrapper.
  taf-filtlong -- --help    Pass option-leading arguments to the default command.
