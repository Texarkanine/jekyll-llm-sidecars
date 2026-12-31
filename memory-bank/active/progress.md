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
