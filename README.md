# Kaomoji — Switchblade extension

Search and paste kaomoji (顔文字) from Switchblade. Summon the launcher, run **Kaomoji**,
type an emotion (`sad`, `cat`, `jealous`, `mukatsuku`, …), pick a face, press **Return** to
paste it into the frontmost app (or **Copy**). An **inline** Root search command
(`Search Kaomoji`) also surfaces the top matches as you type in Root.

- 36,071 unique kaomoji across 535 categories, from
  [kaomojiya-collection/kaomoji-collection](https://github.com/kaomojiya-collection/kaomoji-collection)
  (MIT — see `data/SOURCES.md`). Results use list rows with the kaomoji as the title, its
  category as the subtitle, and Paste/Copy actions.
- The upstream names are romaji-only and its npm `search()` matches category names by
  substring only, so `data/keywords.tsv` adds hand-written English keywords for every
  category (`akubi` → sigh/yawn, `mukatsuku` → irritated, `kanpai` → cheers/toast, …).
  Search ranks an exact whole-query slug first, then scores categories exact > prefix >
  substring > subsequence over English keywords, slugs and romaji, summed across query tokens.
  Strong category matches are shown first. If only weak subsequence matches exist, a raw text
  scan is tried for art queries like `owo` or `T_T`; if it finds nothing, those weak matches are used.

## Install

Install from the published GitHub release:

```sh
switchblade ext install github:scaryrawr/kaomoji-switchblade --yes
```

To install a local checkout, build the ignored `plugin.wasm` first. No Switchblade source
checkout is needed; the official `v0.1.20` guest ABI and build helper are vendored:

```sh
bash tools/build.sh
switchblade ext validate . --json
switchblade ext install . --yes
switchblade ext logs kaomoji # trap/error log if a view misbehaves
```

## Rebuild

Rebuilding from Blood source requires only the `blood` toolchain and `wasm-ld`.
Builds default to generic CPU and one job for deterministic output. `plugin.wasm` is a build
output and is not checked in. The official `v0.1.20` guest ABI and build helper are vendored
under `vendor/switchblade/` (MIT; see its README and license):

```sh
bash tools/build.sh # regenerates data.blood, then builds the ignored plugin.wasm
```

`tools/generate.blood` folds `data/kaomoji.json` + `data/keywords.tsv` into `data.blood`:
HTML entities unescaped, controls sanitized, global de-duplication, and per-category
byte offsets so the plugin slices categories out of one big string instead of parsing JSON
at init (the wasm sandbox's fuel budget does not allow that).

## Sandbox and paging

Plugin views are fuel-metered, so the full view uses a list of small pages rather than
building one enormous CBOR view. Each page contains at most 20 data rows. When another page
is available, a final **More** row invokes the official `more` action to load the next page;
this works with official Switchblade releases without host-side grid paging. There is no
browse, category, or search-result cap: all 535 categories and all 36,071 kaomoji remain
reachable.

Category ranking and raw-text scans are cooperative. Long work yields `Event.Continue`
turns instead of exhausting the 5M event budget or silently returning a partial scan. The
inline Root command remains a small preview (the host displays at most five items per
provider); it does not limit the full list.

## Checks

Run the standalone CI checks (Blood check/lint for the generator and plugin, and a fresh build
of the ignored `plugin.wasm`):

```sh
bash tools/ci.sh
```

Set `SWITCHBLADE=/path/to/switchblade` to also run official `ext validate`. GitHub Actions runs
the same script on pull requests and pushes to `main`, using Blood `0.0.28`, LLD `23.1.8`, and
Switchblade `0.1.20` on Ubuntu 24.04 (`ubuntu-24.04`).

## Releases

The `github:` install source reads `switchblade.toml` and the wasm named in it from the release
assets. Pushing a `v*` tag runs the full checks on Linux, builds `plugin.wasm`, and publishes
a release with exactly those two assets (`switchblade.toml`, `plugin.wasm`). Pin a version with
`switchblade ext install github:scaryrawr/kaomoji-switchblade@v0.1.0`.

## Layout

```
plugin.blood        the plugin (init/on/draw, search, clipboard)
plugin.wasm         generated official-ABI install artifact (not checked in)
data.blood          generated dataset consts (do not edit)
data/kaomoji.json   vendored upstream collection (MIT)
data/keywords.tsv   English keyword enrichment (original)
data/SOURCES.md     attribution
tools/generate.blood  data/ → data.blood
tools/build.sh      generate + build using the vendored official helper
tools/ci.sh         standalone checks, lint, and fresh WASM build
.github/workflows/ci.yml  pull-request and main-branch CI
.github/workflows/release.yml  tag-triggered release with install assets
.github/actions/setup-toolchain/  pinned Blood/LLD/Switchblade toolchain
vendor/switchblade/ official v0.1.20 guest ABI/build helper (MIT)
```