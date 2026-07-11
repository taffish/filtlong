#!/bin/sh
set -eu

tmp="${1:-/tmp/taf-filtlong-smoke-$$}"
rm -rf "$tmp"
mkdir -p "$tmp"
trap 'rm -rf "$tmp"' EXIT HUP INT TERM
cd "$tmp"

printf '@long_high_quality\nACGTACGTACGTACGTACGT\n+\nIIIIIIIIIIIIIIIIIIII\n@short_read\nACGTAC\n+\nIIIIII\n@long_low_quality\nTTTTTTTTTTTTTTTTTTTT\n+\n!!!!!!!!!!!!!!!!!!!!\n' > reads.fastq
filtlong --min_length 10 --min_mean_q 90 reads.fastq > filtered.fastq 2> filtered.stderr
grep -F '@long_high_quality' filtered.fastq >/dev/null
if grep -F '@short_read' filtered.fastq >/dev/null; then
    echo "short read unexpectedly survived min_length filter" >&2
    exit 1
fi
if grep -F '@long_low_quality' filtered.fastq >/dev/null; then
    echo "low-quality read unexpectedly survived min_mean_q filter" >&2
    exit 1
fi

gzip -c reads.fastq > reads.fastq.gz
filtlong --min_length 10 --min_mean_q 90 reads.fastq.gz > filtered-gz.fastq 2> filtered-gz.stderr
grep -F '@long_high_quality' filtered-gz.fastq >/dev/null

printf '>ref\nACGTACGTACGTACGTACGTACGTACGTACGT\n' > reference.fa
printf '>fasta_hit\nACGTACGTACGTACGTACGTACGTACGTACGT\n' > reads.fa
filtlong --assembly reference.fa --min_length 16 reads.fa > filtered.fa 2> filtered-fa.stderr
grep -F '>fasta_hit' filtered.fa >/dev/null
