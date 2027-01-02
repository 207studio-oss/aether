#!/bin/sh
set -eu

cmd="${1:-}"
case "$cmd" in
  link)
    ir_dir="${2:?usage: linux-musl.sh link <ir-dir> <out-binary> [expected-version]}"
    out_bin="${3:?usage: linux-musl.sh link <ir-dir> <out-binary> [expected-version]}"
    expected="${4:-}"
    image="${AETHER_MUSL_IMAGE:-alpine:3.21}"
    ir_abs=$(cd "$ir_dir" && pwd)
    out_parent=$(dirname "$out_bin")
    out_name=$(basename "$out_bin")
    mkdir -p "$out_parent"
    out_abs=$(cd "$out_parent" && pwd)
    uid=$(id -u)
    gid=$(id -g)
    docker run --rm \
      -v "$ir_abs:/ir:ro" \
      -v "$out_abs:/out" \
      -e "OUT_NAME=$out_name" \
      -e "EXPECTED=$expected" \
      -e "HOST_UID=$uid" \
      -e "HOST_GID=$gid" \
      "$image" sh -eu -c '
        apk add --no-cache clang lld musl-dev binutils >/dev/null
        rm -rf /tmp/musl-work && mkdir -p /tmp/musl-work
        cp -R /ir/. /tmp/musl-work/
        cd /tmp/musl-work
        sed -i "s| -o blood0 | -static -fuse-ld=lld -Wl,--gc-sections -s -o blood0 |" bootstrap.sh
        CC=clang sh bootstrap.sh
        if readelf -l ./blood0 | grep -q "INTERP"; then
          echo "ERROR: ./blood0 is dynamically linked (PT_INTERP present)" >&2
          readelf -l ./blood0 >&2
          exit 1
        fi
        actual=$(./blood0 --version)
        echo "verified static musl ELF: $actual ($(wc -c < ./blood0) bytes)"
        if [ -n "$EXPECTED" ] && [ "$actual" != "$EXPECTED" ]; then
          echo "ERROR: musl binary reports '\''$actual'\'', expected '\''$EXPECTED'\''" >&2
          exit 1
        fi
        ./blood0 inspect-prompt
        ./blood0 bench
        ./blood0 doctor
        cp ./blood0 "/out/$OUT_NAME"
        chmod 0755 "/out/$OUT_NAME"
        chown "$HOST_UID:$HOST_GID" "/out/$OUT_NAME" || true
      '
    ;;
  *)
    echo "usage: linux-musl.sh link <ir-dir> <out-binary> [expected-version]" >&2
    exit 2
    ;;
esac
