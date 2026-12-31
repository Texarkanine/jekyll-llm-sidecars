# Progress

Standardize configuration keys, front-matter opt-out key, public Ruby surface, output vocabulary, and mechanism class names across `jekyll-llm-sidecars` (issue #26), adding value-kind validation and hard-break migration warnings for old keys.

**Complexity:** Level 3

## 2026-12-31 - COMPLEXITY-ANALYSIS - COMPLETE

* Work completed
    - Verified prerequisites: issue #22 (config warnings) and issue #27 (README demo-site verification) are merged on `main`.
    - Populated `memory-bank/active/projectbrief.md`, `memory-bank/active/activeContext.md`, `memory-bank/active/tasks.md`, and `memory-bank/active/progress.md`.
* Decisions made
    - Classified as Level 3 (Intermediate Feature): spans all components of the gem (`Configuration`, `Census`, `Entry`, `Summary`, `Preamble`, `Body`, `Scope`, `ScopeBuilder`, `Manifest`, `Generator`, `Hooks`), public Ruby API, specs, `README.md`, `CONTRIBUTING.md`, and `memory-bank/`, and requires `/niko-creative` exploration including a Director-gated decision on splitting `include_paths`.
* Insights
    - Reusing `include_collections` as a list key would collide with the old boolean `include_collections` key if `include_paths` is split; this tradeoff must be surfaced explicitly during `/niko-creative`.

## 2026-12-31 - CREATIVE (Q1) - COMPLETE

* Work completed
    - Completed Generic creative exploration for Q1 in `memory-bank/active/creative/creative-naming-rule-and-vocabulary.md`.
* Decisions made
    - Adopted verb-phrase booleans (`create_*`, `include_*` -> Ruby `?`) vs plural-noun-phrase lists (`excluded_globs`, etc.) so config keys and Ruby readers map 1:1 and avoid colliding with old keys.
    - Unified outputs to one canonical name everywhere: `llms_txt` (`:llms_txt`), `llms_full_txt` (`:llms_full_txt`), and `sidecars` (`:sidecar`).
    - Renamed `Entry#item` to `Entry#page`, `Summary::Line#name` to `Summary::Line#title`, and `Manifest`/`Generator` `index`/`corpus` helpers to `llms_txt`/`llms_full_txt`.
    - Kept all 13 mechanism class names (`Census`, `Manifest`, `Body`, `Preamble`, `Summary`, `BuildState`, etc.) because no alternative is clearer.
    - Standardized initialize-time value-kind validation in `Configuration` (warn once + fall back to default) and hard-break warnings for old config keys and old `llms:` front matter.
* Insights
    - Separating verb-phrase booleans from past-participle plural-noun lists (`excluded_globs`, `included_collections` / `included_sources`) resolves the `include_collections` collision cleanly under either Q2 outcome.
