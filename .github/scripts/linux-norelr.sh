#!/bin/sh
set -eu

cmd="${1:-}"
case "$cmd" in
  sysroot)
    sysroot_dir="${2:?usage: linux-norelr.sh sysroot <dir>}"
    image="${3:-gcc:10-bullseye}"
    rm -rf "$sysroot_dir"
    mkdir -p "$sysroot_dir"
    docker run --rm "$image" sh -eu -c '
      set --
      for d in lib lib64 usr/include usr/lib/*-linux-gnu usr/lib/gcc; do
        [ -e "/$d" ] && set -- "$@" "$d"
      done
      tar -C / -cf - "$@"
    ' | tar -xf - -C "$sysroot_dir"
    python3 - "$sysroot_dir" <<'PY'
import os, sys
sr = os.path.abspath(sys.argv[1])
fixed = 0
for root, dirs, files in os.walk(sr):
    for name in dirs + files:
        p = os.path.join(root, name)
        if os.path.islink(p):
            t = os.readlink(p)
            if t.startswith("/"):
                os.unlink(p)
                os.symlink(os.path.relpath(sr + t, root), p)
                fixed += 1
print(f"prepared glibc sysroot at {sr} (relativized {fixed} symlinks)")
PY
    ;;
  install)
    out_dir="${2:?usage: linux-norelr.sh install <dir> [sysroot]}"
    sysroot_dir="${3:-}"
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
sysroot = "$sysroot_dir"
raw = sys.argv[1:]
linking = "-c" not in raw and "-E" not in raw and "-S" not in raw
args = []
if sysroot:
    args.append("--sysroot=" + sysroot)
for a in raw:
    if a == "-Wl,-z,pack-relative-relocs":
        continue
    if linking and a.startswith("-fuse-ld="):
        continue
    args.append(a)
if linking:
    args.append("-fuse-ld=" + ld_wrap)
    if sysroot:
        args.extend(["-lpthread", "-ldl"])
os.execv(real, [real] + args)
EOF
    chmod +x "$out_dir/ld.lld" "$out_dir/clang"
    ;;
  verify)
    bin="${2:?usage: linux-norelr.sh verify <binary> [max_glibc]}"
    max_glibc="${3:-2.31}"
    if readelf -d "$bin" | grep -qi relr; then
      echo "ERROR: $bin contains DT_RELR entries (breaks glibc < 2.36)" >&2
      readelf -d "$bin" | grep -i relr >&2 || true
      exit 1
    fi
    if readelf -V "$bin" | grep -q GLIBC_ABI_DT_RELR; then
      echo "ERROR: $bin requires GLIBC_ABI_DT_RELR (breaks glibc < 2.36)" >&2
      exit 1
    fi
    python3 - "$bin" "$max_glibc" <<'PY'
import re, subprocess, sys
bin_path, max_str = sys.argv[1], sys.argv[2]
max_ver = tuple(int(x) for x in max_str.split("."))
out = subprocess.check_output(["readelf", "-V", bin_path], text=True, errors="replace")
vers = sorted(set(re.findall(r"GLIBC_([0-9]+(?:\.[0-9]+)+)", out)), key=lambda s: tuple(int(x) for x in s.split(".")))
bad = [v for v in vers if tuple(int(x) for x in v.split(".")) > max_ver]
print(f"verified RELR-free ELF: {bin_path} (glibc versions: {', '.join(vers)})")
if bad:
    print(f"ERROR: {bin_path} requires GLIBC > {max_str}: {', '.join(bad)}", file=sys.stderr)
    sys.exit(1)
PY
    ;;
  *)
    echo "usage: linux-norelr.sh <sysroot <dir> [image] | install <dir> [sysroot] | verify <binary> [max_glibc]>" >&2
    exit 2
    ;;
esac
