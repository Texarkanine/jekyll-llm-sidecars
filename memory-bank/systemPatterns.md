# System Patterns

## How This System Works

`README.md` is the output contract. One generator pass selects documents, registers one `JekyllLlmSidecars::Entry` per document, and fills that entry's summary slot, preamble slot, and body slot at most once. Census selects only documents whose `write?` is true, so a document Jekyll does not write never reaches a scope, sidecar, index, or corpus. When `include_paths` names a collection whose `write?` is false, census logs one `Jekyll LLM Sidecars:` warning that names that collection. Scopes and the manifest hold those entry objects.

`Entry.new` returns the entry already registered for that document object. `Census.call` clears the table at the start of each build, so a later build does not keep the previous entry. A second `Entry.new` for the same object does not install new computers.

The body slot and excerpt notes render Liquid through `Body.render`, which calls `Liquid::Template.parse` and `render!`. It does not use `site.liquid_renderer`. Jekyll decides `render_with_liquid?` from `item.content`, not from the caller-supplied string. The Markdown converter and the layout do not run. The preamble slot runs `Preamble.call(entry)` once, reading `entry.summary.name` and post date/author metadata from `entry.item` without recomputing `Summary.line`. The sidecar file is `entry.preamble` followed by `entry.body`. Each `llms-full.txt` corpus shares the same scope header (`scope_header_blocks`) as `llms.txt`, then writes each Markdown page block as `entry.preamble`, `Source: <url>` (the HTML page URL built with `absolute(site, entry.item.url)`), and `entry.body` with trailing newlines stripped (omitted when empty), separated by one blank line and terminated by a single newline.

Generated files are destination output. Manifest row paths stay URL-form. `Generator#generate` is the only plugin code that unescapes those paths for destination files and occupation, and that escapes them for public hrefs. Href escaping keeps reserved percent-encodings such as `%3F` and still encodes raw spaces and non-ASCII characters. Public hrefs then go through Jekyll's `absolute_url` filter, so `baseurl` slash rules match the site's own templates. It stores hrefs and a hash of absolute decoded destination to content on module-level `JekyllLlmSidecars.build_state`. Those files are not members of `site.static_files`. Jekyll cleans the destination before it writes, and the clean hook receives only the obsolete path list, so the hook removes the keys of `build_state.files` from that list. `:site, :post_write` then writes the stored files. A path omitted from the list is left for the cleaner to delete. `:site, :after_reset` clears `build_state`.

## Destination Files

Anything that walks `site.static_files` must not see these files. They have no source URL. Putting them back on that list is what made `jekyll-sitemap` raise.

## Entry Identity

The intern table compares documents by object identity. A URL is a binding, not an identity: one document can appear in the root index, a category, a collection, and a custom scope, and each of those lists the same entry.
