#!/bin/bash
# compare.sh INDEX_PREFIX R1 [R2] [THREADS]
# Run bwa-mem3 and GT-MEM on the same reads; report time and whether every alignment record is identical.
# Programs: BWA_MEM3 and GT_MEM (default: bwa-mem3 and gt-mem on the PATH). Extra mem options: MEM_OPTS="-Y".
set -euo pipefail
[[ $# -ge 2 ]] || { sed -n '2,4s/^# //p' "$0"; exit 1; }
index=$1; shift
threads=8
if [[ ${!#} =~ ^[0-9]+$ && ! -e ${!#} ]]; then threads=${!#}; set -- "${@:1:$#-1}"; fi
log=$(mktemp -d); read -ra opts <<<"${MEM_OPTS-}"
run(){ # NAME PROGRAM READS...
  local name=$1 exe=$2 start end; shift 2
  start=$(date +%s.%N)
  "$exe" mem -t "$threads" ${opts[@]+"${opts[@]}"} "$index" "$@" 2>"$log/$name.log" | grep -v '^@' | sha256sum | cut -d' ' -f1 >"$log/$name.sha256" ||
    { echo "$name failed; see $log/$name.log" >&2; exit 1; }
  end=$(date +%s.%N)
  awk -v n="$name" -v a="$start" -v b="$end" -v h="$(cat "$log/$name.sha256")" 'BEGIN{printf "%-9s %8.1f s  %s\n", n, b-a, h}'
}
cat "$index".* "$@" >/dev/null   # read the files once, so that neither program pays for a cold disk
run bwa-mem3 "${BWA_MEM3:-bwa-mem3}" "$@"
run gt-mem "${GT_MEM:-gt-mem}" "$@"
if cmp -s "$log/bwa-mem3.sha256" "$log/gt-mem.sha256"; then echo "IDENTICAL alignments"; else echo "DIFFERENT alignments"; exit 1; fi
echo "Logs: $log"
