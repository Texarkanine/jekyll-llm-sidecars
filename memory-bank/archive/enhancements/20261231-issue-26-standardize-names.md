---
task_id: issue-26-standardize-names
complexity_level: 3
date: 2026-12-31
status: completed
---

# TASK ARCHIVE: Standardize config keys and code names so each name says its type

## SUMMARY

Completed a breaking standardization of configuration keys, front-matter opt-out key, public Ruby surface, canonical output names, value-kind validation, hard-break migration warnings, and documentation across `jekyll-llm-sidecars` for [issue #26](https://github.com/Texarkanine/jekyll-llm-sidecars/issues/26). Every config key and Ruby reader now states whether it is a boolean or a list (and what that list holds), each of the three outputs (`llms.txt`, `llms-full.txt`, and `.md` sidecars) uses one canonical name everywhere, and `spec/readme_spec.rb` executes the `README.md` custom-scopes Ruby example against the new API.

## REQUIREMENTS

- Document a short naming rule in `memory-bank/systemPatterns.md` and `CONTRIBUTING.md` defining config and Ruby naming conventions for booleans, lists, and canonical output names.
- Keep `llm_sidecars:` as the `_config.yml` block name; do not reuse `llm_sidecars:` in front matter; replace `llms: false` with `create_llm_sidecars: false`.
- Rename all config keys so every key conveys its value kind and element type: split `include_paths` into `include_pages` (boolean, default `true`, `#include_pages?`) and `included_collections` (list of collection labels, default `["posts"]`, `#included_collections`) per Director Q2 decision; rename `create_markdown` → `create_sidecars`, `create_llms_full` → `create_llms_full_txt`, `include_categories` → `create_category_scopes`, `include_collections` → `create_collection_scopes`, and `exclude_paths` → `excluded_globs`.
- Rename Ruby surface names to match: `?` predicates on `Configuration`, `Entry#page` / `Entry.new(page:)`, `Summary::Line#title`, `Manifest::Row` kinds `:llms_txt` / `:llms_full_txt` / `:sidecar`, and matching `Manifest` and `Generator` helpers.
- Audit mechanism classes (`Census`, `Manifest`, `Body`, `Preamble`, `Summary`, `BuildState`, etc.) and rename only when a replacement is clearer.
- Validate configuration value kinds (warn and fall back to default on non-boolean for boolean keys or non-`Array` for list keys) and front-matter `create_llm_sidecars` value kind.
- Hard-break all 6 removed config keys and removed `llms:` front matter: old keys stop taking effect and log a `Jekyll LLM Sidecars:` warning naming the replacement key(s).
- Update `README.md`, `spec/fixtures/demo-site/_config.yml`, `jekyll-llm-sidecars.gemspec`, `CONTRIBUTING.md`, `memory-bank/` persistent files, and specs; verify the README custom-scopes snippet in `spec/readme_spec.rb`; commit as a breaking conventional commit (`feat!:`).

## IMPLEMENTATION

### Creative Decisions Inlined

#### Q1 — Core Naming Rule, Output Vocabulary, Public Ruby Surface, Validation, and Mechanism Classes (High Confidence)

- **Options evaluated:** (A) Verb phrase = boolean (`create_*`/`include_*`, Ruby `?`) + plural noun phrase = list (`excluded_globs`, `included_collections`); (B) `create_*` = boolean + `include_*`/`exclude_*` = list; (C) `enable_*` / `*_list` prefixes/suffixes. Output trio `llms_txt` / `llms_full_txt` / `sidecars` (`:sidecar`) vs keeping shortened `llms_full`. `Entry#page` vs `Entry#document`; `Summary::Line#title` vs `#link_text`. Initialize-time kind validation with default fallback vs warn-and-coerce.
- **Selected:** Option A + filename-faithful output trio (`llms_txt`, `llms_full_txt`, `sidecars`/`:sidecar`) + `Entry#page` + `Summary::Line#title` + initialize-time validation falling back to defaults + keep all 13 mechanism class names (`Configuration`, `Census`, `Entry`, `Summary`, `Body`, `Preamble`, `Scope`, `ScopeBuilder`, `Manifest`, `BuildState`, `Generator`, `UrlFilterHost`, `Hooks`).
- **Rationale & tradeoff:** Option A provides an exact 1:1 config-to-Ruby mapping (`?` appended for booleans), prevents collisions with removed keys (`include_collections` vs `included_collections`), avoids unsafe Ruby truthiness coercion (`"false"` is truthy), and keeps concise established mechanism class names while unifying internal method/symbol names. Tradeoff: `create_llms_full` breaks to `create_llms_full_txt` and scalar strings passed to list keys warn and fall back to defaults rather than wrapping via `Array(...)`.

#### Q2 — Whether `include_paths` Splits into a Pages On/Off Setting Plus a Collection List (Director-Gated)

- **Options evaluated:** (A) Split into `include_pages` (boolean, default `true`) + `included_collections` (list of collection labels, default `["posts"]`), with `collection_labels` noted as a typo-proof variant; (B) Keep a single combined list `included_sources` (default `["pages", "posts"]`); (C) Split into `include_pages` + `collections`.
- **Director resolution:** **Option A (`include_pages` + `included_collections`; do not use `collection_labels` or `included_sources`)**.
- **Rationale & tradeoff:** Option C was eliminated because reusing `Configuration#collections` to return an `Array` makes un-updated `if config.collections` checks silently truthy even for `[]`. Option B leaves no concise noun that honestly names `"pages" ∪ site.collections.keys` and retains `"pages"` magic sentinels in `Census` and `ScopeBuilder`. Option A matches Jekyll's `site.pages` vs `site.collections` model, eliminates `"pages"` sentinels, and keeps standalone pages enabled when users add custom collections, at the cost of an 8th config key and 2 lines for a collection-only site.

### Key Files Modified

- `lib/jekyll-llm-sidecars/configuration.rb`: Defined `DEFAULT_INCLUDED_COLLECTIONS`, `DEFAULT_EXCLUDED_GLOBS`, `BOOLEAN_KEYS`, `LIST_KEYS`, `KNOWN_KEYS`, and `RENAMED_KEYS`; implemented the 8 new readers (`#create_sidecars?`, `#create_llms_txt?`, `#create_llms_full_txt?`, `#create_category_scopes?`, `#create_collection_scopes?`, `#include_pages?`, `#included_collections`, `#excluded_globs`), `#warn_keys` (removed-key vs unknown-key warnings), and `#warn_invalid_values` (single `@block.each` pass with `instance_of?(TrueClass) || instance_of?(FalseClass)` and `is_a?(Array)` checks, falling back to defaults).
- `lib/jekyll-llm-sidecars/entry.rb`, `summary.rb`, `preamble.rb`, `body.rb`: Renamed `Entry#item`/`item:` to `Entry#page`/`page:`, `Summary::Line#name` to `Summary::Line#title`, and updated `Preamble` and `Body` accordingly.
- `lib/jekyll-llm-sidecars/census.rb`: Split selection into `include_pages?` (`@site.pages`) + `included_collections` (pure `site.collections` keys with no `"pages"` sentinel); switched opt-out to `page.data["create_llm_sidecars"]` with non-boolean validation and hard-break warnings for removed `page.data["llms"]` (preserving `data[...]` bracket access for `Page#[]` isolation and Jekyll `defaults`).
- `lib/jekyll-llm-sidecars/scope.rb`, `scope_builder.rb`: Updated to `entry.page`, `#create_category_scopes?`, `#create_collection_scopes?`, and `#included_collections`.
- `lib/jekyll-llm-sidecars/manifest.rb`, `generator.rb`: Unified row kinds to `:llms_txt`, `:llms_full_txt`, and `:sidecar`, and renamed `add_indexes`/`add_corpora`/`index_*`/`corpus_*` helpers to `add_llms_txt`/`add_llms_full_txt`/`llms_txt_*`/`llms_full_txt_*`.
- `spec/*_spec.rb`, `spec/fixtures/demo-site/_config.yml`: Updated all unit and integration specs in bottom-up TDD order, added removed-key and value-kind validation specs, added a full `process_site` upgrade spec in `spec/generator_spec.rb`, and added `<!-- readme-plugin: custom-scopes -->` child-process execution in `spec/readme_spec.rb`.
- `README.md`, `CONTRIBUTING.md`, `jekyll-llm-sidecars.gemspec`, `memory-bank/systemPatterns.md`, `memory-bank/productContext.md`, `memory-bank/techContext.md`: Documented the naming rule and updated all keys, examples, metadata, and standing contracts.

## TESTING

- **Preflight (`/niko-preflight`, Grok 4.7 High):** `PASS WITH ADVISORY`. Advisories (splitting `include_paths` fixtures that omitted pages, pinning exact warning strings for Mutant, and adding a full `process_site` upgrade spec) were all applied during Build.
- **RSpec + SimpleCov (`ENFORCE_COVERAGE=1 bundle exec rspec`):** 281 examples, 0 failures, 462/462 lines (100.00% line coverage).
- **RuboCop (`bundle exec rubocop`):** 30 files inspected, 0 offenses.
- **Mutant (`bundle exec mutant run`):** 96 subjects, 3494/3494 mutations killed, 0 alive, 0 timeouts (100.00% mutation coverage).
- **QA (`/niko-qa`, Claude Sonnet 5.6 High):** First run returned `FAIL` on two renaming gaps (`index`/`corpus` still present in spec helpers/variables/descriptions and `jekyll-llm-sidecars.gemspec`, plus `CONTRIBUTING.md` omitting specs from its naming rule). After addressing those in a Build rework pass, the second QA run returned `PASS` with all 8 acceptance criteria verified.

## LESSONS LEARNED

- Mutant specializes `value.is_a?(TrueClass)` and `value.is_a?(FalseClass)` to `instance_of?`, which is semantically identical because Ruby forbids subclassing `TrueClass` and `FalseClass`; writing `instance_of?` directly achieves 100% mutation coverage without ignore patterns.
- Iterating `@block.each` in `Configuration#warn_invalid_values` eliminates redundant `key?` + `[]`/`fetch` lookup mutants while still warning on explicit `nil` values for known keys.
- Front-matter checks must continue using `page.data[...]` bracket access (not `Page#[]` or `Hash#fetch`) paired with `page.data.key?(...) || !value.nil?` so both Jekyll `defaults` (`default_proc`) and explicit YAML `nil` keys behave consistently.

## PROCESS IMPROVEMENTS

- When planning a repo-wide terminology rename, run a whole-word straggler grep across `lib/`, `spec/`, `*.gemspec`, `README.md`, `CONTRIBUTING.md`, and `memory-bank/` before invoking QA — not only a `:symbol` regex — so spec helper/example names and gem metadata are caught before the first QA pass.

## TECHNICAL IMPROVEMENTS

- Optional minor cleanup noted as a QA advisory: `Generator#site_destinations` uses block parameter name `page` on `site.each_site_file`, which yields pages, documents, and static files (`file` or `item` is slightly more accurate).
- Optional SumMem cleanup noted as a QA advisory: the SumMem note wording `"old keys warn+fail hard"` means hard-break ignore (warns and ignores without failing the Jekyll build); clarify if editing SumMem later.

## NEXT STEPS

- Open the pull request for `feat/issue-26` outside `/niko` with a `feat!:` PR title (for release-please `CHANGELOG.md` and pre-1.0 minor bump) and include the explicit old-to-new config and front-matter key mapping table in the PR body.
