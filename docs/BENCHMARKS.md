# Benchmarks and checks

**In short:** on one server, GT-MEM 2.1 with its repeat map took 24% less time than bwa-mem3 v0.19.0 on an exome and 17 to 18% less on a full genome. It used about 5.5 GiB more memory. Every alignment record was identical. On the full genome it was 6.7 times faster than BWA-MEM2 v2.3 and, with ALT contigs, 13.8 times faster than the original BWA-MEM (bwa 0.7.19).

These are our own measurements, on one type of processor. [Repeat them on your data](#repeat-this-yourself) before you rely on them.

## Which version was measured

GT-MEM 2.1.1 contains exactly the same program file as 2.1.0 (SHA-256 `4be901b3…9fced`); only license texts, the version number and the notice changed. The two main full-genome comparisons and the shorter tests were run with 2.1.1. The full exome timings and the earlier genome runs are from 2.1.0 and its release candidate.

## Exome

HG001, public run SRR14724483: 40.9 million pairs of 151 bases. ALT-aware GRCh38 index, 8 threads, options `-Y -R`, default batch size. Time is the whole run, including loading.

| Aligner | Time of each run | Mean | Peak memory |
|---|---|---:|---:|
| bwa-mem3 v0.18.0 | 308.7, 306.1, 306.2 s | 307.0 s | 12.6 GiB |
| bwa-mem3 v0.19.0 | 265.4, 264.2, 265.3 s | 265.0 s | 12.1 GiB |
| bwa-mem3 v0.19.0, denser index table | 250.2, 251.2, 250.3 s | 250.6 s | 15.2 GiB |
| GT-MEM 2.0.0 | 256.3, 255.9, 256.2 s | 256.1 s | 9.1 GiB |
| GT-MEM 2.1.0, no map | 251.7, 250.2 s | 251.0 s | 9.1 GiB |
| **GT-MEM 2.1.0, map** | 203.4, 201.8 s | **202.6 s** | 17.6 GiB |
| **GT-MEM 2.1.0, map and denser index table** | 199.2, 196.3 s | **197.7 s** | 20.7 GiB |

- The release candidate was a little faster than the 2.1.0 package: 200.7 s with the map and 191.4 s with the denser table as well (three runs each). Most of the difference is loading time: 4 to 8 s in the package's runs, 1 to 2 s in the candidate's.
- The 2.1.0 package was timed after the other aligners, not in rotation with them. The release candidate was timed in rotation.
- Building the map is not included. It is done once per index, and took 2 minutes with 8 threads.
- **Runs left out:** three that overlapped other jobs on the server, and two that started with the files not yet in memory. All five were repeated. With the map not yet in memory, one GT-MEM run took 213 s.

## Shorter test with the 2.1.1 package

The first 6 million pairs of the same exome, uncompressed, with [`scripts/compare.sh`](../scripts/compare.sh), 8 threads, option `-Y`.

| Aligner | Time of each run |
|---|---:|
| bwa-mem3 v0.19.0 | 38.4, 38.7 s |
| GT-MEM 2.1.1, map | 30.5, 30.3 s |

**Very small inputs gain nothing.** GT-MEM first loads the 9.2 GB map, which took between 0.7 and 8 s when the file was already in memory, and longer when it wasn't. On 600,000 pairs, both aligners took about 3 s.

## Variant calling: a whole exome pipeline

The same exome through a complete germline pipeline, once with bwa-mem3 v0.18.0 and once with GT-MEM 2.1.1 (with the repeat map) in its place. Nothing else was changed. 12 threads, one run each on 31 December 2026, no other job running. The pipeline sorts and marks duplicates with samtools 1.21, recalibrates and calls variants with GATK 4.7.0.0 HaplotypeCaller, applies hard filters, annotates with VEP, and looks for copy number and structural changes with CNVkit and Manta.

**Every result was the same:**

| Result | bwa-mem3 v0.18.0 and GT-MEM 2.1.1 |
|---|---|
| Final alignments, all 82,675,279 records with every tag | Identical |
| Small variants, 82,225, with genotypes, qualities and filters | Identical |
| gVCF, annotations and variant classification | Identical |
| Copy number and structural variants | Identical |

Accuracy was therefore the same too. Against Genome in a Bottle v4.2.1, in confident target regions covered at least 20 times:

| Variant type | Recall | Precision |
|---|---:|---:|
| SNPs | 97.48% | 98.59% |
| Insertions and deletions | 96.26% | 91.46% |

These numbers describe this pipeline and this exome, not the aligner alone.

| Time | bwa-mem3 v0.18.0 | GT-MEM 2.1.1 |
|---|---:|---:|
| Alignment step, with sorting and indexing | 420 s | **329 s** |
| Whole pipeline | 46 min 27 s | 45 min 28 s |

The alignment step is only a small part of this pipeline, so the whole run gains about a minute.

**Keep the batch size fixed.** An earlier run of the same pipeline with bwa-mem3 and 8 threads differed from both of these runs in 3 of about 82,000 variants, and slightly in some quality scores. The default batch size follows the number of threads, with either aligner. Add `-K 100000000` to get the same alignments whatever `-t` you use. We checked this on 6 million exome pairs: 8 and 12 threads gave different output by default, and identical output with `-K 100000000`.

## Full genome with ALT contigs

HG001, 379 million pairs of 150 bases, gzip-compressed. ALT-aware GRCh38 index (3,171 ALT sequences in the `.alt` file), 8 threads, default settings for every aligner. One run each on 30 and 31 December 2026, one after another with no other job running.

| Aligner | Time | GT-MEM 2.1.1 is | Peak memory |
|---|---:|---:|---:|
| BWA-MEM (bwa 0.7.19) | 40,135 s (11 h 9 min) | **13.8x faster** | 6.5 GiB |
| bwa-mem3 v0.19.0 | 3,508 s (58 min) | **1.21x faster** | 12.5 GiB |
| **GT-MEM 2.1.1, map** | **2,903 s (48 min)** | | 18.1 GiB |

- **Alignments:** the same for all 379,067,602 pairs, 768,580,603 records from each aligner. GT-MEM's and bwa-mem3's records are identical. The only difference from BWA-MEM is the tag `HN` (number of hits), which GT-MEM and bwa-mem3 add. The outputs were compared through a 64-bit fingerprint of each pair's records, covering all columns and all other tags.
- **BWA-MEM program:** compiled by us from the official 0.7.19 source with GCC 11.5 and its own build settings. It used its own index, made with `bwa index`. Built with GCC 15's defaults, bwa 0.7.19 crashed here; adding `-std=gnu11` also fixed it, with the same output and speed.
- **ALT handling:** this is the aligners' own ALT-aware mode. The separate `bwa-postalt.js` step was not run.
- **Limits:** a single run of each aligner on one server.

### First 6 million pairs, with ALT contigs

Uncompressed, same settings. All three gave the same alignments, 12,165,282 records.

| Aligner | Time of each run | GT-MEM 2.1.1 is | Peak memory |
|---|---:|---:|---:|
| BWA-MEM (bwa 0.7.19) | 637.5 s | 13.5x faster | 6.4 GiB |
| bwa-mem3 v0.19.0 | 56.1, 56.0 s | 1.19x faster | 12.2 GiB |
| GT-MEM 2.1.1, map | 47.2, 47.3 s | | 17.8 GiB |

## Full genome without ALT information

HG001, 379 million pairs of 150 bases, gzip-compressed. GRCh38 index without ALT information, 8 threads, default settings for every aligner. One run each on 26 December 2026, one after another with no other job running.

| Aligner | Time | GT-MEM 2.1.1 is | Peak memory |
|---|---:|---:|---:|
| BWA-MEM2 v2.3 | 18,603 s (5 h 10 min) | **6.7x faster** | 18.9 GiB |
| bwa-mem3 v0.19.0 | 3,408 s (57 min) | **1.23x faster** | 12.4 GiB |
| **GT-MEM 2.1.1, map** | **2,781 s (46 min)** | | 18.1 GiB |

- **BWA-MEM2 program:** the project's own Linux download for v2.3, using its AVX-512 version. The program reports itself as 2.2.1. The bwa-mem3 build is ours, as described under [How it was measured](#how-it-was-measured).
- **Alignments:** GT-MEM and bwa-mem3 gave identical records, 761,867,719 each. BWA-MEM2 gave the same number of records. Its files differ because GT-MEM and bwa-mem3 add two tags to each record. On the first 6 million pairs we compared every record, and [the alignments are the same](#are-the-alignments-the-same). We have not compared the full genome record by record with BWA-MEM2.
- **Limits:** a single run of each aligner on one server.

### First 6 million pairs of the same genome

Uncompressed, same settings, one run each.

| Aligner | Time | GT-MEM 2.1.1 is | Peak memory |
|---|---:|---:|---:|
| BWA-MEM2 v2.3 | 310.5 s | 6.7x faster | 18.7 GiB |
| bwa-mem3 v0.19.0 | 54.2 s | 1.17x faster | 12.2 GiB |
| GT-MEM 2.1.1, map | 46.3 s | | 17.7 GiB |

### Earlier full-genome runs, smaller batches

The same genome with `-K 6000000`, one run each.

| Aligner | Time | Speed | Peak memory |
|---|---:|---:|---:|
| bwa-mem3 v0.19.0 | 3,585 s | 1.00x | 11.2 GiB |
| GT-MEM 2.0.0 | 3,439 s | 1.04x | 8.2 GiB |
| GT-MEM 2.1 candidate, map | 2,911 s | 1.23x | 16.8 GiB |
| GT-MEM 2.1 candidate, map and denser index table | 2,814 s | 1.27x | 19.9 GiB |

Speed is bwa-mem3 v0.19.0's time divided by the aligner's time. The first two rows were run earlier, not next to the other two. bwa-mem3 v0.19.0 was run with its standard index table only, so the last row includes a gain that bwa-mem3 can also get from a denser table.

## How it was measured

- **Server:** virtual machine with an AMD EPYC 9J14 (Zen 4), 6 cores and 12 threads, 90 GB of memory. AVX-512 in use.
- **Order:** one aligner at a time, with index files read into memory first and no other job running. The exome runs changed the order each round.
- **Output:** SAM, sent to a program that hashes it, so disk writing is not measured. That program shares the same server.
- **bwa-mem3 builds:** compiled by us from the unmodified official source, with the same compiler as GT-MEM (clang 19.1.7). They are not the project's own downloads, which may run at a different speed.
- **Training data:** GT-MEM's build is tuned with HG002 reads (exome and genome). HG001 was not used for tuning.
- **Denser index table:** `re-sa -u 2`, a feature of bwa-mem3. It is shown for bwa-mem3 too, so that its gain is not credited to GT-MEM.

## Are the alignments the same?

| Check | Result |
|---|---|
| Exome above, 82,675,276 records | Identical in all 29 runs, for every aligner in the table |
| Full HG001 genome, by summary and per-million-record hashes | Identical to bwa-mem3 v0.19.0 (2.1.1, and the release candidate) |
| Original BWA-MEM (bwa 0.7.19), full HG001 genome with ALT contigs, 379,067,602 pairs | Same alignments. Everything except the added tag `HN` is identical |
| Full HG001 genome with ALT contigs, 768,580,603 records | Identical to bwa-mem3 v0.19.0 |
| BWA-MEM2 v2.3, first 6 million pairs of the HG001 genome, 12,059,292 records | Same alignments. All 11 standard columns and every tag that BWA-MEM2 writes are identical. GT-MEM and bwa-mem3 add the tags `MQ` (the mate's mapping quality) and `HN` (number of hits) |
| Variants from a complete exome pipeline, compared with bwa-mem3 v0.18.0 | [Identical](#variant-calling-a-whole-exome-pipeline) |
| HG002 exome sample | Identical |
| AVX2 code instead of AVX-512 | Identical on test samples |
| Repeat map, 3,000,000 random places compared with the index | None wrong |
| Damaged, truncated or wrong maps, 24 kinds | All refused or caught |

Records are compared in full; header lines are left out, because `@PG` records the command.

bwa-mem3's own tests, on GT-MEM's source and program:

- **Unit tests:** all pass (1,165 cases in the main set).
- **Regression steps:** 31 of 31 pass on the released program. The shell style check was skipped, because its tools were not installed.
- **Other test scripts:** 49 of 49 pass on the released program.

## Not tested

- Speed or output on Intel processors, or on any processor without AVX-512 (only the AVX2 code on this AMD server)
- WSL2
- Variant calling on a full genome, on samples other than HG001, or with callers other than the ones above

## Repeat this yourself

[`scripts/compare.sh`](../scripts/compare.sh) times bwa-mem3 and GT-MEM on the same reads and compares every record. For the exome above:

1. Download run SRR14724483 from ENA or SRA (about 5.5 GB).
2. Prepare a GRCh38 index and its repeat map, as in the [installation guide](INSTALL.md#step-4-prepare-the-reference).
3. Run the comparison, with nothing else running:

```bash
MEM_OPTS="-Y" scripts/compare.sh ref.fa SRR14724483_1.fastq.gz SRR14724483_2.fastq.gz 8
```

Run it more than once, and use bwa-mem3 v0.19.0.
