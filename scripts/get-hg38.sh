#!/bin/bash
# Downloads the ready-made hg38 index and repeat map for GT-MEM, checks them and unpacks them.
# Usage: get-hg38.sh small|full|index FOLDER      (small: 16 GB computers; full: 24 GB or more; index: no map)
# Safe to run again: it continues an interrupted download. Needs curl, zstd, tar and sha256sum.
set -euo pipefail
usage() { sed -n '3p' "$0" | cut -c3- >&2; exit 2; }
[ $# = 2 ] || usage
case $1 in small) sets="hg38-index hg38-map-small" need=20;; full) sets="hg38-index hg38-map-full" need=24;; index) sets="hg38-index" need=20;; *) usage;; esac
dir=$2 name=Homo_sapiens_assembly38
base=${GT_MEM_HG38_URL:-https://github.com/gthamada/gt-mem/releases/download/hg38-files-1}
sums='2df7317ada38eb417e0a1348227a1f68b141505979ab4608aa0385f0c4933d2f  hg38-index.tar.zst.part0 1992294400
78f714f0a843261f25b6202870ca3dd7cf58503212a98ee100286c2c25f0ec98  hg38-index.tar.zst.part1 1992294400
cca3abf970acef972d08b7748a2f55e69f9efacad38ac6388ebc6f1478465655  hg38-index.tar.zst.part2 1992294400
83a527fe781c27ec0d523cde5b4779e39799e3b39f1c30f898e4bab8990d2d6f  hg38-index.tar.zst.part3 1052570324
f7c45ba57dd76bfb02e2b7f96f1fbfbf695a14e4cd0655c49352968b6ee44936  hg38-map-full.tar.zst.part0 1992294400
5adf784ffd822b4455c67160ec47bffd4fc9340ad6ac7f5f38b2b126aa13f30f  hg38-map-full.tar.zst.part1 482882939
a2f69510ec0477bafe4a488029184ddff3d5e5811d64d1c95f98b77f9422868f  hg38-map-small.tar.zst.part0 930594755'
for t in curl zstd tar sha256sum; do command -v "$t" >/dev/null || { echo "Please install $t first" >&2; exit 1; }; done
mkdir -p "$dir/download"
free=$(( $(df -Pk "$dir" | awk 'NR==2{print $4}') / 1000000 ))
[ "$free" -ge "$need" ] || echo "Warning: $free GB free in $dir; about $need GB is needed" >&2
for s in $sets; do
  case $s in hg38-index) made=$name.bwt.2bit.64;; *) made=$name.rmap;; esac
  if [ -e "$dir/$made" ]; then echo "$dir/$made is already there: skipping $s"; continue; fi
  want=$(printf '%s\n' "$sums" | grep "  $s\.") parts=()
  while read -r sum f size; do
    p=$dir/download/$f; parts+=("$p")
    ok() { [ -s "$p" ] && [ "$(sha256sum "$p" | cut -d' ' -f1)" = "$sum" ]; }
    ok && continue
    echo "Downloading $f"
    if [ -s "$p" ]; then  # continue an earlier download; if the result is not right, start this file again
      curl -fL --retry 5 -C - -o "$p" "$base/$f" || true
      ok && continue
      case $(wc -c <"$p") in "$size") echo "$f is damaged: downloading it again"; rm -f "$p";; esac
    fi
    curl -fL --retry 5 -C - -o "$p" "$base/$f" || { echo "Download of $f stopped. Run the same command again to continue." >&2; exit 1; }
    ok || { rm -f "$p"; echo "$f is damaged and was removed. Run the same command again." >&2; exit 1; }
  done <<<"$want"
  echo "Unpacking $s"
  rm -rf "$dir/unpack.tmp"; mkdir "$dir/unpack.tmp"
  cat "${parts[@]}" | zstd -dc | tar -xf - -C "$dir/unpack.tmp"
  mv "$dir/unpack.tmp/$name".* "$dir/"; rmdir "$dir/unpack.tmp"; rm -f "${parts[@]}"
done
rmdir "$dir/download" 2>/dev/null || true
echo "Ready. Align with:"
echo "  gt-mem mem -t 8 $dir/$name R1.fq.gz R2.fq.gz > out.sam"
