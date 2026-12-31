# Task: Standardize config keys and code names so each name says its type

* Task ID: issue-26-standardize-names
* Complexity: Level 3
* Type: feature (breaking refactor)

Standardize configuration keys, front-matter opt-out key, public Ruby API surface, canonical output names, and value-kind / old-key warnings across `jekyll-llm-sidecars` per [issue #26](https://github.com/Texarkanine/jekyll-llm-sidecars/issues/26) and Director guidance.

## Pinned Info

### Config, Ruby Surface, and Pipeline Vocabulary

Pins the single canonical mapping across `_config.yml`, front matter, Ruby components, and `Manifest::Row` kinds so every implementation unit uses identical names.

```mermaid
flowchart LR
    Config["_config.yml llm_sidecars:<br>create_llms_txt<br>create_llms_full_txt<br>create_sidecars<br>create_category_scopes<br>create_collection_scopes<br>include_pages<br>included_collections<br>excluded_globs"]
    FM["Front matter:<br>create_llm_sidecars: false<br>(old llms: warns & ignored)"]
    CfgObj["Configuration<br>#create_llms_txt?<br>#create_llms_full_txt?<br>#create_sidecars?<br>#create_category_scopes?<br>#create_collection_scopes?<br>#include_pages?<br>#included_collections<br>#excluded_globs"]
    Census["Census<br>Entry.new(page:, ...)<br>Summary::Line(:title, :notes)"]
    Scope["ScopeBuilder & Scope<br>register_scope_builder<br>entry.page"]
    Manifest["Manifest<br>Row kinds:<br>:llms_txt<br>:llms_full_txt<br>:sidecar"]
    Gen["Generator & Hooks<br>llms_txt_text<br>llms_full_txt_text<br>sidecars + alternate links"]

    Config --> CfgObj
    FM --> Census
    CfgObj --> Census
    CfgObj --> Scope
    CfgObj --> Manifest
    Census --> Scope
    Census --> Manifest
    Scope --> Manifest
    Manifest --> Gen
```

## Component Analysis

### Affected Components

- `Configuration` (`lib/jekyll-llm-sidecars/configuration.rb`): Reads the `llm_sidecars:` block in `_config.yml`, warns on non-mapping blocks and unknown keys, and exposes option readers. → Replace config keys with the 8 rule-compliant keys (`create_llms_txt`, `create_llms_full_txt`, `create_sidecars`, `create_category_scopes`, `create_collection_scopes`, `include_pages`, `included_collections`, `excluded_globs`), rename boolean readers to `?` predicates and list readers to `#included_collections` and `#excluded_globs`, validate value kinds once in `#initialize` (warn + fall back to default), and emit hard-break warnings via `RENAMED_KEYS` for all 6 removed config keys without duplicate unknown-key warnings.
- `Entry` (`lib/jekyll-llm-sidecars/entry.rb`): Interns one object per selected Jekyll page/document with lazy `summary`, `preamble`, and `body` slots. → Rename `item:` keyword and `#item` reader to `page:` and `#page`.
- `Summary` (`lib/jekyll-llm-sidecars/summary.rb`): Computes `Summary::Line` link text and one-line notes from stored Jekyll metadata. → Rename `Summary::Line` field `:name` to `:title` and internal `item` parameters to `page`.
- `Preamble` (`lib/jekyll-llm-sidecars/preamble.rb`): Builds the shared H1 + post date/author heading block from `entry.summary` and `entry.page`. → Read `entry.summary.title` and `entry.page`, and update doc comment terminology (`llms-full.txt` instead of `corpus`).
- `Body` (`lib/jekyll-llm-sidecars/body.rb`): Renders source body and excerpt Liquid once. → Rename internal `item` parameter to `page` for consistency; behavior unchanged.
- `Census` (`lib/jekyll-llm-sidecars/census.rb`): Selects published pages/documents, filters out opted-out and excluded items, warns on unknown labels and unwritable collections, and registers one `Entry` per selected item. → Consume `#include_pages?`, `#included_collections`, and `#excluded_globs`; remove `"pages"` sentinel from collection lookups and unknown-label warnings; replace `llms: false` with `create_llm_sidecars: false` (via `page.data[...]`); warn and ignore removed `llms:` front matter naming `create_llm_sidecars`; warn and ignore non-boolean `create_llm_sidecars` values; construct `Entry.new(page:, ...)`.
- `Scope` & `ScopeBuilder` (`lib/jekyll-llm-sidecars/scope.rb`, `lib/jekyll-llm-sidecars/scope_builder.rb`): Defines `Scope`, `JekyllLlmSidecars.register_scope_builder`, and builds root, category, collection, and custom scopes. → Update to `entry.page`, `#create_category_scopes?`, `#create_collection_scopes?`, and `#included_collections`. Keep `Scope.new(path_prefix:, title:, description:, entries:)` and `register_scope_builder` block signature unchanged.
- `Manifest` (`lib/jekyll-llm-sidecars/manifest.rb`): Plans output paths (`Manifest::Row`), enforces collision checks, and tags each row with a `kind`. → Replace `:index` / `:corpus` / `:sidecar` with `:llms_txt` / `:llms_full_txt` / `:sidecar`, rename `#add_indexes` / `#add_corpora` to `#add_llms_txt` / `#add_llms_full_txt`, and consume `#create_llms_txt?`, `#create_llms_full_txt?`, `#create_sidecars?`, and `entry.page`.
- `Generator` (`lib/jekyll-llm-sidecars/generator.rb`): Orchestrates `Configuration` → `Census` → `ScopeBuilder` → `Manifest`, checks sidecar occupation, renders outputs, and writes `BuildState`. → Dispatch on `:llms_txt`, `:llms_full_txt`, `:sidecar`; rename `index_*` / `corpus_*` private helpers to `llms_txt_*` / `llms_full_txt_*`; use `entry.page` and `line.title`.
- `Hooks` (`lib/jekyll-llm-sidecars/hooks.rb`): Injects alternate links, preserves destinations during clean, and writes files. → No public API changes; verified untouched behavior across full integration suite.
- Specs (`spec/*_spec.rb`, `spec/fixtures/demo-site/_config.yml`): Unit, integration, and README demo verification specs. → Update all existing specs to the new keys/API, add tests for removed-key warnings, value-kind warnings, `include_pages` / `included_collections` split behavior, `create_llm_sidecars` / removed `llms:` front matter, and add a `spec/readme_spec.rb` test executing the `README.md` custom-scopes Ruby snippet against a tagged Jekyll site.
- Documentation (`README.md`, `CONTRIBUTING.md`, `memory-bank/systemPatterns.md`, `memory-bank/productContext.md`): User-facing contract and contributor conventions. → Write the short naming rule in `memory-bank/systemPatterns.md` and `CONTRIBUTING.md`; update `README.md` (config table, demo config, front-matter opt-out, custom-scopes example, troubleshooting, prose), `spec/fixtures/demo-site/_config.yml`, and `memory-bank/productContext.md`.

### Cross-Module Dependencies

- `Generator#generate` → `Configuration.new` → `Census.call` → `ScopeBuilder.call` → `Manifest.build` → `BuildState.new` → `Hooks`.
- `Census` depends on `Configuration` (`#include_pages?`, `#included_collections`, `#excluded_globs`), `Entry`, `Summary`, `Body`, and `Preamble`.
- `ScopeBuilder` depends on `Configuration` (`#create_category_scopes?`, `#create_collection_scopes?`, `#included_collections`), `Scope`, `Entry` (`#page`), and `JekyllLlmSidecars.scope_builders`.
- `Manifest` depends on `Configuration` (`#create_llms_txt?`, `#create_llms_full_txt?`, `#create_sidecars?`), `Scope`, and `Entry` (`#page`).
- `Preamble` depends on `Entry` (`#page`, `#summary`) and `Summary::Line` (`#title`).
- `Generator` depends on `Manifest::Row` (`:llms_txt`, `:llms_full_txt`, `:sidecar`), `Scope`, `Entry` (`#page`, `#summary`, `#preamble`, `#body`), and `Summary::Line` (`#title`, `#notes`).
- `spec/readme_spec.rb` verifies `README.md` demo markers against `spec/fixtures/demo-site/` and runs the marked `README.md` custom-scopes Ruby snippet.

### Boundary Changes

- **Breaking `_config.yml` schema (`llm_sidecars:`):** `create_markdown` → `create_sidecars`, `create_llms_full` → `create_llms_full_txt`, `include_categories` → `create_category_scopes`, `include_collections` → `create_collection_scopes`, `include_paths` → `include_pages` + `included_collections`, `exclude_paths` → `excluded_globs`. Removed keys no longer take effect and emit migration warnings naming the replacement(s). Non-boolean values on boolean keys and non-`Array` values on list keys warn and fall back to defaults.
- **Breaking front-matter schema:** `llms: false` stops opting pages out and logs a warning naming `create_llm_sidecars`; `create_llm_sidecars: false` is the opt-out key. Non-boolean `create_llm_sidecars` values warn and keep the page included.
- **Breaking public Ruby API:** `Configuration` exposes `#create_llms_txt?`, `#create_llms_full_txt?`, `#create_sidecars?`, `#create_category_scopes?`, `#create_collection_scopes?`, `#include_pages?`, `#included_collections`, `#excluded_globs`; `Entry` exposes `#page` (`Entry.new(page:, ...)`); `Summary::Line` exposes `#title` and `#notes`; `Manifest::Row#kind` uses `:llms_txt`, `:llms_full_txt`, `:sidecar`; `Manifest` exposes `#add_llms_txt`, `#add_llms_full_txt`, `#add_sidecars`.

### Invariants and Constraints

- Must keep `llm_sidecars:` as the `_config.yml` block name.
- Must not reuse `llm_sidecars:` in front matter; front-matter opt-out is `create_llm_sidecars: false`.
- Must hard-break all 6 removed config keys and the removed `llms:` front-matter key: old keys never take effect, and each logs a `Jekyll LLM Sidecars:` warning naming the new key(s).
- Must preserve all `memory-bank/systemPatterns.md` invariants: single generator pass, `Entry` object-identity interning and compute-once slots, `page.write?` enforcement, decoded destination paths vs preserved percent-encoded public hrefs via `UrlFilterHost`, `build_state` clean-hook preservation outside `site.static_files`, and `page.data[...]` bracket access (never `Page#[]` or `Hash#fetch` on `page.data`).
- Must keep all 13 mechanism class/module names (`Census`, `Manifest`, `Body`, `Preamble`, `Summary`, `BuildState`, etc.).
- Must maintain 100% SimpleCov line coverage (`ENFORCE_COVERAGE=1 bundle exec rspec`), clean RuboCop (`bundle exec rubocop`), and 100% Mutant coverage (`bundle exec mutant run`).
- Must commit the breaking implementation with a breaking conventional commit (`feat!:`) so release-please updates `CHANGELOG.md`.
- Must not open a pull request during `/niko`.

## Open Questions

- [x] **Q1: Core Naming Rule, Output Vocabulary, Public Ruby Surface, Value Validation, and Mechanism Classes** → Resolved: Verb phrases (`create_*`/`include_*`) for booleans (Ruby `?`), plural noun phrases (`excluded_globs`, `included_collections`) for lists, canonical output names `llms_txt` / `llms_full_txt` / `sidecars` (`:sidecar`), `Entry#page`, `Summary::Line#title`, initialize-time kind validation falling back to defaults, and all 13 mechanism class names kept (see `memory-bank/active/creative/creative-naming-rule-and-vocabulary.md`).
- [x] **Q2: Whether `include_paths` Splits into a Pages On/Off Setting Plus a Collection List** → Resolved by Director decision (Option A): Split `include_paths` into `include_pages` (boolean, default `true`, Ruby `#include_pages?`) and `included_collections` (list of collection-label strings, default `["posts"]`, Ruby `#included_collections`); do not use `collection_labels` or `included_sources` (see `memory-bank/active/creative/creative-include-paths-split.md`).

## Test Plan (TDD)

### Behaviors to Verify

#### `Configuration` (`spec/configuration_spec.rb`)
- Default readers when `llm_sidecars` is absent: `#create_sidecars?` (`true`), `#create_llms_txt?` (`true`), `#create_llms_full_txt?` (`false`), `#create_category_scopes?` (`false`), `#create_collection_scopes?` (`false`), `#include_pages?` (`true`), `#included_collections` (`["posts"]`), `#excluded_globs` (`["/README.md", "/CHANGELOG.md", "/404.html", "/assets/**/*"]`).
- Explicit valid overrides: setting each boolean key to its non-default boolean changes the predicate; setting `included_collections` replaces `["posts"]` and deduplicates in first-seen order; setting `excluded_globs` replaces default (including `[]`); Hash subclass and Array subclass are accepted without warnings; old top-level `llms_txt:` block is ignored; non-mapping `llm_sidecars:` logs one warning and uses defaults.
- Known keys emit zero warnings when all 8 known keys have valid value kinds.
- Unknown typo keys (not in `KNOWN_KEYS` or `RENAMED_KEYS`) log `"Unknown llm_sidecars option <inspect>; it will be ignored"`.
- Removed config keys (`create_markdown`, `create_llms_full`, `include_categories`, `include_collections`, `include_paths`, `exclude_paths`): each logs one warning naming the removed key and its replacement (`create_sidecars`, `create_llms_full_txt`, `create_category_scopes`, `create_collection_scopes`, `include_pages and included_collections`, `excluded_globs`), does NOT also log an unknown-option warning, and does NOT take effect (defaults remain active).
- Non-boolean value on any boolean key (`"false"`, `"true"`, `1`, `nil`, `[]`): logs one warning naming the key, `"boolean"`, and value class during `#initialize`, and the predicate falls back to its default.
- Non-`Array` value on any list key (`"garden"`, `true`, `nil`, `{}`): logs one warning naming the key, `"list"`, and value class during `#initialize`, and the list reader falls back to its default.

#### `Entry`, `Summary`, `Preamble`, `Body` (`spec/entry_spec.rb`, `spec/summary_spec.rb`, `spec/preamble_spec.rb`, `spec/body_spec.rb`)
- `Entry.new(page:, summary_computer:, body_computer:, preamble_computer:)` interns by `page` object identity, exposes `Entry#page`, and lazily fills `summary`, `body`, and `preamble` once.
- `Summary.line(page)` returns `Summary::Line` with `#title` (stored title or filename/basename fallback) and `#notes`.
- `Preamble.call(entry)` reads `entry.summary.title` and `entry.page` without recomputing `Summary.line`.
- `Body.call(page)` and `Body.render(page, content)` preserve existing Liquid rendering behavior.

#### `Census` (`spec/census_spec.rb`)
- Default site includes standalone pages and `posts`, skipping other collections.
- `include_pages: false` omits standalone pages while keeping `posts` (and any `included_collections`).
- `included_collections: []` omits `posts` while keeping standalone pages when `include_pages` is `true`.
- `included_collections: ["garden"]` with `include_pages: false` includes only `garden` docs; deduplicates repeated labels; skips `write? == false` documents and warns once per unwritable listed collection.
- Unknown collection label in `included_collections` (including `"pages"` or `"post"`) logs `"Unknown included_collections label <inspect>; no such collection, it will be ignored"` once per distinct unknown label.
- Front matter `create_llm_sidecars: false` omits the page without warnings; `create_llm_sidecars: true` keeps the page without warnings; omitted `create_llm_sidecars` keeps the page even if a `Page` subclass overrides `#[]` to return `false`; Jekyll front-matter `defaults` setting `create_llm_sidecars: false` omits matching pages.
- Non-boolean `create_llm_sidecars` in front matter (e.g. `"false"` or explicit empty `create_llm_sidecars:` yielding `nil`) logs a warning naming `create_llm_sidecars`, `page.relative_path`, and value class, and keeps the page included.
- Removed front matter `llms:` (`llms: false`, `llms: true`, explicit `llms:` nil, or via Jekyll `defaults`) logs a warning naming `page.relative_path` and `create_llm_sidecars`, and does NOT opt the page out (hard break).
- `excluded_globs` matches URL, `/#{relative_path}`, and full disk `path` using `File::FNM_PATHNAME`.

#### `Scope` and `ScopeBuilder` (`spec/scope_spec.rb`)
- `Scope` sorts entries via `entry.page` date and relative path.
- `ScopeBuilder.call` builds category scopes only when `create_category_scopes?` is `true`, builds collection scopes only when `create_collection_scopes?` is `true` for writeable non-`posts` labels in `included_collections`, and runs registered scope builders passing `(site, configuration, entries)`.

#### `Manifest` (`spec/manifest_spec.rb`)
- `Manifest.build` creates `:llms_txt` rows when `create_llms_txt?` is true, `:llms_full_txt` rows when `create_llms_full_txt?` is true (Markdown entries only), and `:sidecar` rows when `create_sidecars?` is true (Markdown entries only).
- `Manifest#add`, `#add_llms_txt`, `#add_llms_full_txt`, `#add_sidecars` enforce unique output paths (`Manifest::Collision`).

#### `Generator`, `Hooks`, and `README` Integration (`spec/generator_spec.rb`, `spec/hooks_spec.rb`, `spec/readme_spec.rb`)
- Full `process_site` builds produce identical `llms.txt`, `llms-full.txt`, sidecars, and `<link rel="alternate">` tags under the new config keys (`create_llms_full_txt`, `create_sidecars`, `create_category_scopes`, `create_collection_scopes`, `include_pages`, `included_collections`, `excluded_globs`).
- `spec/readme_spec.rb` verifies all `<!-- demo-* -->` blocks in `README.md` against `spec/fixtures/demo-site/` AND extracts and executes the `README.md` custom-scopes Ruby example (`<!-- readme-plugin: custom-scopes -->`) in an isolated child Ruby process against a tagged site, verifying `/tags/foo/llms.txt` lists the tagged post.

### Test Infrastructure

- Framework: RSpec 3 (`bundle exec rspec`, `ENFORCE_COVERAGE=1 bundle exec rspec` for 100% SimpleCov line coverage), RuboCop (`bundle exec rubocop`), Mutant 0.17 (`bundle exec mutant run` targeting `JekyllLlmSidecars*`).
- Test location: `spec/*_spec.rb`, `spec/support/site_fixtures.rb`, `spec/fixtures/demo-site/`.
- Conventions: `describe "#method"` / `describe ".method"` nesting required for Mutant subject selection; no `send`/`__send__` on private methods; no stubbing SUT.
- New test files: none (all new cases belong in existing `spec/*_spec.rb` suites).

### Integration Tests

- `spec/generator_spec.rb`: Full `Jekyll::Site#process` covering `Configuration` → `Census` → `ScopeBuilder` → `Manifest` → `Generator` → `Hooks` with all new config keys, front-matter opt-out, and output kinds.
- `spec/hooks_spec.rb`: Post-render alternate-link injection, cleanup preservation, and binary writes under new config keys.
- `spec/readme_spec.rb`: End-to-end demo-site fixture verification, sibling-plugin isolation (`jekyll-sitemap`, `jekyll-feed`, `jekyll-redirect-from`), and live execution of the `README.md` custom-scopes example in a child Ruby process.

## Implementation Plan

### 1. `Configuration` — executable

- Files: `lib/jekyll-llm-sidecars/configuration.rb`, `spec/configuration_spec.rb`
- Creative ref: `memory-bank/active/creative/creative-naming-rule-and-vocabulary.md`, `memory-bank/active/creative/creative-include-paths-split.md`

1. Stub tests: Add empty `describe` blocks and `it` placeholders in `spec/configuration_spec.rb` for `#create_sidecars?`, `#create_llms_txt?`, `#create_llms_full_txt?`, `#create_category_scopes?`, `#create_collection_scopes?`, `#include_pages?`, `#included_collections`, `#excluded_globs`, removed-key warnings (`RENAMED_KEYS`), and value-kind warnings (boolean and list keys).
2. Stub interface: Update `lib/jekyll-llm-sidecars/configuration.rb` with new constants (`DEFAULT_INCLUDED_COLLECTIONS`, `DEFAULT_EXCLUDED_GLOBS`, `BOOLEAN_KEYS`, `LIST_KEYS`, `KNOWN_KEYS`, `RENAMED_KEYS`) and stubbed method signatures (`#create_sidecars?`, `#create_llms_txt?`, `#create_llms_full_txt?`, `#create_category_scopes?`, `#create_collection_scopes?`, `#include_pages?`, `#included_collections`, `#excluded_globs`) with YARD doc comments.
3. Write tests and run red: Fill out all assertions in `spec/configuration_spec.rb` (updating existing examples and implementing all new removed-key and value-kind tests) and run `bundle exec rspec spec/configuration_spec.rb` to confirm failures.
4. Write code and run green: Implement `Configuration#initialize`, `#warn_keys`, `#warn_invalid_values`, `#boolean?`, `#flag`, `#list`, and all 8 readers in `lib/jekyll-llm-sidecars/configuration.rb`; run `bundle exec rspec spec/configuration_spec.rb` until green.

### 2. `Entry`, `Summary`, `Preamble`, and `Body` — executable

- Files: `lib/jekyll-llm-sidecars/entry.rb`, `lib/jekyll-llm-sidecars/summary.rb`, `lib/jekyll-llm-sidecars/preamble.rb`, `lib/jekyll-llm-sidecars/body.rb`, `spec/entry_spec.rb`, `spec/summary_spec.rb`, `spec/preamble_spec.rb`, `spec/body_spec.rb`
- Creative ref: `memory-bank/active/creative/creative-naming-rule-and-vocabulary.md`

1. Stub tests: Update `spec/entry_spec.rb` (`describe "#page"`), `spec/summary_spec.rb`, and `spec/preamble_spec.rb` describe/example structure for `Entry#page` / `Entry.new(page:)` and `Summary::Line#title`.
2. Stub interface: Update signatures and doc comments in `Entry` (`.new(page:, ...)`, `#initialize(page:, ...)`, `attr_reader :page`), `Summary::Line` (`Data.define(:title, :notes)`), `Preamble`, and `Body` (`page` parameter).
3. Write tests and run red: Update assertions in `spec/entry_spec.rb`, `spec/summary_spec.rb`, and `spec/preamble_spec.rb` to use `page:` / `.page` and `.title`; run `bundle exec rspec spec/entry_spec.rb spec/summary_spec.rb spec/preamble_spec.rb spec/body_spec.rb` and verify failures.
4. Write code and run green: Complete implementations in `entry.rb`, `summary.rb`, `preamble.rb`, and `body.rb`; run those 4 spec files until green.

### 3. `Census` — executable

- Files: `lib/jekyll-llm-sidecars/census.rb`, `spec/census_spec.rb`
- Creative ref: `memory-bank/active/creative/creative-naming-rule-and-vocabulary.md`, `memory-bank/active/creative/creative-include-paths-split.md`

1. Stub tests: Add empty `it` placeholders in `spec/census_spec.rb` for `include_pages: false`, `included_collections: []`, unknown `"pages"` collection warning, `create_llm_sidecars: false` / `true` / `defaults` / non-boolean / nil warnings, and removed `llms:` front-matter hard-break warnings (`false`, `true`, nil, `defaults`).
2. Stub interface: Update `Census` method signatures/helpers (`#warn_removed_front_matter(page)`, `#opted_out?(page)`, `#documents`, `#warn_unknown_labels`, `#warn_unwritable_collections`, `#excluded?(page)`, `#candidate_paths(page)`).
3. Write tests and run red: Update existing examples in `spec/census_spec.rb` to new config/front-matter keys and `entry.page`, implement all new test assertions, and run `bundle exec rspec spec/census_spec.rb` to confirm failures.
4. Write code and run green: Implement `Census` changes in `lib/jekyll-llm-sidecars/census.rb` (using `page.data[...]` bracket access); run `bundle exec rspec spec/census_spec.rb` until green.

### 4. `Scope` and `ScopeBuilder` — executable

- Files: `lib/jekyll-llm-sidecars/scope.rb`, `lib/jekyll-llm-sidecars/scope_builder.rb`, `spec/scope_spec.rb`
- Creative ref: `memory-bank/active/creative/creative-naming-rule-and-vocabulary.md`, `memory-bank/active/creative/creative-include-paths-split.md`

1. Stub tests: Verify `spec/scope_spec.rb` covers `create_category_scopes`, `create_collection_scopes`, `included_collections`, `include_pages`, `create_llm_sidecars: false`, and `entry.page`.
2. Stub interface: Update `Scope` and `ScopeBuilder` references to `entry.page` and new `Configuration` readers (`#create_category_scopes?`, `#create_collection_scopes?`, `#included_collections`).
3. Write tests and run red: Update `spec/scope_spec.rb` to new config keys, `create_llm_sidecars: false`, and `entry.page`; run `bundle exec rspec spec/scope_spec.rb` to confirm failures.
4. Write code and run green: Complete `lib/jekyll-llm-sidecars/scope.rb` and `lib/jekyll-llm-sidecars/scope_builder.rb`; run `bundle exec rspec spec/scope_spec.rb` until green.

### 5. `Manifest` — executable

- Files: `lib/jekyll-llm-sidecars/manifest.rb`, `spec/manifest_spec.rb`
- Creative ref: `memory-bank/active/creative/creative-naming-rule-and-vocabulary.md`

1. Stub tests: Add/update `describe` structure in `spec/manifest_spec.rb` for `:llms_txt`, `:llms_full_txt`, `:sidecar`, `#add_llms_txt`, `#add_llms_full_txt`, `#add_sidecars`, and `entry.page`.
2. Stub interface: Update `Manifest` method names (`#add_llms_txt`, `#add_llms_full_txt`, `#add_sidecars`) and YARD docs in `lib/jekyll-llm-sidecars/manifest.rb`.
3. Write tests and run red: Update all `spec/manifest_spec.rb` config hashes, row-kind expectations (`:llms_txt`, `:llms_full_txt`, `:sidecar`), and `entry.page`; run `bundle exec rspec spec/manifest_spec.rb` to confirm failures.
4. Write code and run green: Implement `lib/jekyll-llm-sidecars/manifest.rb`; run `bundle exec rspec spec/manifest_spec.rb` until green.

### 6. `Generator` and `Hooks` — executable

- Files: `lib/jekyll-llm-sidecars/generator.rb`, `spec/generator_spec.rb`, `spec/hooks_spec.rb`
- Creative ref: `memory-bank/active/creative/creative-naming-rule-and-vocabulary.md`, `memory-bank/active/creative/creative-include-paths-split.md`

1. Stub tests: Review `spec/generator_spec.rb` and `spec/hooks_spec.rb` for every config key reference (`create_llms_full_txt`, `create_sidecars`, `create_category_scopes`, `create_collection_scopes`, `include_pages`, `included_collections`).
2. Stub interface: Update `Generator` private helper names (`#llms_txt_text`, `#llms_txt_item`, `#llms_txt_sections`, `#llms_full_txt_text`, `#llms_full_txt_block`) and `:llms_txt` / `:llms_full_txt` / `:sidecar` dispatch.
3. Write tests and run red: Update `spec/generator_spec.rb` and `spec/hooks_spec.rb` to the new config keys; run `bundle exec rspec spec/generator_spec.rb spec/hooks_spec.rb` to confirm failures.
4. Write code and run green: Implement `lib/jekyll-llm-sidecars/generator.rb`; run `bundle exec rspec spec/generator_spec.rb spec/hooks_spec.rb` until green.

### 7. Demo Site Fixture and README Custom-Scopes Verification — executable

- Files: `spec/fixtures/demo-site/_config.yml`, `README.md` (marked blocks & custom-scopes snippet), `spec/readme_spec.rb`
- Creative ref: `memory-bank/active/creative/creative-naming-rule-and-vocabulary.md`

1. Stub tests: Add an empty `it` placeholder in `spec/readme_spec.rb` for executing the `<!-- readme-plugin: custom-scopes -->` Ruby snippet from `README.md` against a tagged Jekyll site and asserting `/tags/foo/llms.txt` output.
2. Stub interface: Add `parse_readme_plugin(readme, name)` and `build_with_readme_plugin(snippet, dest)` helper signatures in `spec/readme_spec.rb`.
3. Write tests and run red: Implement the custom-scopes test assertions in `spec/readme_spec.rb` and update `spec/fixtures/demo-site/_config.yml` to `create_llms_full_txt: true`; run `bundle exec rspec spec/readme_spec.rb` to confirm failure before updating `README.md`.
4. Write code and run green: Update `README.md` demo `_config.yml` block and custom-scopes Ruby snippet (with `<!-- readme-plugin: custom-scopes -->` marker and `entry.page`); run `bundle exec rspec spec/readme_spec.rb` until green.

### 8. User and Contributor Documentation — prose/policy

- Files: `README.md`, `CONTRIBUTING.md`, `memory-bank/systemPatterns.md`, `memory-bank/productContext.md`
- No tests: prose/policy artifact
- Creative ref: `memory-bank/active/creative/creative-naming-rule-and-vocabulary.md`, `memory-bank/active/creative/creative-include-paths-split.md`

1. Add the concise naming rule section (canonical output names, verb-phrase booleans with Ruby `?`, plural-noun-phrase lists) to `memory-bank/systemPatterns.md` and `CONTRIBUTING.md`.
2. Update all remaining `README.md` sections (Leaving a Page Out, Configuration table and examples, Excluding Pages, Category and Collection Files, Custom Scopes prose, Output Details, Troubleshooting) to use the new keys, `create_llm_sidecars: false`, `entry.page`, and unified output vocabulary (`llms.txt`, `llms-full.txt`, sidecars).
3. Update `memory-bank/systemPatterns.md` and `memory-bank/productContext.md` to replace old config key names, `entry.item` / `entry.summary.name`, and `corpus`/`index` code terms with the standardized names.

### 9. Full Verification Suite

- Run `ENFORCE_COVERAGE=1 bundle exec rspec` (must pass with 100% SimpleCov line coverage).
- Run `bundle exec rubocop` (must report zero offenses).
- Run `bundle exec mutant run` (must achieve 100% mutation coverage with zero alive mutants).

## Technology Validation

No new technology — validation not required. All changes use existing Ruby 3.3, Jekyll 4.4+, RSpec, SimpleCov, RuboCop, and Mutant tooling already installed in `Gemfile.lock`.

## Challenges & Mitigations

- **Mutant 100% coverage on new validation and warning branches**: Every conditional in `Configuration#warn_keys`, `Configuration#warn_invalid_values`, `Configuration#flag`, `Configuration#list`, `Census#warn_removed_front_matter`, and `Census#opted_out?` will be mutated. *Mitigation*: Keep `flag`/`list` branch-minimal (`@block[key]` without redundant `key?` guard), nest all new RSpec examples under exact `#initialize`, `#<reader>`, and `.call` describes so Mutant selects them, and assert exact warning strings and fallback return values.
- **Jekyll `Page#[]` and `data.default_proc` quirks in front-matter checks**: Using `page["create_llm_sidecars"]` hits subclass `ATTRIBUTES_FOR_LIQUID`; using `page.data.fetch` bypasses Jekyll front-matter `defaults`. *Mitigation*: Read `page.data["create_llm_sidecars"]` and `page.data["llms"]` with bracket access, paired with `page.data.key?(...)` only as a `||` fallback for explicit `nil` YAML keys, and test both `Page#[]` subclass isolation and Jekyll `defaults` in `spec/census_spec.rb`.
- **Cross-file ripple during TDD**: Renaming `Configuration` readers and `Entry#page` breaks downstream specs until Units 1–6 all finish. *Mitigation*: Execute Units 1–6 strictly bottom-up in dependency order (`Configuration` → `Entry`/`Summary`/`Preamble`/`Body` → `Census` → `Scope`/`ScopeBuilder` → `Manifest` → `Generator`/`Hooks`), running each unit's own spec file during iteration and running the full suite once all units are green.
- **README demo marker scanner strictness (`spec/readme_spec.rb`)**: `parse_readme_blocks` rejects any `<!-- demo-* -->` marker outside `demo-source`, `demo-output`, and `demo-output-contains`. *Mitigation*: Mark the custom-scopes block with `<!-- readme-plugin: custom-scopes -->` and parse it with a separate helper in `spec/readme_spec.rb`, running the snippet in a child Ruby process to avoid leaking a global scope builder into other specs.

## Pre-Mortem

- **Stale old names left in README prose, comments, or `memory-bank/`**: After all edits, run a repo-wide `Grep` (excluding `.mutant/` and `memory-bank/archive/`) for every old config key, old `Configuration` reader, `entry.item`, `.name` on `summary`, `:index`, `:corpus`, and `llms:` to catch any stragglers before QA.
- **Upgrading user passes an Array to removed `include_collections` (1-letter typo for `included_collections`)**: Already surfaced in Q2 Choice Pre-Mortem and accepted under Director's Option A decision; the hard-break warning on `include_collections` ensures it never fails silently.
- **Mutant timeout or missed subject selection if specs are placed outside `#method`/`.method` describes**: Already covered by Challenge 1; keep all new examples inside the target method's `describe` block.
- **Forgetting a breaking conventional commit for release-please**: Ensure the implementation commit uses `feat!:` so release-please bumps the pre-1.0 minor version and records the breaking change in `CHANGELOG.md`.

## Status

- [x] Component analysis complete
- [x] Open questions resolved
- [x] Test planning complete (TDD)
- [x] Implementation plan complete
- [x] Technology validation complete
- [x] Pre-Mortem complete
- [x] Preflight
- [x] Build
- [x] QA

## QA Results

**PASS** (second run, after QA rework). Full findings in `memory-bank/active/.qa-validation-status`.

- [x] Replace the old output names `index` / `corpus` in `spec/generator_spec.rb`, `spec/readme_spec.rb`, and `spec/hooks_spec.rb` (acceptance criterion 4).
- [x] Replace "llms.txt indexes" and "corpora" in `jekyll-llm-sidecars.gemspec` `summary` / `description`.
- [x] Align the `CONTRIBUTING.md` naming-rule scope with `systemPatterns.md` (include specs).
- Advisory: `Generator#site_destinations` block parameter `page` also receives static files.
- Advisory: correct "warn+fail hard" in the new `.summem` note; an older memory still names `include_paths`.
- Advisory: give the old-to-new key mapping in the pull request's breaking-change text.
