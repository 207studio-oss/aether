#!/bin/sh
set -eu

export VEIN_BLOOD_BIN="$HOME/.blood/toolchains/v0.0.28/blood"
export PATH="$HOME/.local/bin:$PATH"
export BLOOD_NO_VERDICT_CACHE=1
export VEIN_FORK=0

if [ "$1" = check ]; then
  vein blood pkg fetch
fi
exec vein blood "$@"
