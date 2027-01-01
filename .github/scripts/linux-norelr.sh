#!/bin/sh
set -eu

cmd="${1:-}"
case "$cmd" in
  install)
    out_dir="${2:?usage: linux-norelr.sh install <dir>}"
    real_clang=$(command -v clang)
    real_lld=$(command -v ld.lld)
    mkdir -p "$out_dir"
    cat > "$out_dir/ld.lld" <<EOF
#!/usr/bin/env python3
import os, sys
real = "$real_lld"
args = []
skip = False
for i, a in enumerate(sys.argv[1:]):
    if skip:
        skip = False
        continue
    if a == "-z" and i + 2 < len(sys.argv) and sys.argv[i + 2] == "pack-relative-relocs":
        skip = True
        continue
    if a in ("-zpack-relative-relocs", "--pack-dyn-relocs=relr"):
        continue
    args.append(a)
os.execv(real, [real] + args)
EOF
    cat > "$out_dir/clang" <<EOF
#!/usr/bin/env python3
import os, sys
real = "$real_clang"
ld_wrap = "$out_dir/ld.lld"
raw = sys.argv[1:]
linking = "-c" not in raw and "-E" not in raw and "-S" not in raw
args = []
for a in raw:
    if a == "-Wl,-z,pack-relative-relocs":
        continue
    if linking and a.startswith("-fuse-ld="):
        continue
    args.append(a)
if linking:
    args.append("-fuse-ld=" + ld_wrap)
os.execv(real, [real] + args)
EOF
    chmod +x "$out_dir/ld.lld" "$out_dir/clang"
    ;;
  verify)
    bin="${2:?usage: linux-norelr.sh verify <binary>}"
    if readelf -d "$bin" | grep -qi relr; then
      echo "ERROR: $bin contains DT_RELR entries (breaks glibc < 2.36)" >&2
      readelf -d "$bin" | grep -i relr >&2 || true
      exit 1
    fi
    if readelf -V "$bin" | grep -q GLIBC_ABI_DT_RELR; then
      echo "ERROR: $bin requires GLIBC_ABI_DT_RELR (breaks glibc < 2.36)" >&2
      exit 1
    fi
    echo "verified RELR-free ELF: $bin"
    readelf -V "$bin" | grep -oE 'GLIBC_[0-9.]+|GLIBC_ABI_[A-Z_]+' | sort -u || true
    ;;
  *)
    echo "usage: linux-norelr.sh <install <dir> | verify <binary>>" >&2
    exit 2
    ;;
esac
