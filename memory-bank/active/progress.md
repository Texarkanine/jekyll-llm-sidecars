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

## 2026-12-31 - CREATIVE (Q2) - COMPLETE (Low Confidence)

* Work completed
    - Completed Architecture creative exploration for Q2 in `memory-bank/active/creative/creative-include-paths-split.md`.
* Decisions made
    - Rendered verdict recommending **Option A**: split `include_paths` into `include_pages` (boolean, default `true`, Ruby `#include_pages?`) and `included_collections` (list of collection labels, default `["posts"]`, Ruby `#included_collections`), noting `collection_labels` as a typo-proof variant against removed `include_collections`.
    - Eliminated Option C (`collections`) because reusing Ruby `Configuration#collections` with an `Array` return value breaks hard-break safety (`[]` is truthy in Ruby).
    - Parked at `CREATIVE - COMPLETE (Low Confidence)` per Director guidance blocking this leaf for the Director's final decision.
* Insights
    - Under a combined list (Option B), no concise noun accurately names `"pages" ∪ site.collections.keys`, leaving readers unable to guess valid values without reading `README.md`.
    - Under Option A, adding a collection no longer risks accidentally dropping standalone pages, and `Census` and `ScopeBuilder` drop all `"pages"` sentinel checks.

## 2026-12-31 - PLAN - COMPLETE

* Work completed
    - Recorded Director's Q2 decision (Option A: `include_pages` + `included_collections`).
    - Completed full Level 3 implementation plan, TDD test plan, challenges/mitigations, and pre-mortem in `memory-bank/active/tasks.md`.
* Decisions made
    - Sequenced 9 implementation units bottom-up (`Configuration` -> `Entry`/`Summary`/`Preamble`/`Body` -> `Census` -> `Scope`/`ScopeBuilder` -> `Manifest` -> `Generator`/`Hooks` -> demo fixture & README custom-scopes spec -> prose docs -> full RSpec/SimpleCov/RuboCop/Mutant verification).
    - Verified `README.md` custom-scopes snippet via a `<!-- readme-plugin: custom-scopes -->` marker executed in a child Ruby process in `spec/readme_spec.rb` so `parse_readme_blocks` stays strict and global `scope_builders` stay isolated.
* Insights
    - Keeping `Configuration#flag` and `#list` on `@block[key]` avoids equivalent Mutant branches while `warn_invalid_values` uses `@block.key?(key)` so explicit `nil` values still warn.

## 2026-12-31 - BUILD - COMPLETE

* Work completed
    - Implemented all 9 units via TDD: standardized 8 config keys, `create_llm_sidecars` front matter, `Entry#page`, `Summary::Line#title`, `:llms_txt` / `:llms_full_txt` / `:sidecar` manifest kinds, value-kind validation, hard-break warnings for all 6 removed config keys and removed `llms:` front matter, `spec/readme_spec.rb` custom-scopes verification, and docs (`README.md`, `CONTRIBUTING.md`, `memory-bank/`).
    - Verified `ENFORCE_COVERAGE=1 bundle exec rspec` (281 examples, 0 failures, 100% line coverage), `bundle exec rubocop` (0 offenses), and `bundle exec mutant run` (3494/3494 kills, 100% mutation coverage).
* Decisions made
    - Iterated `@block.each` in `Configuration#warn_invalid_values` and used `instance_of?(TrueClass) || instance_of?(FalseClass)` in boolean checks to eliminate equivalent Mutant variants cleanly.
* Insights
    - Mutant specializes `is_a?(TrueClass)`/`is_a?(FalseClass)` to `instance_of?`, which is semantically identical because neither class can be subclassed in Ruby; writing `instance_of?` directly keeps 100% mutation coverage without ignores.

## 2026-12-31 - PREFLIGHT - COMPLETE (PASS WITH ADVISORY)

* Work completed
    - Validated the Level 3 plan against the current gem, specs, README, and creative decisions.
    - Wrote `memory-bank/active/.preflight-status` with first line `PASS WITH ADVISORY`.
* Decisions made
    - The plan is acceptable to build as-is. Advisories cover `include_paths` fixture translation after the split, pinning exact warning strings, leftover `entry.item` reads, and an optional full-build upgrade example.
* Insights
    - Specs that currently set `include_paths` without `pages` or `posts` must set `include_pages: false` after the split; renaming the key alone changes selection.

## 2026-12-31 - QA - COMPLETE (FAIL)

* Work completed
    - Reviewed `origin/main...HEAD` against the brief, plan, and creative decisions; re-ran RSpec with coverage, RuboCop, and Mutant, all clean.
    - Wrote `memory-bank/active/.qa-validation-status` with first line `FAIL`.
* Decisions made
    - Build must rerun: specs and the gemspec text still use the old output names `index` / `corpus`, against acceptance criterion 4. The plan stands.
* Insights
    - The plan's straggler search looked for the `:index` / `:corpus` symbols and missed helper names, example names, and gem metadata.

## 2026-12-31 - BUILD (QA REWORK) - COMPLETE

* Work completed
    - Renamed remaining `index` / `corpus` / `corpora` references in `spec/generator_spec.rb`, `spec/readme_spec.rb`, `spec/hooks_spec.rb`, and `jekyll-llm-sidecars.gemspec`.
    - Aligned `CONTRIBUTING.md` naming rule to include specs alongside config keys, methods, and symbols.
    - Re-verified `ENFORCE_COVERAGE=1 bundle exec rspec` (281 examples, 0 failures, 100% line coverage) and `bundle exec rubocop` (0 offenses); `lib/` untouched since 100% Mutant run.
* Decisions made
    - Kept `String#index` and Jekyll directory index filenames (`index.md` / `index.html`) untouched since they are Ruby/Jekyll names rather than alternate names for `llms.txt`.
* Insights
    - Checking gemspec metadata and spec helper/example names (not just `:symbol` patterns) is essential when enforcing a single-name-everywhere rule.

## 2026-12-31 - QA (SECOND RUN) - COMPLETE (PASS)

* Work completed
    - Reviewed `origin/main...HEAD` again; both prior blocking findings are resolved.
    - Re-ran RSpec with coverage (281 examples, 0 failures, 100%), RuboCop (no offenses), and Mutant (3494/3494, 100%).
    - Wrote `memory-bank/active/.qa-validation-status` with first line `PASS`.
* Decisions made
    - Acceptable as-is. Remaining items are advisories: one inaccurate private block parameter name, two inaccurate SumMem memories, and pull request breaking-change wording.

## 2026-12-31 - REFLECT - COMPLETE

* Work completed
    - Wrote full lifecycle reflection in `memory-bank/active/reflection/reflection-issue-26-standardize-names.md`.
    - Reconciled persistent memory-bank files (`productContext.md` skip, `systemPatterns.md` skip, surgical `techContext.md` update for `<!-- readme-plugin: ... -->` spec oracle).
* Decisions made
    - Recorded PR-description note to include the explicit old-to-new config key mapping and keep `feat!:` in the PR title for release-please.
* Insights
    - Whole-word straggler greps across `spec/` and `*.gemspec` (not just `:symbol` checks) prevent single-vocabulary QA regressions.
