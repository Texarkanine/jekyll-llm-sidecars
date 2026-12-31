# Architecture Decision: Whether `include_paths` Splits into a Pages On/Off Setting Plus a Collection List

## Requirements & Constraints

### Functional Requirements
- Let a Jekyll site author choose whether standalone Jekyll pages (`site.pages`) are included in plugin outputs.
- Let a Jekyll site author choose which Jekyll collections (`site.collections`, such as `posts`, `garden`, `docs`) are included in plugin outputs.
- Default behavior remains unchanged: standalone pages and `posts` are included; other collections are excluded unless opted in.
- Warn on unknown collection labels, unwritable collections (`output: false`), wrong value kinds, and removed old config keys (`include_paths`, `include_collections`).

### Ranked Quality Attributes
1. **Type-honest naming (issue #26 primary goal)**: From the config key and Ruby reader alone, a reader knows whether the value is on/off or a list, and exactly what elements belong in the list, without reading the implementation.
2. **Jekyll model fidelity**: Config and code align with Jekyll's actual data model (`site.pages` is not a collection; `site.collections` is a Hash keyed by collection label where `posts` is always present and `pages` is absent).
3. **Hard-break safety**: No silent collision with removed config keys (`include_paths`, `include_collections`) or old Ruby readers (`Configuration#collections`, `Configuration#include`).
4. **Configuration ergonomics & simplicity**: Common edits in `_config.yml` should be concise and hard to misconfigure.

### Technical Constraints and Scope Boundaries
- Must follow the Q1 naming rule (`memory-bank/active/creative/creative-naming-rule-and-vocabulary.md`): verb phrases for booleans (Ruby `?`), plural noun phrases for lists (exact match in Ruby).
- Hard break: removed keys stop taking effect and emit a `Jekyll LLM Sidecars:` warning naming their replacement(s).
- **Director gate**: Per Director guidance, this creative investigation must render a clear verdict and then **block this leaf as Low Confidence** for the Director's final decision before finalizing the Level 3 plan or starting build.

## Components

- `Configuration` (`lib/jekyll-llm-sidecars/configuration.rb`): Parses `llm_sidecars:`, validates value kinds, emits removed-key warnings, and exposes source-selection readers.
- `Census` (`lib/jekyll-llm-sidecars/census.rb`): Reads source-selection configuration to gather `site.pages` and `site.collections[label].docs`, warns on unknown labels and unwritable collections, and builds `Entry` objects.
- `ScopeBuilder` (`lib/jekyll-llm-sidecars/scope_builder.rb`): When `create_collection_scopes?` is true, iterates included collections (excluding `posts`) to build `/<label>/` scopes.
- `Generator` (`lib/jekyll-llm-sidecars/generator.rb`): Groups entries into `Posts`, `Pages`, and other collections sorted alphabetically; section order does not depend on config list order.

## Options Evaluated

- **Option A — Split into `include_pages` (boolean) + `included_collections` (list of collection labels)**: `include_pages` defaults to `true`; `included_collections` defaults to `["posts"]`. `Configuration` exposes `#include_pages?` and `#included_collections`. Old `include_paths` warns to use `include_pages` and `included_collections`.
- **Option B — Keep a single combined list (`included_sources`)**: `included_sources` defaults to `["pages", "posts"]` and accepts `"pages"` plus Jekyll collection labels. `Configuration` exposes `#included_sources`. Old `include_paths` warns to use `included_sources`.
- **Option C — Split into `include_pages` (boolean) + `collections` (list of collection labels)**: Same split semantics as Option A, using the shorter key `collections` instead of `included_collections`.

## Analysis

| Criterion | Option A (`include_pages` + `included_collections`) | Option B (`included_sources`) | Option C (`include_pages` + `collections`) |
| --- | --- | --- | --- |
| Type-honest naming (Fitness) | High: boolean for pages, plural noun naming exact element kind (collections) | Low: no accurate noun names `"pages" ∪ collection labels`; `"sources"` still requires reading docs | Medium: plural noun is accurate, though `collections` omits "included" and echoes Jekyll's top-level `collections:` map |
| Jekyll model fidelity | High: eliminates `"pages"` sentinel in `Census` and `ScopeBuilder`; `included_collections` is purely keys of `site.collections` | Low: keeps `"pages"` magic sentinel in `Census#documents_named` and `Census#warn_unknown_labels`, and shadows any real collection named `pages` | High: same clean separation as Option A |
| Hard-break safety | High: no Ruby method reuse; old `config.collections` raises `NoMethodError`. Minor YAML typo risk between `included_collections` and removed `include_collections` | High: no key or Ruby method collision with removed keys | **Poor**: reuses Ruby `Configuration#collections` with an `Array` return value; un-updated `if config.collections` silently becomes truthy even for `[]` |
| Config ergonomics & simplicity | High for the most common edit (adding a collection keeps pages on automatically; disabling pages is `include_pages: false`). 2 lines instead of 1 when selecting only a custom collection. 8 config keys total | High for "only `garden`" (`included_sources: [garden]`, 1 line). Error-prone when adding a collection (forgetting `pages` silently drops standalone pages). 7 config keys total | Same YAML ergonomics as Option A |
| Blast radius / Reversibility | Pre-1.0 breaking release; changing again later would require another breaking change | Same | Same |

Key insights:
- **Option C is eliminated by Ruby hard-break safety**: Reusing `Configuration#collections` to return an `Array` instead of a `Boolean` turns any un-updated `if config.collections` check in a downstream `_plugins` scope builder into a silent bug (in Ruby, `[]` is truthy) instead of a `NoMethodError`.
- **Option B weakens issue #26's core goal**: Because `"pages"` is not a Jekyll collection, no short noun accurately describes the mixed set `{ "pages" } ∪ site.collections.keys`. Any combined name (`included_sources`, `included_groups`, `source_labels`) still requires consulting `README.md` to know what values are legal, and keeps the `"pages"` sentinel check in `Census#documents_named` and `Census#warn_unknown_labels` (`Unknown ... label "post"; no such collection`).
- **Option A cleans up both UX and internals**: Adding a custom collection (`included_collections: [posts, garden]`) can no longer accidentally drop standalone pages, disabling pages is a single self-documenting boolean (`include_pages: false`), and `Census` and `ScopeBuilder` operate on pure `site.collections` keys with zero `"pages"` special cases. Note that `Generator#ordered_groups` already fixes section order (`Posts`, `Pages`, then collections alphabetically), so config list order between `pages` and collections was never meaningful.
- **Minor naming variant under Option A**: If the 1-letter proximity between `included_collections` and removed `include_collections` (which warns to use `create_collection_scopes`) is a concern, `collection_labels` is a clean drop-in variant with zero typo collision against removed `include_collections`.

## Decision

### Choice Pre-Mortem

- **Director preference for a single key over an 8th config key**: Checked as an explicit Director-gated policy tradeoff — requires Director sign-off before locking the plan.
- **Upgrading user types `include_collections: [posts, garden]` (missing the `d` in `included_collections`) and receives the removed-key warning pointing to `create_collection_scopes`**: Unchecked UX edge case — mitigated if we choose `collection_labels` or mention `included_collections` in the `include_collections` warning when the value is an Array, or if the Director prefers Option B (`included_sources`).
- **Users who want only one custom collection (no pages, no posts) must set two keys (`include_pages: false` and `included_collections: [garden]`) instead of one**: Checked tradeoff — accepted in the recommendation because adding a collection while keeping pages is far more common and safer under Option A.

**Low-Confidence Result**: **Verdict / Recommendation: Split `include_paths` into `include_pages` (boolean, default `true`, Ruby `#include_pages?`) and `included_collections` (list of collection labels, default `["posts"]`, Ruby `#included_collections`) — Option A** (with `collection_labels` as an optional typo-proof alternative name for the list key if the 1-letter proximity to removed `include_collections` is undesirable). Option A best satisfies issue #26's type-honesty goal, matches Jekyll's actual `site.pages` vs `site.collections` architecture, removes the `"pages"` sentinel from `Census` and `ScopeBuilder`, and avoids accidentally dropping standalone pages when adding a custom collection. Marked Low Confidence and blocked at this leaf per explicit Director guidance awaiting the Director's final decision between **Option A (split: `include_pages` + `included_collections`, or `collection_labels`)** and **Option B (single list: `included_sources`)**.

### Director Resolution

**Selected**: **Option A — Split `include_paths` into `include_pages` (boolean, default `true`, Ruby `#include_pages?`) and `included_collections` (list of collection-label strings, default `["posts"]`, Ruby `#included_collections`)**. Do not use `collection_labels` or `included_sources`.

## Implementation Notes

- `Configuration`: replace `include_paths` with `include_pages` (default `true`, `#include_pages?`) and `included_collections` (default `["posts"]`, `#included_collections` deduplicated in first-seen order). `RENAMED_KEYS["include_paths"]` points to `"include_pages and included_collections"`.
- `Census`: gather `@site.pages` when `@configuration.include_pages?` is true, plus `@site.collections[name]&.docs || []` for each label in `@configuration.included_collections`. Warn on any label in `included_collections` not in `@site.collections` (no `"pages"` special case) and on any listed collection with `write? == false`.
- `ScopeBuilder`: iterate `@configuration.included_collections` (skipping `"posts"`) when `@configuration.create_collection_scopes?` is true.
