# GT-MEM in Docker

The image holds the published GT-MEM 2.1.1 program, samtools 1.21 and the [hg38 download script](HG38.md). It needs a 64-bit Intel or AMD computer with AVX2, and the same memory as GT-MEM outside Docker. It does not contain a reference.

## Build it

```bash
git clone https://github.com/gthamada/gt-mem.git
cd gt-mem
docker build -f docker/Dockerfile -t gt-mem:2.1.1 .
```

The build downloads the release, checks its SHA-256 and runs the self-test. It needs Docker's BuildKit, the default builder since Docker 23; if Docker says that it is missing, install the `buildx` plugin. We built the image with Docker 29.1.

## Use it

Your current folder appears as `/data` inside the container. With `-u`, the files it creates belong to you. With `--init`, Ctrl-C and `docker stop` work at once.

```bash
# define once per terminal
gtmem() { docker run --rm --init -u "$(id -u):$(id -g)" -v "$PWD:/data" gt-mem:2.1.1 "$@"; }

gtmem get-hg38.sh small hg38                   # ready-made hg38 files: small, full or index
gtmem gt-mem --version
```

Sorted, indexed BAM:

```bash
gtmem bash -c "set -o pipefail
  gt-mem mem -t 8 -R '@RG\tID:SAMPLE\tSM:SAMPLE\tPL:ILLUMINA' hg38/Homo_sapiens_assembly38 R1.fq.gz R2.fq.gz |
  samtools sort -@ 4 -o SAMPLE.bam - && samtools index SAMPLE.bam"
```

- **Keep large output inside the container.** Write files with `-o` or pipe to samtools inside `bash -c`, as above. Sending SAM out with `>` was about a third slower in our test.
- **Reference in another folder:** add `-v /path/to/index:/ref:ro` and use `/ref/NAME`.
- **Settings** such as `BWA3_REPEAT_MAP=off` go in with `-e BWA3_REPEAT_MAP=off`.
- **Exit code 137** means the container was stopped, most often because it ran out of memory. Use a [smaller setup](HG38.md) or raise the limit. Files that the container writes to a memory disk (`/dev/shm` or a `--tmpfs` folder) count towards its memory limit.

## What we checked

6 million human genome read pairs, 8 threads, AMD EPYC 9J14:

| Run | Time | Alignments |
|---|---:|---|
| Release run directly | 46.4 s | |
| In Docker, output written with `-o` | 46.8 s | Identical |
| In Docker, output sent out with `>` | 62.0 s | Identical |

The first two are means of two runs, the third is one run.

With Docker's `--memory` limit, the same reads also gave identical alignments with 20 GiB (full map), 15 GiB (small map) and 11 GiB (no map).

We have not tested the image on Intel processors, with Podman, Apptainer or Singularity, in Nextflow or Snakemake, or in Docker Desktop on Windows or Mac.
