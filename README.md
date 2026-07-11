# filtlong

TAFFISH tool app for [Filtlong](https://github.com/rrwick/Filtlong), a
command-line tool for filtering Nanopore and PacBio long reads by read length,
FASTQ quality, and optional reference-based k-mer evidence.

## Package Identity

- App name: `filtlong`
- Command: `taf-filtlong`
- TAFFISH version: `0.3.1-r1`
- App kind: `tool`
- Container image: `ghcr.io/taffish/filtlong:0.3.1-r1`
- Upstream: `rrwick/Filtlong` tag `v0.3.1`
- Runtime source: official GitHub tag source archive, built with `g++` and zlib
- Upstream runtime version: `Filtlong v0.3.1`
- Upstream license: `GPL-3.0-or-later`
- TAFFISH wrapper license: `Apache-2.0`

## What Is Packaged

- `filtlong`: upstream CLI built from the official `v0.3.1` source tag.
- Upstream README and GPL license under `/opt/filtlong/share/doc/filtlong`.
- Runtime libraries needed by the executable: libstdc++ and zlib.
- `gzip` for common compressed FASTQ workflows and smoke coverage.
- A tiny offline smoke fixture at
  `/opt/filtlong/share/testdata/filtlong-smoke.sh`.

The Dockerfile verifies the upstream source archive with SHA256:

```text
09b43a0c9e2c6b40cd29e3025de8ff39302c0b5eabbf660a47c9c26bdf9dd35e
```

## Scope

This app exposes the Filtlong CLI, including:

- FASTQ long-read filtering by length, mean quality, and window quality
- output limiting with `--target_bases` and `--keep_percent`
- optional assembly reference scoring with `--assembly`
- optional short-read reference scoring with `--short_1` and `--short_2`
- read trimming and splitting with `--trim` and `--split`
- unit suffixes for length-like arguments: `k`, `kb`, `m`, `mb`, `g`, `gb`

This app does not bundle input reads, reference assemblies, short-read
references, basecallers, aligners, plotting notebooks, QC dashboards, or
downstream reports. It is a CLI runtime, not a long-read workflow.

## Basic Usage

Show upstream version and help:

```bash
taf-filtlong filtlong --version
taf-filtlong filtlong --help
```

Filter long-read FASTQ without an external reference:

```bash
taf-filtlong filtlong \
  --min_length 1kb \
  --keep_percent 90 \
  --target_bases 500mb \
  reads.fastq.gz > filtered.fastq
```

Use an assembly as a reference and trim/split low-evidence regions:

```bash
taf-filtlong filtlong \
  --assembly assembly.fa \
  --min_length 1kb \
  --keep_percent 90 \
  --trim \
  --split 500 \
  reads.fastq.gz > filtered.fastq
```

Use paired short reads as an external reference:

```bash
taf-filtlong filtlong \
  -1 short_R1.fastq.gz \
  -2 short_R2.fastq.gz \
  --min_length 1kb \
  --target_bases 500mb \
  reads.fastq.gz > filtered.fastq
```

## Command-Mode Notes

This is a thin TAFFISH wrapper:

```taf
<taf-app:container:ghcr.io/taffish/filtlong:0.3.1-r1>
filtlong ::*ARGV*::
```

Use explicit command-mode calls for clarity:

```bash
taf-filtlong filtlong --min_length 1kb reads.fastq.gz > filtered.fastq
```

Option-leading shorthand also works for the default upstream command:

```bash
taf-filtlong -- --help
taf-filtlong -- --version
```

## Inputs And Outputs

Common inputs:

- Long-read FASTQ, including gzip-compressed `.gz` input.
- Long-read FASTA only when `--assembly` or short-read references are supplied.
- Optional assembly reference FASTA with `--assembly`.
- Optional short-read FASTQ references with `-1/--short_1` and `-2/--short_2`.

Primary output:

- Filtered reads are written to stdout. Redirect or pipe the output yourself,
  for example `> filtered.fastq` or `| gzip > filtered.fastq.gz`.

Diagnostic output:

- Progress, scoring messages, and `--verbose` read details are written to
  stderr.

## Runtime Boundaries

No external database, network service, GPU, MPI runtime, or license server is
required. Filtlong workflows that use `--assembly`, `--short_1`, or `--short_2`
expect the user to provide those reference files at runtime.

External reference scoring can be useful, but upstream warns that poor,
incomplete, or biologically mismatched short-read references can cause true
long-read sequence to be scored poorly. Use reference-based scoring only when
the reference data are appropriate for the sample.

The smoke test validates tiny offline FASTQ, gzip FASTQ, and FASTA-with-assembly
paths. It does not replace scientific validation of production read filtering,
reference choice, target coverage, or downstream assembly quality.

## Platforms

This TAFFISH app builds the Filtlong source natively for:

- `linux/amd64`
- `linux/arm64`

The upstream project supports Linux and macOS source builds. The TAFFISH image
publishes Linux container images only.

## Testing

The smoke coverage checks:

- command existence
- upstream version string `Filtlong v0.3.1`
- help entries for output thresholds and external references
- source SHA256 metadata
- dynamic library resolution with `ldd`
- a small real workflow covering FASTQ quality/length filtering, gzip input,
  and FASTA input with an assembly reference

## License And Citation

The TAFFISH wrapper metadata and documentation are distributed under
`Apache-2.0`.

Upstream Filtlong is distributed under `GPL-3.0-or-later` according to source
file headers, while the upstream repository license page labels the project as
GPL-3.0. The upstream GPL license is preserved in the container. The upstream
source also vendors or uses header-only components including Klib `kseq.h`,
`args.h`, and the Open Bloom Filter Library; the container records these notices
under `/opt/filtlong/share/doc/filtlong/THIRD_PARTY_NOTICES.txt`.

The upstream README does not list a dedicated paper or formal citation. Cite the
upstream GitHub project when needed:

```text
Ryan Wick. Filtlong: quality filtering tool for long reads.
https://github.com/rrwick/Filtlong
```

## Upstream Resources

- Homepage and manual: <https://github.com/rrwick/Filtlong>
- Packaged tag: <https://github.com/rrwick/Filtlong/tree/v0.3.1>
- Source archive: <https://github.com/rrwick/Filtlong/archive/refs/tags/v0.3.1.tar.gz>
