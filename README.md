# GeneTreat MEM (GT-MEM)

By **I. Hamada**, [Gene Treat](https://genetreat.health)

A faster short-read aligner for Linux, based on bwa-mem3 v0.19.0. In every test we ran, its alignments were identical to bwa-mem3's. They were also the same as the original BWA-MEM's on a full human genome with ALT contigs, and the same as BWA-MEM2's on 6 million genome read pairs.

On a 40.9-million-pair human exome with 8 threads, GT-MEM 2.1 took **203 seconds; bwa-mem3 v0.19.0 took 265**. The price is memory: 17.6 GiB instead of 12.1 GiB.

> **Research use.** GT-MEM is ready to be included in a validated pipeline for clinical diagnosis.
>
> **Binary-only release.** This repository holds the documentation and licenses. The program is the `.tar.gz` file under [Releases](../../releases). The "Source code" links that GitHub adds to each release contain only this repository, not the program's source.

## Minimum requirements

| | Minimum | Recommended for a human genome |
|---|---|---|
| **System** | 64-bit Linux with glibc 2.35 or later (Ubuntu 22.04, Debian 12), or RHEL 9 family (Rocky, AlmaLinux) | The same |
| **Processor** | Intel or AMD with AVX2 (Intel 2013 or later, AMD Zen or later) | 8 threads or more |
| **Memory to align** | 12 GB for a human genome without the repeat map, 16 GB with the [small map](docs/HG38.md) | 24 GB, with the full repeat map |
| **Memory to prepare the reference** | None extra for hg38: [download it ready-made](docs/HG38.md) | 24 GB to build the repeat map, 96 GB to build the index |
| **Disk for the reference** | 12 GB for the index | 21 GB for the index and the repeat map, plus space for your reads and results |

Memory is for 8 threads and leaves a little room for the system: GT-MEM itself used 9.1 GiB without the map, 17.6 GiB with it, and 19.4 GiB to build it. Smaller genomes need much less. Mac, ARM and native Windows are not supported.

## Install

```bash
curl -LO https://github.com/gthamada/gt-mem/releases/download/v2.1.1/gt-mem-2.1.1-linux-x86_64.tar.gz
curl -LO https://github.com/gthamada/gt-mem/releases/download/v2.1.1/gt-mem-2.1.1-linux-x86_64.tar.gz.sha256
sha256sum -c gt-mem-2.1.1-linux-x86_64.tar.gz.sha256
tar xzf gt-mem-2.1.1-linux-x86_64.tar.gz
./gt-mem-2.1.1-linux-x86_64/install.sh
export PATH="$HOME/.local/opt/gt-mem/current/bin:$PATH"
```

The installer needs no root access and runs a self-test. See the [installation guide](docs/INSTALL.md) for requirements, upgrades, rollback and removal.

### Or with Docker

```bash
git clone https://github.com/gthamada/gt-mem.git
cd gt-mem
docker build -f docker/Dockerfile -t gt-mem:2.1.1 .
```

The image also holds samtools. In our test it gave identical alignments at the same speed. See the [Docker guide](docs/DOCKER.md) for running it.

## Use

```bash
gt-mem index -t 8 ref.fa                                   # once per reference; skip it if you have a bwa-mem3 index
gt-mem repeat-map -t 8 ref.fa                              # once per index: makes the aligner fast
gt-mem mem -t 8 ref.fa R1.fq.gz R2.fq.gz > out.sam         # align; finds the repeat map by itself
```

**Not enough memory to build the hg38 files?** [Download them ready-made](docs/HG38.md), for computers with 12, 16 or 24 GB.

For a human genome, `index` needs about 76 GiB of memory. `repeat-map` took 2 minutes and 19.4 GiB here, and writes a 9.2 GB file. See the [usage guide](docs/USAGE.md) for sorted BAM output, read groups and lower-memory settings.

## Speed

Whole run including loading, 8 threads, AMD EPYC 9J14. Details, full genomes and limits are in [Benchmarks](docs/BENCHMARKS.md).

**Full human genome with ALT contigs (HG001, 379 million pairs): 13.8x faster than the original BWA-MEM, 1.21x faster than bwa-mem3**

| Aligner | Time | GT-MEM 2.1.1 is | Peak memory |
|---|---:|---:|---:|
| BWA-MEM (bwa 0.7.19) | 11 h 8 min 55 s | **13.8x faster** | 6.5 GiB |
| bwa-mem3 v0.19.0 | 58 min 28 s | **1.21x faster** | 12.5 GiB |
| **GT-MEM 2.1.1** | **48 min 23 s** | | 18.1 GiB |

All three gave the same alignments for every read pair.

**The same genome without ALT information: 6.7x faster than BWA-MEM2, 1.23x faster than bwa-mem3**

| Aligner | Time | GT-MEM 2.1.1 is | Peak memory |
|---|---:|---:|---:|
| BWA-MEM2 v2.3 | 5 h 10 min 3 s | **6.7x faster** | 18.9 GiB |
| bwa-mem3 v0.19.0 | 56 min 48 s | **1.23x faster** | 12.4 GiB |
| **GT-MEM 2.1.1** | **46 min 21 s** | | 18.1 GiB |

**Human exome (HG001, 40.9 million pairs): 1.31x faster than bwa-mem3 v0.19.0**

| Aligner | Time | Speed | Peak memory |
|---|---:|---:|---:|
| bwa-mem3 v0.18.0 | 307 s | 0.86x | 12.6 GiB |
| bwa-mem3 v0.19.0 | 265 s | 1.00x | 12.1 GiB |
| GT-MEM 2.1 without the repeat map | 251 s | 1.06x | 9.1 GiB |
| **GT-MEM 2.1** | **203 s** | **1.31x** | **17.6 GiB** |

The genome figures in each table are one run of each aligner, one after another on the same server, with default settings. The exome figures are means of two or three runs.

**Same variants:** in a complete exome pipeline (GATK), replacing bwa-mem3 v0.18.0 with GT-MEM gave [identical alignments and variants](docs/BENCHMARKS.md#variant-calling-a-whole-exome-pipeline).

We have not timed GT-MEM on Intel processors.

## What is different from bwa-mem3

- **Repeat map:** a file built once per index that records where the reference repeats itself. `mem` looks this up instead of searching for it again in every read.
- **Less wasted work:** a read's candidate chains are filtered before they are built.
- **Scheduling and build:** work is shared more evenly between threads, and the program is compiled with a profile of real reads.

## Documentation

- [Installation](docs/INSTALL.md)
- [Docker](docs/DOCKER.md)
- [Usage](docs/USAGE.md)
- [Ready-made hg38 files and choosing by memory](docs/HG38.md)
- [Benchmarks and checks](docs/BENCHMARKS.md)
- [Changelog](CHANGELOG.md)

## License

GT-MEM is written by I. Hamada at [Gene Treat](https://genetreat.health) and released under the [MIT license](LICENSE). It is an independent project based on bwa-mem3, and is not made or endorsed by that project.

The program includes open-source components. Their copyright notices and terms are in [NOTICE.txt](NOTICE.txt) and [licenses](licenses).

## Citation

If you use GT-MEM in published work, name its version, for example "GT-MEM 2.1.1, I. Hamada, Gene Treat". The bwa-mem3 project also asks its users to cite [doi:10.1109/IPDPS.2019.00041](https://doi.org/10.1109/IPDPS.2019.00041).
