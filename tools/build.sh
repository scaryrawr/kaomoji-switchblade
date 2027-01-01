#!/bin/sh
# Build kaomoji plugin.wasm using the vendored official Switchblade v0.1.30
# guest ABI and build helper. No Switchblade source checkout is required.
set -eu
cd "$(dirname "$0")/.."

BLOOD="${BLOOD:-blood}"
# Keep output deterministic for a given toolchain; callers can override these explicitly.
BLOOD_CPU="${BLOOD_CPU:-generic}"
BLOOD_JOBS="${BLOOD_JOBS:-1}"
export BLOOD_CPU BLOOD_JOBS
if ! command -v "$BLOOD" >/dev/null 2>&1; then
    echo "build: Blood compiler '$BLOOD' was not found" >&2
    exit 1
fi
if ! command -v wasm-ld >/dev/null 2>&1; then
    echo "build: wasm-ld was not found (install LLVM/LLD)" >&2
    exit 1
fi

"$BLOOD" run tools/generate.blood

SB_ROOT="$PWD/vendor/switchblade"
SB_BLOOD="$BLOOD"
export SB_ROOT SB_BLOOD

TMP=$(mktemp -d "${TMPDIR:-/tmp}/kaomoji-build.XXXXXX")
trap 'rm -rf "$TMP"' EXIT HUP INT TERM
mkdir "$TMP/guest"
cp package.blood plugin.blood data.blood "$TMP/guest/"

# An explicit later -o overrides the default output, matching build-plugin.sh.
"$BLOOD" run "$SB_ROOT/tools/build_plugin.blood" -- \
    "$TMP/guest" -o "$PWD/plugin.wasm" "$@"
