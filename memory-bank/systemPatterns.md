# System Patterns

## Naming Rule

Every configuration key and Ruby name says what kind of value it holds, and each generated output uses one canonical name across `_config.yml`, Ruby methods, `Manifest::Row#kind` symbols, specs, and `README.md`:

- **Outputs:** `llms.txt` → `llms_txt` (`:llms_txt`); `llms-full.txt` → `llms_full_txt` (`:llms_full_txt`); Markdown sidecars (`<page>.md`) → `sidecars` (`:sidecar` for a single manifest row). Avoid alternate code names such as `index` or `corpus`.
- **On/off (boolean) settings:** Use a verb phrase in config and front matter (`create_llms_txt`, `create_llms_full_txt`, `create_sidecars`, `create_category_scopes`, `create_collection_scopes`, `include_pages`; front matter `create_llm_sidecars`), and the exact same name ending in `?` in Ruby (`Configuration#create_sidecars?`, `#include_pages?`, etc.).
- **List settings:** Use a plural noun phrase naming what the list holds (`included_collections`, `excluded_globs`), with the exact same name in Ruby (`Configuration#included_collections`, `#excluded_globs`).
- **Mechanism classes:** Keep clear, concise mechanism class names (`Census`, `Manifest`, `Entry`, `Summary`, `Body`, `Preamble`, `Scope`, `ScopeBuilder`, `BuildState`, `Generator`, `UrlFilterHost`, `Hooks`); rename a mechanism class only when a replacement is genuinely clearer.

## How This System Works

`README.md` is the output contract. One generator pass reads `Configuration` (which warns once on non-mapping blocks, removed config keys via `RENAMED_KEYS`, unknown keys, and invalid value kinds while falling back to defaults), selects pages via `Census`, registers one `JekyllLlmSidecars::Entry` per page (`entry.page`), and fills that entry's summary slot (`Summary::Line` with `#title` and `#notes`), preamble slot, and body slot at most once. Census selects standalone pages when `include_pages?` is true plus documents from `included_collections`, keeping only pages whose `write?` is true so a document Jekyll does not write never reaches a scope, sidecar, `llms.txt`, or `llms-full.txt`. When `included_collections` names an unknown label or a collection whose `write?` is false, Census logs one `Jekyll LLM Sidecars:` warning naming that label. Census checks per-page opt-out via `page.data["create_llm_sidecars"]` (and warns while ignoring the removed `llms:` front-matter key or non-boolean `create_llm_sidecars` values). Scopes and the manifest hold those entry objects.

`Entry.new` returns the entry already registered for that page object. `Census.call` clears the table at the start of each build, so a later build does not keep the previous entry. A second `Entry.new` for the same object does not install new computers.

The body slot and excerpt notes render Liquid through `Body.render`, which calls `Liquid::Template.parse` and `render!`. It does not use `site.liquid_renderer`. Jekyll decides `render_with_liquid?` from `page.content`, not from the caller-supplied string. The Markdown converter and the layout do not run. The preamble slot runs `Preamble.call(entry)` once, reading `entry.summary.title` and post date/author metadata from `entry.page` without recomputing `Summary.line`. The sidecar file is `entry.preamble` followed by `entry.body`. `Scope#initialize` strips leading and trailing whitespace from `title` and `description`, so YAML folded and literal block scalars do not emit extra blank lines. Each `llms-full.txt` file shares the same scope header (`scope_header_blocks`) as `llms.txt`, then writes each Markdown page block as `entry.preamble`, `Source: <url>` (the HTML page URL built with `absolute(site, entry.page.url)`), and `entry.body` with trailing newlines stripped (omitted when empty), separated by one blank line and terminated by a single newline.

Generated files are destination output. Manifest row paths stay URL-form, with kinds `:llms_txt`, `:llms_full_txt`, and `:sidecar`. `Generator#generate` is the only plugin code that unescapes those paths for destination files and occupation, and that escapes them for public hrefs. Href escaping keeps reserved percent-encodings such as `%3F` and still encodes raw spaces and non-ASCII characters. Public hrefs then go through Jekyll's `absolute_url` filter, so `baseurl` slash rules match the site's own templates. It stores hrefs and a hash of absolute decoded destination to content on module-level `JekyllLlmSidecars.build_state`. Those files are not members of `site.static_files`. Jekyll cleans the destination before it writes, and the clean hook receives only the obsolete path list, so the hook removes the keys of `build_state.files` from that list. `:site, :post_write` then writes the stored files. A path omitted from the list is left for the cleaner to delete. `:site, :after_reset` clears `build_state`.

## Destination Files

Anything that walks `site.static_files` must not see these files. They have no source URL. Putting them back on that list is what made `jekyll-sitemap` raise.

## Entry Identity

The intern table compares pages by object identity. A URL is a binding, not an identity: one page can appear in the root `llms.txt`, a category scope, a collection scope, and a custom scope, and each of those lists the same entry.
