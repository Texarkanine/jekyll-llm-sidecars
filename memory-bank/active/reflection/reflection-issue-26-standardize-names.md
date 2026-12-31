---
task_id: issue-26-standardize-names
date: 2026-12-31
complexity_level: 3
---

# Reflection: Standardize config keys and code names so each name says its type

## Summary

Standardized all `llm_sidecars:` configuration keys, the front-matter opt-out (`create_llm_sidecars`), the public Ruby API (`Configuration` predicates and list readers, `Entry#page`, `Summary::Line#title`, `Manifest::Row` kinds `:llms_txt`/`:llms_full_txt`/`:sidecar`), value-kind validation, hard-break warnings for all removed keys, README/gemspec/docs, and live README custom-scopes snippet verification, reaching 100% RSpec line coverage, 0 RuboCop offenses, and 100% Mutant coverage (3494/3494 kills) after one QA rework pass.

## Requirements vs Outcome

All 8 acceptance criteria from [issue #26](https://github.com/Texarkanine/jekyll-llm-sidecars/issues/26) and every piece of Director guidance (including the Q2 Option A split into `include_pages` + `included_collections`) were delivered. No requirements were dropped or descoped. A breaking conventional commit (`feat!:`) was created on `feat/issue-26`, and no pull request was opened during `/niko`.

## Plan Accuracy

The bottom-up 9-unit TDD sequence (`Configuration` → `Entry`/`Summary`/`Preamble`/`Body` → `Census` → `Scope`/`ScopeBuilder` → `Manifest` → `Generator`/`Hooks` → demo fixture & README custom-scopes spec → prose docs → full verification) executed without reordering or interface rework. Preflight accurately caught two non-obvious adjustments before Build: translating `include_paths` fixtures that excluded pages into `include_pages: false` + `included_collections`, and adding a full `process_site` upgrade integration example. One planning gap materialized during QA: the Pre-Mortem straggler grep checked for `:index`/`:corpus` symbols and old config keys, missing plain-word `index`/`corpus`/`corpora` identifiers in spec helpers, example descriptions, and `jekyll-llm-sidecars.gemspec`.

## Creative Phase Review

- **Q1 (Core Naming Rule, Output Vocabulary, Public Ruby Surface, Validation, Mechanism Classes):** Held up cleanly throughout Build and QA. Separating verb-phrase booleans (`create_*`, `include_*` → Ruby `?`) from plural-noun-phrase lists (`included_collections`, `excluded_globs`) gave an exact 1:1 config-to-Ruby mapping with zero collisions against removed keys, and keeping all 13 mechanism class names (`Census`, `Manifest`, `Entry`, `Summary`, `Body`, `Preamble`, `Scope`, `ScopeBuilder`, `BuildState`, `Generator`, `UrlFilterHost`, `Hooks`, `Configuration`) avoided bureaucratic churn.
- **Q2 (Splitting `include_paths` — Director-gated):** Pausing at the `CREATIVE - COMPLETE (Low Confidence)` gate worked cleanly. Under Director-approved Option A (`include_pages` + `included_collections`), eliminating the `"pages"` sentinel simplified both `Census` and `ScopeBuilder`, and rejecting Option C (`collections`) prevented a silent Ruby truthiness bug on un-updated `if config.collections` callers.

## Build & QA Observations

- Unit-by-unit TDD proceeded smoothly; every unit went green on its first implementation pass.
- Initial Mutant run killed 3514/3524 mutations (99.71%); the 10 survivors fell cleanly into Bucket A (`is_a?(TrueClass)`/`is_a?(FalseClass)` specialized to `instance_of?`, and `@block[key]` after `@block.key?(key)` eliminated by iterating `@block.each`) and Bucket B (`next`-vs-`break` ordering tests in `spec/configuration_spec.rb` and `spec/census_spec.rb`). After fixing those, Mutant reached 3494/3494 (100.00%).
- First QA pass caught two real single-vocabulary gaps (`index`/`corpus` left in spec helpers/variables/descriptions and in `jekyll-llm-sidecars.gemspec`, plus `CONTRIBUTING.md` omitting specs from its naming rule). Addressing those in a focused Build rework pass brought the second QA run to a clean `PASS`.

## Cross-Phase Analysis

- Preflight advisories directly prevented fixture-translation mistakes in Units 3 and 6 and prompted a valuable end-to-end upgrade test in `spec/generator_spec.rb`.
- Conversely, an overly narrow straggler-check regex in the Plan's Pre-Mortem (`:index`/`:corpus` symbols instead of whole-word `index`/`corpus`/`corpora` across `spec/` and `*.gemspec`) carried through Build and became the exact cause of the first QA failure. Broadening mechanical straggler searches at Plan/Pre-Mortem time avoids a full QA round-trip.

## Insights

### Technical
- In Ruby under Mutant, `value.is_a?(TrueClass) || value.is_a?(FalseClass)` yields equivalent surviving mutations to `instance_of?` because neither boolean class can be subclassed; writing `instance_of?(TrueClass) || instance_of?(FalseClass)` directly achieves 100% mutation coverage without ignore patterns.
- Iterating `@block.each` in `Configuration#warn_invalid_values` avoids redundant `key?` + `[]`/`fetch` lookup mutations while still catching explicit `nil` values on known keys.
- Front-matter checks must keep `page.data[...]` bracket access (preserving `Page#[]` subclass isolation and Jekyll `defaults` via `data.default_proc`), pairing `page.data.key?(...) || !value.nil?` to catch explicit YAML `nil` keys without breaking `defaults`.

### Process
- When enforcing a repo-wide terminology rename, include `*.gemspec`, spec helper/variable names, and spec descriptions in the post-build straggler grep — not just `lib/` symbols and `README.md`.
- Note for PR description: include an explicit old-to-new key table (including the `include_paths` → `include_pages` + `included_collections` split) and keep `feat!:` in the PR title so release-please generates a clear migration entry in `CHANGELOG.md`.
