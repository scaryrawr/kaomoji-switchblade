# Data sources

`data/kaomoji.json` is vendored verbatim from
[kaomojiya-collection/kaomoji-collection](https://github.com/kaomojiya-collection/kaomoji-collection)
(41,596 kaomoji, 535 categories), © Kaomojiya (kaomojiya.org), MIT License.

- Retrieved: 2026-12-29, from `main` (`kaomoji.json`).
- The upstream JSON carries HTML entities (`&gt;`, `&#x27;`, …) and a few
  tab/newline/control-containing entries; `tools/generate.blood` unescapes, sanitizes
  controls and globally de-duplicates them into `data.blood`.

`data/keywords.tsv` is original work for this extension: English search keywords
for every category slug (the upstream names are romaji-only, which made the
upstream npm `search()` — category-name substring matching — hard to use from
English). Generated output folds both files into one Blood source file.