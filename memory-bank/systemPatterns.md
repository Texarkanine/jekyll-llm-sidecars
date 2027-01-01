# System Patterns

## How This System Works

`README.md` is the output and configuration contract. The plugin runs in two Jekyll phases separated by module-level `JekyllLlmSidecars.build_state`: a `:lowest`-priority generator computes all outputs and public hrefs in memory, and Jekyll hooks inject alternate links, protect generated paths from the cleaner, write files to disk, and reset state between builds.

```mermaid
graph LR
    Cfg["Configuration"] --> Cen["Census"]
    Cen -->|"interns Entry"| SB["ScopeBuilder"]
    SB --> Man["Manifest"]
    Man --> Gen["Generator#generate"]
    Gen -->|"build_state"| Hooks["Hooks"]
    Hooks -->|":post_render"| Head["Inject alternate link"]
    Hooks -->|":on_obsolete"| Clean["Keep destinations"]
    Hooks -->|":post_write"| Disk["Write files"]
    Hooks -->|":after_reset"| Reset["Clear build_state"]
```

One `Generator#generate` pass reads `Configuration`, selects writable and non-excluded pages via `Census`, interns one `Entry` per page, groups them into root, category, collection, and registered custom scopes via `ScopeBuilder`, maps scopes and Markdown entries to URL-form paths in `Manifest`, and populates `build_state` (public sidecar hrefs and decoded destination-to-content pairs).

## Naming Rule

Every configuration key and Ruby name states its value kind, and each output uses one canonical name across `_config.yml`, Ruby APIs, `Manifest::Row#kind`, specs, and `README.md`:

- **Outputs:** `llms.txt` → `llms_txt` (`:llms_txt`), `llms-full.txt` → `llms_full_txt` (`:llms_full_txt`), sidecars → `sidecars` (`:sidecar`). Avoid alternate names such as `index` or `corpus`.
- **Boolean settings:** Verb phrases in config and front matter (`create_*`, `include_*`, front matter `create_llm_sidecars`), with `?` appended in Ruby.
- **List settings:** Plural noun phrases naming element type (`included_collections`, `excluded_globs`), with the exact same name in Ruby.
- **Mechanism classes:** Keep concise names; rename a class only when a replacement is genuinely clearer.

## Change Surfaces

| When changing... | Read / edit |
| --- | --- |
| `_config.yml` options, defaults, validation, removed-key warnings | `lib/jekyll-llm-sidecars/configuration.rb` |
| Page/collection eligibility, `write?`, front-matter opt-out, globs | `lib/jekyll-llm-sidecars/census.rb` |
| Interned per-page `summary`, `preamble`, or `body` slots | `lib/jekyll-llm-sidecars/entry.rb`, `summary.rb`, `preamble.rb`, `body.rb` |
| Scope grouping, entry sorting, custom builder registration | `lib/jekyll-llm-sidecars/scope.rb`, `scope_builder.rb` |
| Output URL mapping and collision detection | `lib/jekyll-llm-sidecars/manifest.rb` |
| Rendering, occupation check, URL/path boundary, `build_state` | `lib/jekyll-llm-sidecars/generator.rb` |
| `<link>` injection, cleaner preservation, disk writes, build reset | `lib/jekyll-llm-sidecars/hooks.rb` |

## Invariants and Fences

- **Generated files stay off `site.static_files`:** Generated outputs have no source file on disk; adding them to `site.static_files` breaks sibling generators such as `jekyll-sitemap`. Instead, `build_state` holds them out-of-band: `:clean, :on_obsolete` strips `build_state.files` keys from Jekyll's `obsolete` deletion list (preserving current outputs while letting stale ones be deleted), `:site, :post_write` writes them, and `:site, :after_reset` clears `build_state`.
- **Object-identity `Entry` interning (`Census.call` resets):** `Entry` interns by `page` object identity (`compare_by_identity`), not URL, because one page can appear in multiple scopes and a sidecar while computing `summary`, `preamble`, and `body` at most once. `Census.call` clears the registry at the start of every build, and a second `Entry.new` for the same page does not reinstall computers.
- **URL space vs. destination space (`Manifest` → `Generator#generate`):** `Manifest` stores URL-form paths. `Generator#generate` is the sole boundary that unescapes them (`Jekyll::URL.unescape_path`) for `site.dest` occupation and writes (remembering Jekyll 4 `Page#destination` ignores its argument and prefixes `site.dest`) and escapes them (`href_path` preserving `%3F` before `UrlFilterHost#absolute_url`) for public links.
- **Direct Liquid evaluation (`Body.render`):** Sidecar bodies and excerpt notes render via `Liquid::Template.parse` and `render!` rather than `site.liquid_renderer`, honoring `page.render_with_liquid?` (derived by Jekyll from `page.content`) so Jekyll's `:pre_render` HTML pipeline is left untouched.
- **Jekyll metadata lookup (`page.data[...]`):** Read front matter via `page.data[key]` (not `Page#[]`, which dispatches through `ATTRIBUTES_FOR_LIQUID`, nor `Hash#fetch`, which bypasses `default_proc`) paired with `key?(key) || !value.nil?` so both Jekyll `defaults` and explicit YAML `nil` behave consistently.
