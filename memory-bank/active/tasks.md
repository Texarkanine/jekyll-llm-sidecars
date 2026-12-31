# Task: Standardize config keys and code names so each name says its type

* Task ID: issue-26-standardize-names
* Complexity: Level 3
* Type: feature (breaking refactor)

Standardize configuration keys, front-matter opt-out key, public Ruby API surface, canonical output names, and value-kind / old-key warnings across `jekyll-llm-sidecars` per [issue #26](https://github.com/Texarkanine/jekyll-llm-sidecars/issues/26) and Director guidance.

## Component Analysis

### Affected Components

- `Configuration` (`lib/jekyll-llm-sidecars/configuration.rb`): Reads the `llm_sidecars:` block in `_config.yml`, warns on non-mapping blocks and unknown keys, and exposes option readers. → Replace config keys with rule-compliant names, rename boolean readers to `?` predicates and list readers to state what they hold, add value-kind validation (warn on non-boolean for on/off keys and non-array for list keys), and add hard-break warnings mapping each old config key to its replacement key (suppressing duplicate generic unknown-key warnings).
- `Census` (`lib/jekyll-llm-sidecars/census.rb`): Selects published pages/documents, filters out opted-out and excluded items, warns on unknown include labels and unwritable collections, and registers one `Entry` per selected item. → Consume renamed `Configuration` readers, switch front-matter opt-out from `llms: false` to `create_llm_sidecars: false`, add hard-break warning when old `llms:` front-matter key is present naming `create_llm_sidecars`, validate non-boolean `create_llm_sidecars` values if set, and align `Entry.new` keyword arguments and warning text with the new names.
- `Entry` (`lib/jekyll-llm-sidecars/entry.rb`): Interns one object per selected Jekyll page/document with lazy `summary`, `preamble`, and `body` slots. → Evaluate and update `#item` (and `item:` keyword) to align with the naming rule and README vocabulary.
- `Summary` (`lib/jekyll-llm-sidecars/summary.rb`): Computes `Summary::Line` link text and one-line notes from stored Jekyll metadata. → Evaluate and update `Summary::Line#name` to a clearer field name matching its dual role as index link text and sidecar/corpus H1 title.
- `Preamble` (`lib/jekyll-llm-sidecars/preamble.rb`): Builds the shared H1 + post date/author heading block from `entry.summary` and the entry's page/document. → Update calls to `entry` and `Summary::Line` readers.
- `Body` (`lib/jekyll-llm-sidecars/body.rb`): Renders source body and excerpt Liquid once. → Keep behavior intact; align parameter/doc terminology if needed.
- `Scope` & `ScopeBuilder` (`lib/jekyll-llm-sidecars/scope.rb`, `lib/jekyll-llm-sidecars/scope_builder.rb`): Defines `Scope`, `JekyllLlmSidecars.register_scope_builder`, and builds root, category, collection, and custom scopes. → Update calls to renamed `Configuration` predicates/list readers and `Entry` reader; verify `Scope.new` keywords and `register_scope_builder` block contract.
- `Manifest` (`lib/jekyll-llm-sidecars/manifest.rb`): Plans output paths (`Manifest::Row`), enforces collision checks, and tags each row with a `kind`. → Replace `:index` / `:corpus` / `:sidecar` kinds and `add_indexes` / `add_corpora` / `add_sidecars` methods with the single canonical output names, and consume renamed `Configuration` predicates and `Entry` reader.
- `Generator` (`lib/jekyll-llm-sidecars/generator.rb`): Orchestrates `Configuration` → `Census` → `ScopeBuilder` → `Manifest`, checks sidecar occupation, renders outputs, and writes `BuildState`. → Update row-kind dispatch, helper method names (`index_text`, `corpus_text`, etc.), and `Entry` / `Summary::Line` readers to use the single canonical output vocabulary.
- `Hooks` (`lib/jekyll-llm-sidecars/hooks.rb`): Injects alternate links, preserves destinations during clean, and writes files. → Audit internal terminology; behavior unchanged.
- Specs (`spec/*_spec.rb`, `spec/fixtures/demo-site/_config.yml`): Full unit, integration, and README demo verification suite. → Update all existing specs for new keys/API, add tests for value-kind warnings, old config key warnings, old `llms:` front-matter warning, and verify the README custom-scopes example runs against the new API in `spec/readme_spec.rb`.
- Documentation (`README.md`, `CONTRIBUTING.md`, `memory-bank/systemPatterns.md`, `memory-bank/productContext.md`): User-facing contract and contributor conventions. → Document the naming rule in `memory-bank/systemPatterns.md` and `CONTRIBUTING.md`, and update all keys, output names, examples, and troubleshooting notes in `README.md` and `memory-bank/`.

### Cross-Module Dependencies

- `Generator#generate` → `Configuration.new` → `Census.call` → `ScopeBuilder.call` → `Manifest.build` → `BuildState.new` → `Hooks`.
- `Census` depends on `Configuration` (source selection & exclude globs), `Entry`, `Summary`, `Body`, and `Preamble`.
- `ScopeBuilder` depends on `Configuration` (scope creation flags & included collections), `Scope`, `Entry`, and `JekyllLlmSidecars.scope_builders` (external `_plugins` scope builders).
- `Manifest` depends on `Configuration` (output creation flags), `Scope`, and `Entry`.
- `Generator` depends on `Manifest::Row` kinds, `Scope`, `Entry` (`summary`, `preamble`, `body`, and page/document reader), and `Summary::Line`.
- `Preamble` depends on `Entry` and `Summary::Line`.
- `spec/readme_spec.rb` depends on `README.md` demo markers matching `spec/fixtures/demo-site/` build output and will also verify the README custom-scopes Ruby snippet.

### Boundary Changes

- **Breaking `_config.yml` schema**: Keys inside `llm_sidecars:` change; old keys stop working and emit migration warnings naming their replacements. Value kinds are validated with warnings.
- **Breaking front-matter schema**: `llms: false` stops working and emits a warning naming `create_llm_sidecars`; `create_llm_sidecars: false` is the new opt-out key.
- **Breaking public Ruby API**: `Configuration` reader names change (boolean predicates ending in `?`, descriptive list readers); `Entry` reader/keyword, `Summary::Line` field, and `Manifest::Row#kind` symbols change. `JekyllLlmSidecars.register_scope_builder` and `Scope.new` remain the extension entry points and must work seamlessly with the updated `README.md` custom-scopes example.

### Invariants and Constraints

- Must keep `llm_sidecars:` as the `_config.yml` block name.
- Must not reuse `llm_sidecars:` in front matter; front-matter opt-out is `create_llm_sidecars: false`.
- Must hard-break old config keys and old `llms:` front-matter key: old keys never take effect, and each logs a `Jekyll LLM Sidecars:` warning naming the new key.
- Must preserve all established `memory-bank/systemPatterns.md` mechanics: single generator pass, `Entry` object-identity interning and compute-once slots, `item.write?` enforcement, decoded destination paths vs preserved percent-encoded public hrefs via `UrlFilterHost`, `build_state` clean-hook preservation outside `site.static_files`, and `data[...]` bracket access (not `Hash#fetch` or `Page#[]`).
- Must rename mechanism classes (`Census`, `Manifest`, `Body`, `Preamble`, `Summary`, `BuildState`, etc.) only when a new name is genuinely clearer.
- Must maintain 100% SimpleCov line coverage (`ENFORCE_COVERAGE=1`), clean RuboCop, and 100% Mutant coverage.
- Must not open a pull request during `/niko`.

## Open Questions

- [x] **Q1: Core Naming Rule, Output Vocabulary, Public Ruby Surface, Value Validation, and Mechanism Classes** → Resolved: Verb phrases (`create_*`/`include_*`) for booleans (Ruby `?`), plural noun phrases (`excluded_globs`, etc.) for lists, canonical output names `llms_txt` / `llms_full_txt` / `sidecars` (`:sidecar`), `Entry#page`, `Summary::Line#title`, initialize-time kind validation falling back to defaults, and all 13 mechanism class names kept (see `memory-bank/active/creative/creative-naming-rule-and-vocabulary.md`).

- [ ] **Q2: Whether `include_paths` Splits into a Pages On/Off Setting Plus a Collection List**
  - **Problem statement**: Decide whether `include_paths` should split into `include_pages` (boolean, default `true`) plus `included_collections` (list of collection labels, default `["posts"]`), or remain a single list (`included_sources`, default `["pages", "posts"]`).
  - **Why it is ambiguous**: In Jekyll, `pages` is not a collection (`site.collections["pages"]` is `nil`, whereas `posts` is a collection), so mixing `"pages"` with collection labels conflates two Jekyll concepts — yet splitting adds a config key and changes how users turn off pages or replace the default set.
  - **Constraints**: Must follow the Q1 naming rule, preserve hard-break migration warnings for both old `include_paths` and old `include_collections`, and **per Director guidance must render a verdict and then block this leaf as Low Confidence for the Director's final decision**.

## Status

- [x] Component analysis complete
- [ ] Open questions resolved
- [ ] Test planning complete (TDD)
- [ ] Implementation plan complete
- [ ] Technology validation complete
- [ ] Pre-Mortem complete
- [ ] Preflight
- [ ] Build
- [ ] QA
