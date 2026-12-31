# Decision: Core Naming Rule, Output Vocabulary, Public Ruby Surface, Value Validation, and Mechanism Classes

## Context

Issue [#26](https://github.com/Texarkanine/jekyll-llm-sidecars/issues/26) asks for a breaking naming standardization so that every configuration key and Ruby name says what kind of value it holds (on/off boolean, or a list and what that list holds) and every generated output uses one canonical name everywhere.

This decision matters because every subsequent step — including the Director-gated investigation of whether `include_paths` splits (Q2), the test plan, the README rewrite, and the hard-break migration warnings — depends on one unambiguous grammar and output vocabulary.

Constraints:
- Keep `llm_sidecars:` as the `_config.yml` block name.
- Do not reuse `llm_sidecars:` in front matter; replace `llms: false` with `create_llm_sidecars: false`.
- Hard break: old config keys and old `llms:` front matter stop working and log a warning naming the new key.
- Boolean Ruby readers must be predicates ending in `?`; list readers must state what they hold.
- Each output must have one name across config, code, specs, and `README.md`.
- Values must be validated against their kind (non-boolean for an on/off key or non-list for a list key logs a warning).
- Rename mechanism classes (`Census`, `Manifest`, `Body`, `Preamble`, `Summary`, `BuildState`, etc.) only when the new name is clearer.

## Options Evaluated

### Config and Ruby Key Grammar

- **Option A — Verb Phrase = On/Off, Plural Noun Phrase = List**: Every on/off config key starts with an imperative verb (`create_*`, and `include_*` if a non-creation boolean exists), with Ruby predicates adding `?`. Every list config key is a past-participle or plural noun phrase naming the element kind (`excluded_globs`, plus `included_collections` or `included_sources` depending on Q2), with Ruby readers using the exact same name.
- **Option B — `create_*` = On/Off, `include_*`/`exclude_*` = Lists**: Use `create_*` for booleans and imperative `include_*`/`exclude_*` for lists (`exclude_globs`, `include_collections`).
- **Option C — Explicit Type Suffixes/Prefixes (`enable_*`, `*_list`)**: Prefix all booleans with `enable_` and suffix all lists with `_list` (e.g., `enable_sidecars`, `exclude_glob_list`).

### Canonical Output Names

- **Filename-faithful trio (`llms_txt`, `llms_full_txt`, `sidecars`/`:sidecar`)**: `llms.txt` → `llms_txt`, `llms-full.txt` → `llms_full_txt`, `.md` sidecars → `sidecars` (singular `:sidecar` for a single manifest row).
- **Shortened middle (`llms_txt`, `llms_full`, `sidecars`/`:sidecar`)**: Keeps `create_llms_full` unchanged while dropping `:corpus` and `:index`.

### Public Ruby Readers (`Entry` and `Summary::Line`)

- **`Entry#page` vs `Entry#document`**: Align with README's universal "page" term (`Entry#page`, `Entry.new(page:, ...)`) vs Jekyll's `Document` term (which in Jekyll excludes `site.pages`).
- **`Summary::Line#title` vs `Summary::Line#link_text`**: Use `title` (accurate for both `llms.txt` link text and `Preamble`'s H1 heading, and free of collision with `Jekyll::Page#name`) vs `link_text` (narrower; awkward when read by `Preamble` for a sidecar H1).

### Invalid Value Handling

- **Validate in `Configuration#initialize`, warn once, fall back to default**: Reject non-booleans on boolean keys and non-`Array` values on list keys at initialization time, log one `Jekyll LLM Sidecars:` warning per bad key, and use the default value.
- **Warn and coerce**: Warn on wrong kind, then coerce (`Array(...)` or Ruby truthiness).

## Analysis

### Config and Ruby Grammar Comparison

| Criterion | Option A (Verb = Bool, Noun = List) | Option B (`create_*` = Bool, `include_`/`exclude_` = List) | Option C (`enable_*` / `*_list`) |
| --- | --- | --- | --- |
| Self-documenting kind | High: English grammar separates verb toggles from plural noun lists | Medium: breaks if Q2 introduces `include_pages` boolean | High, but redundant |
| Collision with old keys | None: `included_collections` does not collide with old boolean `include_collections` | Collides if Q2 uses `include_collections` as a list | None |
| 1:1 Config-to-Ruby mapping | Exact (`key` + `?` for bools, `key` for lists) | Exact for non-colliding keys | Awkward (`enable_llms_txt?`, `exclude_glob_list`) |
| Fit with existing `create_*` and `create_llm_sidecars` | Seamless | Seamless for `create_*` only | Conflicts with `create_llm_sidecars` |

Key insights:
- Under Option B, splitting `include_paths` in Q2 would either reuse `include_collections` (silently changing a boolean key's meaning instead of giving a clear hard-break warning pointing to `create_collection_scopes`) or force `include_pages` (boolean) next to `exclude_globs` (list), breaking the rule. Option A works cleanly regardless of Q2's outcome.
- Issue #26 explicitly notes that `llms-full.txt`, `create_llms_full`/`#llms_full`, and `:corpus` are *three* names for one output, whereas `llms.txt`/`#llms_txt` and `:index` are *two*. Using `llms_full_txt` (`create_llms_full_txt`, `#create_llms_full_txt?`, `:llms_full_txt`) brings all three outputs down to one name each and mirrors `llms_txt` exactly.
- Coercing invalid booleans via Ruby truthiness is dangerous because `"false"` is truthy in Ruby. Falling back to the default after logging a warning in `Configuration#initialize` is safe, warns once per build, and matches existing `warn_non_mapping` behavior.
- Auditing all 13 classes/modules (`Configuration`, `Census`, `Entry`, `Summary`, `Body`, `Preamble`, `Scope`, `ScopeBuilder`, `Manifest`, `BuildState`, `Generator`, `UrlFilterHost`, `Hooks`) against the Director's rule shows every class name is already concise and clearer than bureaucratic replacements (e.g., `DocumentSelector`, `OutputPlanner`). What needs renaming is not those class names, but internal method names in `Manifest` and `Generator` that still say `index` and `corpus`.

## Decision

**Selected**: Option A (Verb Phrase = On/Off, Plural Noun Phrase = List) + Filename-Faithful Output Trio (`llms_txt`, `llms_full_txt`, `sidecars`/`:sidecar`) + `Entry#page` + `Summary::Line#title` + Initialize-Time Kind Validation with Default Fallback + Keep All Mechanism Class Names.

**Rationale**:
- Every config key and Ruby reader tells the reader its exact kind at a glance with a 1:1 mapping (`?` appended for Ruby boolean readers).
- Zero key collisions with old keys, enabling unambiguous hard-break migration warnings for every removed key.
- Every output has one name across filenames, config keys, `Configuration` predicates, `Manifest::Row#kind` symbols, internal helpers, specs, and `README.md`.
- `Entry#page` aligns with `README.md`'s user-facing vocabulary; `Summary::Line#title` fits both `llms.txt` link text and `Preamble` H1 headings without colliding with `Jekyll::Page#name`.
- All 13 mechanism class names remain unchanged because no replacement is clearer.

**Tradeoff**:
- `create_llms_full` is renamed to `create_llms_full_txt` (a breaking change for sites that already opted into `llms-full.txt`), accepted because issue #26 is already a deliberate pre-1.0 breaking release and the migration warning names `create_llms_full_txt` directly.
- Scalar strings passed to list keys (previously coerced by `Array(...)`) now log a warning and fall back to the default instead of silently wrapping.

## Implementation Notes

### The Naming Rule (for `memory-bank/systemPatterns.md` and `CONTRIBUTING.md`)

1. **Outputs** have one canonical name everywhere (config, Ruby methods, `Manifest::Row#kind`, specs, and docs):
   - `llms.txt` → `llms_txt` (`:llms_txt`)
   - `llms-full.txt` → `llms_full_txt` (`:llms_full_txt`)
   - Markdown sidecars (`<page>.md`) → `sidecars` (`:sidecar` for a single row)
2. **On/off (boolean) settings** use a verb phrase in config (`create_*`, or `include_*` for inclusion toggles) and the exact same name with `?` in Ruby (`#create_sidecars?`).
3. **List settings** use a plural noun phrase naming what the list holds (e.g., `excluded_globs`), with the exact same name in Ruby (`#excluded_globs`).

### Non-Split Config Key and Ruby Surface Mapping

| Old | New Config Key | New Ruby Surface | Default |
| --- | --- | --- | --- |
| `create_llms_txt` | `create_llms_txt` | `Configuration#create_llms_txt?` | `true` |
| `create_llms_full` | `create_llms_full_txt` | `Configuration#create_llms_full_txt?` | `false` |
| `create_markdown` | `create_sidecars` | `Configuration#create_sidecars?` | `true` |
| `include_categories` | `create_category_scopes` | `Configuration#create_category_scopes?` | `false` |
| `include_collections` | `create_collection_scopes` | `Configuration#create_collection_scopes?` | `false` |
| `exclude_paths` | `excluded_globs` | `Configuration#excluded_globs` | `["/README.md", "/CHANGELOG.md", "/404.html", "/assets/**/*"]` |
| Front matter `llms: false` | Front matter `create_llm_sidecars: false` | `Census` opt-out check via `page.data["create_llm_sidecars"]` | `true` (when omitted) |
| `Entry#item` / `Entry.new(item:)` | — | `Entry#page` / `Entry.new(page:)` | — |
| `Summary::Line#name` | — | `Summary::Line#title` | — |
| `Manifest::Row#kind` `:index` / `:corpus` / `:sidecar` | — | `:llms_txt` / `:llms_full_txt` / `:sidecar` | — |
| `Manifest` `#add_indexes` / `#add_corpora` / `#add_sidecars` | — | `#add_llms_txt` / `#add_llms_full_txt` / `#add_sidecars` | — |
| `Generator` `#index_*` / `#corpus_*` | — | `#llms_txt_*` / `#llms_full_txt_*` | — |

### Validation and Hard-Break Warnings

- **Old config keys** (`RENAMED_KEYS`): Checked in `Configuration#initialize` before the generic unknown-key warning. Each old key logs `"Option #{key.inspect} was removed; use #{replacement} instead"` and is ignored (does not take effect).
- **Invalid config value kinds**: Checked in `Configuration#initialize` for every present known key. Booleans require `is_a?(TrueClass) || is_a?(FalseClass)`; lists require `is_a?(Array)`. Invalid values log a `Jekyll LLM Sidecars:` warning naming the key, expected kind, and actual class, and the reader falls back to the default.
- **Front matter**: In `Census`, if `!page.data["llms"].nil?`, log a `Jekyll LLM Sidecars:` warning naming `page.relative_path` and `create_llm_sidecars`, and do not opt the page out. If `page.data["create_llm_sidecars"]` is present (`!value.nil?`) and not a boolean, log a `Jekyll LLM Sidecars:` warning naming `create_llm_sidecars` and `page.relative_path` and treat the page as included.
- **Follow-on**: Q2 (`creative-include-paths-split.md`) applies this exact naming rule to decide whether `include_paths` splits into `include_pages` + `included_collections` or stays a single list (`included_sources`).
