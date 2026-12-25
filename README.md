# GeneTreat MEM (GT-MEM)

By **I. Hamada**, [Gene Treat](https://genetreat.health)

A faster short-read aligner for Linux, based on [bwa-mem3](https://github.com/fg-labs/bwa-mem3) v0.19.0. In every test we ran, its alignments were identical to bwa-mem3's.

On a 40.9-million-pair human exome with 8 threads, GT-MEM 2.1 took **203 seconds; bwa-mem3 v0.19.0 took 265**. The price is memory: 17.6 GiB instead of 12.1 GiB.

> **Research use.** GT-MEM is not validated for clinical diagnosis.
>
> **Binary-only release.** This repository holds the documentation and licenses. The program is the `.tar.gz` file under [Releases](../../releases). The "Source code" links that GitHub adds to each release contain only this repository, not the program's source.

## Install

You need 64-bit Intel or AMD Linux with AVX2, and glibc 2.35 or later, or a RHEL 9 family system (Rocky, AlmaLinux).

```bash
curl -LO https://github.com/gthamada/gt-mem/releases/download/v2.1.1/gt-mem-2.1.1-linux-x86_64.tar.gz
curl -LO https://github.com/gthamada/gt-mem/releases/download/v2.1.1/gt-mem-2.1.1-linux-x86_64.tar.gz.sha256
sha256sum -c gt-mem-2.1.1-linux-x86_64.tar.gz.sha256
tar xzf gt-mem-2.1.1-linux-x86_64.tar.gz
./gt-mem-2.1.1-linux-x86_64/install.sh
export PATH="$HOME/.local/opt/gt-mem/current/bin:$PATH"
```

The installer needs no root access and runs a self-test. See the [installation guide](docs/INSTALL.md) for requirements, upgrades, rollback and removal.

## Use

```bash
gt-mem index -t 8 ref.fa                                   # once per reference; skip it if you have a bwa-mem3 index
gt-mem repeat-map -t 8 ref.fa                              # once per index: makes the aligner fast
gt-mem mem -t 8 ref.fa R1.fq.gz R2.fq.gz > out.sam         # align; finds the repeat map by itself
```

For a human genome, `index` needs about 76 GiB of memory. `repeat-map` took 2 minutes and 19.4 GiB here, and writes a 9.2 GB file. See the [usage guide](docs/USAGE.md) for sorted BAM output, read groups and lower-memory settings.

## Speed

Whole run including loading, 8 threads, AMD EPYC 9J14. Details, full genomes and limits are in [Benchmarks](docs/BENCHMARKS.md).

| Aligner (HG001 exome, 40.9M pairs) | Time | Peak memory |
|---|---:|---:|
| bwa-mem3 v0.18.0 | 307 s | 12.6 GiB |
| bwa-mem3 v0.19.0 | 265 s | 12.1 GiB |
| GT-MEM 2.1 without the repeat map | 251 s | 9.1 GiB |
| **GT-MEM 2.1 with the repeat map** | **203 s** | **17.6 GiB** |

We have not timed GT-MEM on Intel processors.

## What is different from bwa-mem3

- **Repeat map:** a file built once per index that records where the reference repeats itself. `mem` looks this up instead of searching for it again in every read.
- **Less wasted work:** a read's candidate chains are filtered before they are built.
- **Scheduling and build:** work is shared more evenly between threads, and the program is compiled with a profile of real reads.

## Documentation

- [Installation](docs/INSTALL.md)
- [Usage](docs/USAGE.md)
- [Benchmarks and checks](docs/BENCHMARKS.md)
- [Changelog](CHANGELOG.md)

## Credits and license

GT-MEM is written by I. Hamada at [Gene Treat](https://genetreat.health). It is an independent project, not made or endorsed by the authors of bwa-mem3, bwa-mem2 or BWA, whose work it is built on. bwa-mem3 is by Fulcrum Genomics; bwa-mem2 is by Intel and Heng Li.

GT-MEM is under the [MIT license](LICENSE), like bwa-mem3. The program also includes other open-source components, listed in [NOTICE.txt](NOTICE.txt), with their terms in [licenses](licenses).

If you use GT-MEM in published work, cite the bwa-mem2 paper, as bwa-mem3 asks, and name GT-MEM and its version (for example, "GT-MEM 2.1.1, I. Hamada, Gene Treat"):

> Vasimuddin Md, Sanchit Misra, Heng Li, Srinivas Aluru. *Efficient Architecture-Aware Acceleration of BWA-MEM for Multicore Systems.* IEEE IPDPS 2019. [doi:10.1109/IPDPS.2019.00041](https://doi.org/10.1109/IPDPS.2019.00041)
