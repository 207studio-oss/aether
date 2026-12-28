#!/usr/bin/env bash
set -euo pipefail

BIN="${1:-aether}"
COUNTS="${COUNTS:-1 4 8 16 32}"
REPS="${REPS:-3}"
OUT_DIR="${OUT_DIR:-/tmp/aether-multiworker-bench-$$}"

if ! command -v "$BIN" >/dev/null 2>&1 && [ ! -x "$BIN" ]; then
  echo "error: aether binary not found: $BIN" >&2
  exit 1
fi

rm -rf "$OUT_DIR"
mkdir -p "$OUT_DIR"
trap 'rm -rf "$OUT_DIR"' EXIT

OS="$(uname -s)"
ARCH="$(uname -m)"
VER="$("$BIN" --version)"
BIN_BYTES="$(wc -c < "$(command -v "$BIN" 2>/dev/null || echo "$BIN")" | tr -d ' ')"

echo "# Aether Multi-Worker Footprint & Real-Load Benchmark"
echo "host=$(hostname) os=$OS arch=$ARCH binary=$VER bin_bytes=$BIN_BYTES date=$(date -u +%Y-%m-%dT%H:%M:%SZ)"
if [ "$OS" = "Linux" ]; then
  echo "cpu=$(nproc) mem_total_kib=$(awk '/MemTotal/{print $2}' /proc/meminfo) load=$(cut -d' ' -f1-3 /proc/loadavg)"
elif [ "$OS" = "Darwin" ]; then
  echo "cpu=$(sysctl -n hw.ncpu) mem_total_bytes=$(sysctl -n hw.memsize) load=$(sysctl -n vm.loadavg)"
fi

echo ""
echo '## 1. Built-in Host Suite (`aether bench`)'
"$BIN" bench

echo ""
echo '## 2. Idle Daemon Scaling (N concurrent `aether serve --cleanup-on-eof`)'
echo "| Workers (N) | Alive | Sum Live RSS (MiB) | Per-Worker RSS (MiB) | Sum Self Peak RSS (MiB) | Sum CPU (s) | Workspace Disk (KiB) |"
echo "| ---: | ---: | ---: | ---: | ---: | ---: | ---: |"

cpu_secs_pid() {
  ps -o time= -p "$1" 2>/dev/null | awk -F: '{
    if (NF==3) printf "%.3f", $1*3600 + $2*60 + $3;
    else if (NF==2) printf "%.3f", $1*60 + $2;
    else printf "0.000";
  }'
}

for N in $COUNTS; do
  best_rss=""
  for rep in $(seq 1 "$REPS"); do
    D="$OUT_DIR/idle-n${N}-r${rep}"
    mkdir -p "$D/ws"
    for i in $(seq 1 "$N"); do
      mkfifo "$D/in$i"
      ( exec 3<>"$D/in$i"; "$BIN" serve --workspace "$D/ws" --cleanup-on-eof <&3 >"$D/out$i.jsonl" 2>"$D/err$i.txt" & echo $! > "$D/pid$i"; wait ) &
    done
    sleep 2
    rss_kib=0; alive=0; cpu_s="0.000"
    for i in $(seq 1 "$N"); do
      p="$(cat "$D/pid$i" 2>/dev/null || true)"
      [ -z "$p" ] && continue
      r="$(ps -o rss= -p "$p" 2>/dev/null | tr -d ' ' || true)"
      c="$(cpu_secs_pid "$p")"
      if [ -n "$r" ]; then
        rss_kib=$((rss_kib + r))
        alive=$((alive + 1))
      fi
      cpu_s="$(awk -v a="$cpu_s" -v b="${c:-0}" 'BEGIN{printf "%.3f", a+b}')"
    done
    for i in $(seq 1 "$N"); do
      printf '%s\n' '{"jsonrpc":"2.0","id":1,"method":"server/metrics"}' > "$D/in$i"
    done
    sleep 1
    peak_bytes="$(cat "$D"/out*.jsonl 2>/dev/null | sed -n 's/.*"peak_rss_bytes":\([0-9]*\).*/\1/p' | awk '{s+=$1} END{print s+0}')"
    ws_kib="$(du -sk "$D/ws" | awk '{print $1}')"
    for i in $(seq 1 "$N"); do
      p="$(cat "$D/pid$i" 2>/dev/null || true)"
      [ -n "$p" ] && kill "$p" 2>/dev/null || true
    done
    wait 2>/dev/null || true
    echo "$alive $rss_kib $peak_bytes $cpu_s $ws_kib" >> "$OUT_DIR/idle-n${N}.samples"
  done
  sort -k2,2n "$OUT_DIR/idle-n${N}.samples" | awk -v N="$N" '{a[NR]=$0} END{
    mid = int((NR+1)/2);
    split(a[mid], f, " ");
    alive=f[1]; rss=f[2]; peak=f[3]; cpu=f[4]; ws=f[5];
    per = (alive>0) ? (rss/1024.0)/alive : 0;
    printf "| %d | %d | %.2f | %.2f | %.2f | %.3f | %d |\n", N, alive, rss/1024.0, per, peak/1048576.0, cpu, ws;
  }'
done

echo ""
echo '## 3. Real-Load Concurrent Swarm (N parallel `aether bench` processes, each running 10-session 50-turn serve + parallel tool batch)'
echo "| Concurrent Processes (N) | Completed | Wall Time (s) | Peak Sum RSS (MiB) | Peak Sum CPU (%) | Peak Disk (KiB) |"
echo "| ---: | ---: | ---: | ---: | ---: | ---: |"

for N in $COUNTS; do
  D="$OUT_DIR/load-n${N}"
  mkdir -p "$D"
  t0="$(python3 -c 'import time; print(time.monotonic())')"
  pids=()
  for i in $(seq 1 "$N"); do
    ( cd "$D" && "$BIN" bench > "$D/bench$i.txt" 2>&1 ) &
    pids+=($!)
  done
  peak_rss=0; peak_cpu="0.0"; peak_disk=0
  while true; do
    running=0; cur_rss=0; cur_cpu="0.0"
    for p in "${pids[@]}"; do
      if kill -0 "$p" 2>/dev/null; then
        running=$((running + 1))
      fi
    done
    [ "$running" -eq 0 ] && break
    read -r cur_rss cur_cpu <<EOF
$(ps -axo rss=,pcpu=,args= | awk -v bin="$BIN" 'index($0, bin) && index($0, " bench") && !/awk/ {r+=$1; c+=$2} END{printf "%d %.1f\n", r+0, c+0}')
EOF
    [ "$cur_rss" -gt "$peak_rss" ] && peak_rss="$cur_rss"
    peak_cpu="$(awk -v a="$peak_cpu" -v b="$cur_cpu" 'BEGIN{printf "%.1f", (b>a)?b:a}')"
    cur_disk="$(du -sk "$D" 2>/dev/null | awk '{print $1}' || echo 0)"
    [ "$cur_disk" -gt "$peak_disk" ] && peak_disk="$cur_disk"
    sleep 0.1
  done
  wait 2>/dev/null || true
  t1="$(python3 -c 'import time; print(time.monotonic())')"
  ok="$(grep -l 'eof_archived' "$D"/bench*.txt 2>/dev/null | wc -l | tr -d ' ')"
  wall="$(awk -v a="$t0" -v b="$t1" 'BEGIN{printf "%.2f", b-a}')"
  awk -v N="$N" -v ok="$ok" -v wall="$wall" -v rss="$peak_rss" -v cpu="$peak_cpu" -v dk="$peak_disk" 'BEGIN{
    printf "| %d | %d/%d | %s | %.2f | %s | %d |\n", N, ok, N, wall, rss/1024.0, cpu, dk;
  }'
done
