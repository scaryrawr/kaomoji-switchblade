#!/bin/sh
# Run the repo's standalone CI checks without modifying the checkout.
set -eu

ROOT=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
cd "$ROOT"

BLOOD="${BLOOD:-blood}"
export BLOOD
if ! command -v "$BLOOD" >/dev/null 2>&1; then
    echo "ci: Blood compiler '$BLOOD' was not found" >&2
    exit 1
fi
if ! command -v wasm-ld >/dev/null 2>&1; then
    echo "ci: wasm-ld was not found (install LLVM/LLD)" >&2
    exit 1
fi
if [ ! -f plugin.wasm ]; then
    echo "ci: plugin.wasm is missing; run bash tools/build.sh and commit it" >&2
    exit 1
fi

TMP=$(mktemp -d "${TMPDIR:-/tmp}/kaomoji-ci.XXXXXX")
trap 'rm -rf "$TMP"' EXIT HUP INT TERM
mkdir -p "$TMP/src"
cp package.blood plugin.blood switchblade.toml "$TMP/src/"
cp -R data tools vendor "$TMP/src/"

# Generate in the temporary source copy, then check and lint the generator.
(
    cd "$TMP/src"
    "$BLOOD" run tools/generate.blood
)
(
    cd "$TMP/src/tools"
    "$BLOOD" check
    "$BLOOD" lint
)

# Stage the same plugin/plugin-wasm/guest workspace used by the build helper.
STAGE="$TMP/stage"
mkdir -p "$STAGE/plugin" "$STAGE/plugin-wasm" "$STAGE/guest"
cp "$TMP/src/vendor/switchblade/libs/plugin/"*.blood "$STAGE/plugin/"
sed 's#libs/plugin/#plugin/#g' \
    "$TMP/src/vendor/switchblade/libs/plugin/package.blood" > "$STAGE/plugin/package.blood"
cp "$TMP/src/vendor/switchblade/plugins/wasm/"*.blood "$STAGE/plugin-wasm/"
cp "$TMP/src/package.blood" "$TMP/src/plugin.blood" "$TMP/src/data.blood" "$STAGE/guest/"
printf 'Workspace { members: ["plugin", "plugin-wasm", "guest"] }\n' > "$STAGE/workspace.blood"
(
    cd "$STAGE"
    "$BLOOD" check
    "$BLOOD" lint
)

# Build from the temporary clean copy and require the checked-in artifact to match.
(
    cd "$TMP/src"
    bash tools/build.sh -o "$TMP/plugin.wasm"
)
if ! cmp -s "$ROOT/plugin.wasm" "$TMP/plugin.wasm"; then
    echo "ci: plugin.wasm is stale; run bash tools/build.sh and commit the updated file" >&2
    exit 1
fi
echo "ci: plugin.wasm is up to date"

# CI supplies SWITCHBLADE to also validate with the official release CLI.
if [ -n "${SWITCHBLADE:-}" ]; then
    "$SWITCHBLADE" ext validate "$ROOT" --json
fi
