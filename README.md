# Kaomoji — Switchblade extension

Search and paste kaomoji (顔文字) from Switchblade — 36,071 unique faces across 535
categories.

![Searching "table flip" in Switchblade](.github/screenshot.png)

## Use

1. Summon the Switchblade launcher and run **Kaomoji**.
2. Type an emotion or theme — `sad`, `cat`, `jealous`, `owo`, `T_T`, …
3. Browse the matching faces in the grid. Choose **More kaomoji** to load the next page.
4. Pick a face, press **Return** to paste it into the frontmost app (or **Copy**).

A **Search Kaomoji** command is also available inline in Root: top matches appear as you
type. Search works in plain English — the collection's romaji names (`akubi` → sigh/yawn,
`kanpai` → cheers/toast, …) are enriched with English keywords, so you never need to know
the Japanese.

## Install

```sh
switchblade ext install github:scaryrawr/kaomoji-switchblade --yes
```

To pin a version, append the tag:

```sh
switchblade ext install github:scaryrawr/kaomoji-switchblade@v0.1.2
```

## Develop

```sh
bash tools/build.sh # regenerates data, builds plugin.wasm (not checked in)
bash tools/ci.sh    # checks, lint, and a fresh WASM build
```

## Credits and license

Kaomoji data comes from
[kaomojiya-collection/kaomoji-collection](https://github.com/kaomojiya-collection/kaomoji-collection)
(MIT — see `data/SOURCES.md`). English keywords and the extension itself are original.

This extension is released under the MIT License — see [LICENSE](LICENSE).
