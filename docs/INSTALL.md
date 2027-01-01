# Installing GT-MEM

To run it in a container instead, see the [Docker guide](DOCKER.md).

## Requirements

| | Needed |
|---|---|
| System | 64-bit Intel or AMD Linux. No Mac, ARM or native Windows version; WSL2 is untested |
| Processor | AVX2 and POPCNT (Intel Haswell 2013 or later, AMD Zen or later). AVX-512 is used when present |
| C library | glibc 2.35 or later, or a RHEL 9 family system. Also zlib (`libz.so.1`), which most systems have |
| Memory, human genome | About 18 GiB to align with the repeat map at 8 threads, or 9 GiB without it; 19.4 GiB to build the map; about 76 GiB to build an index |
| Disk, human genome | About 11.3 GB for the index and 9.2 GB for the repeat map, plus space for your reads and results |
| Tools | `bash`, `tar`, `gzip`, `sha256sum` and other standard commands. `curl` to download. `samtools` only for sorted BAM files |
| Rights | No root access. The program itself takes about 20 MB |

**Choosing a machine for human data:** 12 GB of memory is enough to align without the repeat map, 24 GB with it, and 96 GB to build a new index. These figures leave a little room for the system.

Tested on Ubuntu 22.04, 24.04 and 26.04, Debian 12 and 13, Rocky Linux 9 and AlmaLinux 9.

Check your machine:

```bash
grep -qw avx2 /proc/cpuinfo && echo "AVX2: yes" || echo "AVX2: no"
ldd --version | head -n 1
```

## Step 1: download and check

```bash
curl -LO https://github.com/gthamada/gt-mem/releases/download/v2.1.1/gt-mem-2.1.1-linux-x86_64.tar.gz
curl -LO https://github.com/gthamada/gt-mem/releases/download/v2.1.1/gt-mem-2.1.1-linux-x86_64.tar.gz.sha256
sha256sum -c gt-mem-2.1.1-linux-x86_64.tar.gz.sha256
```

The last command must print `OK`. If it doesn't, download again and don't install the file.

## Step 2: install

```bash
tar xzf gt-mem-2.1.1-linux-x86_64.tar.gz
./gt-mem-2.1.1-linux-x86_64/install.sh
```

This installs into `~/.local/opt/gt-mem`, without root access, for your user only. The installer checks every file and aligns a small test set before it finishes with `ready at ...`.

To install somewhere else, give an absolute path to a new or empty folder:

```bash
GT_MEM_ROOT=/absolute/path/gt-mem ./gt-mem-2.1.1-linux-x86_64/install.sh
```

Use the same `GT_MEM_ROOT` for the maintenance commands below.

## Step 3: put it on your PATH

```bash
echo 'export PATH="$HOME/.local/opt/gt-mem/current/bin:$PATH"' >> ~/.bashrc
export PATH="$HOME/.local/opt/gt-mem/current/bin:$PATH"
gt-mem --version
```

The first line of the version output should be `GeneTreat MEM (GT-MEM) v2.1.1`.

## Step 4: prepare the reference

**Using hg38, or short of memory?** [Download the index and repeat map ready-made](HG38.md), then go to [Usage](USAGE.md).

**Do you already have a bwa-mem3 index?** Use it and go to the repeat map. We tested an index used with bwa-mem3 v0.18.0.

**No index yet?** Build one, once per reference:

```bash
gt-mem index -t 8 ref.fa
```

A human genome needs about 76 GiB of memory for this step. Aligning needs far less, so you can build the index on a large machine and copy it. For ALT-aware alignment, put the reference's `.alt` file beside the index as `ref.fa.alt`.

**Then build the repeat map**, once per index:

```bash
gt-mem repeat-map -t 8 ref.fa
```

On GRCh38 this took 2 minutes with 8 threads and wrote a 9.2 GB `ref.fa.rmap`. Without a map, GT-MEM gives the same alignments but is slower. If the index is in a folder you can't write to, see [Usage](USAGE.md#the-map-is-in-another-folder).

GT-MEM is ready. Go to [Usage](USAGE.md).

## Maintenance

Run these with the `install.sh` from the unpacked download:

```bash
./gt-mem-2.1.1-linux-x86_64/install.sh status     # which version is active
./gt-mem-2.1.1-linux-x86_64/install.sh verify     # check the installed files and run the self-test
```

**Upgrade:** run the new version's `install.sh`. The old version is kept, and your indexes and maps are not touched.

**Go back to the previous version:**

```bash
./gt-mem-2.1.1-linux-x86_64/install.sh rollback
```

If there is no earlier version, `rollback` deactivates GT-MEM.

**Remove:** delete the installation folder (`~/.local/opt/gt-mem` by default) and the PATH line in `~/.bashrc`. Repeat maps are the `.rmap` files beside your indexes.

## Problems

| Message | What to do |
|---|---|
| `GT-MEM requires AVX2 and POPCNT` | This processor is too old, or the virtual machine hides AVX2 |
| `version 'GLIBC_2.35' not found` | The Linux version is too old |
| `Refusing unmanaged directory` | Set `GT_MEM_ROOT` to a new or empty folder |
| `Installation locked` | Another install is running. If none is, an earlier one was interrupted: remove the `.lock` folder inside the installation folder |
| `index` exits with code 3 | Not enough memory to build the index. The message gives the amount needed |
