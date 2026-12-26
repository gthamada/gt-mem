# Using GT-MEM

GT-MEM takes the same commands and options as bwa-mem3 v0.19.0, and adds `repeat-map`. In the examples, `ref.fa` is the index prefix: the name the index files start with.

## Everyday command

Sorted BAM with a read group, using [samtools](https://www.htslib.org/):

```bash
gt-mem mem -t 8 -R '@RG\tID:SAMPLE\tSM:SAMPLE\tPL:ILLUMINA\tLB:lib1\tPU:unit1' ref.fa R1.fq.gz R2.fq.gz | samtools sort -@ 4 -o SAMPLE.bam -
samtools index SAMPLE.bam
```

| Option | Meaning |
|---|---|
| `-t 8` | Threads |
| `-R '@RG\t...'` | Read group. Most variant callers need it |
| `-Y` | Soft-clip supplementary alignments. Our exome benchmarks use it |
| `-K 100000000` | Fixed batch size in bases. Without it, the batch size follows `-t`, and changing `-t` can change a few alignments |

## Other outputs

```bash
gt-mem mem -t 8 ref.fa R1.fq.gz R2.fq.gz > out.sam          # SAM
gt-mem mem -t 8 --bam=1 ref.fa R1.fq.gz R2.fq.gz > out.bam  # unsorted BAM, no samtools needed
gt-mem mem -t 8 ref.fa R1.fq.gz > single.sam                # single-end reads
```

## The repeat map

```bash
gt-mem repeat-map -t 8 ref.fa                 # writes ref.fa.rmap, once per index
gt-mem repeat-map --verify 1000000 ref.fa     # optional: check the map against the index
```

`mem` uses `ref.fa.rmap` by itself when the file is there. To confirm, look for `repeat map ... loaded` in the messages. If there is no map, `mem` says so and runs without one. A damaged map, or a map of another index, stops the run with an error.

### The map is in another folder

For example, when the index folder is read-only:

```bash
gt-mem repeat-map -t 8 -o my.rmap ref.fa
BWA3_REPEAT_MAP=my.rmap gt-mem mem -t 8 ref.fa R1.fq.gz R2.fq.gz > out.sam
```

## Memory and speed settings

Alignments are the same with all of these. Memory is for GRCh38 at 8 threads.

| Setting | Memory | Speed |
|---|---:|---|
| Repeat map (default when `ref.fa.rmap` exists) | 17.6 GiB | Fast |
| Repeat map and denser index table | 20.7 GiB | A little faster |
| Small map: build it with `repeat-map --no-pairs` | 13.2 GiB | Between the full map and no map |
| No map: `BWA3_REPEAT_MAP=off` | 9.1 GiB | Slower |

[Which setup fits your computer?](HG38.md) has timings and ready-made hg38 files.

```bash
BWA3_REPEAT_MAP=off gt-mem mem -t 8 ref.fa R1.fq.gz R2.fq.gz > out.sam
```

**Denser index table.** This rewrites the index file, from 10.5 GB to 14.5 GB on GRCh38, so work on a copy. The map stays valid:

```bash
mkdir -p dense && cp ref.fa.* dense/
gt-mem re-sa -u 2 dense/ref.fa
gt-mem mem -t 8 dense/ref.fa R1.fq.gz R2.fq.gz > out.sam
```

For very small inputs (under about a million pairs), the time to load the map can cancel the gain, so `BWA3_REPEAT_MAP=off` can be just as fast.

Every running `gt-mem mem` loads its own copy of the map, so several runs at once need that memory several times.

## When the map is not used

- With `-k` below 19, `--compat=bwa-mem2`, `--low-memory` or `--meth`, `mem` runs without the map.
- Options that bwa-mem3 marks as "NOT byte-identical", such as `--fast`, change alignments here as they do in bwa-mem3.

## Check it on your own data

[`scripts/compare.sh`](../scripts/compare.sh) runs bwa-mem3 and GT-MEM on the same reads, times both, and compares every alignment record. Use bwa-mem3 **v0.19.0**, since other versions may differ in their own output:

```bash
scripts/compare.sh ref.fa R1.fq.gz R2.fq.gz 8
```

It expects `bwa-mem3` and `gt-mem` on your PATH; set `BWA_MEM3=/path/to/bwa-mem3` or `GT_MEM=/path/to/gt-mem` otherwise. Header lines are left out, because the `@PG` line records the command itself.

## Recording the version

GT-MEM keeps bwa-mem3's `@PG` line in its output (`VN:0.19.0`), so the output doesn't show that GT-MEM made it. Note the GT-MEM version in your own records:

```bash
gt-mem --version
```

## Help

```bash
gt-mem --help
gt-mem mem --help
gt-mem repeat-map --help
```

The other options are described in the [bwa-mem3 documentation](https://bwa-mem3.readthedocs.io). Type `gt-mem` where it says `bwa-mem3`.
