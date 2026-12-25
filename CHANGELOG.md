# Changelog

## 2.1.1 (2026-12-25)

First public release on GitHub.

- Adds license texts that were missing from the 2.1.0 package: klib, kbtree, robin_hood, and the Genome Research Ltd parts of BWA. Adds the license of GT-MEM's own changes.
- The program file is identical to 2.1.0, so alignments and speed are unchanged.
- Please use 2.1.1 instead of 2.1.0.

## 2.1.0 (2026-12-25)

- Repeat map: `gt-mem repeat-map` builds it once per index, and `mem` uses it by itself. Exome time went from 256 s to 203 s.
- Candidate chains are filtered before they are built.
- Build tuned with exome and genome reads.

## 2.0.0 (2026-12-24)

- Based on bwa-mem3 v0.19.0. Shares work more evenly between threads and uses bwa-mem3's compact index by default.
