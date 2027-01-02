# Product Context

## Target Audience

People who publish sites with Jekyll and want those sites to also offer [llmstxt.org](https://llmstxt.org/) text for language models and other agents.

## Use Cases

- Publish `/llms.txt`, and optionally `/llms-full.txt`, at the site root and beside each category and included collection.
- Publish a `.md` sidecar for each included Markdown-source page and link HTML pages to it with `<link rel="alternate" type="text/markdown">`.
- Keep HTML-source pages linked at their original URLs in `llms.txt` and omit them from `llms-full.txt`.
- Exclude pages via front matter (`create_llm_sidecars: false`) or configured path globs.
- Register custom scopes (tags, authors, custom archives) from site plugins so those groupings emit their own `llms.txt` and `llms-full.txt`.
- Follow [jekyll-archives](https://github.com/jekyll/jekyll-archives) category permalinks and slug modes when installed, without requiring that gem.

## Key Benefits

A Jekyll site publishes LLM-ready `llms.txt`, `llms-full.txt`, and Markdown sidecars in the same build as the HTML site, keeping URLs and content in sync without external scraping. Sidecars and `llms-full.txt` come from the Markdown source (front matter removed, Liquid rendered) rather than lossy HTML-to-Markdown conversion, and default settings work with no configuration.

## Success Criteria

Generated files and HTML alternate links match the output and configuration contract in `README.md`.

## Key Constraints

- Sidecars and `llms-full.txt` use Markdown-source pages only, running Liquid unless `render_with_liquid: false` is set. Exact output layout lives in `README.md`.
- Never overwrite an existing Jekyll page, post, or static file at a sidecar destination; keep Jekyll's file, point `llms.txt` at its original URL, and omit the alternate link.
- Never stop the build because a Jekyll file is where a scope's directory, or a directory above it, must go: warn and leave out that scope's files.
- Content Jekyll does not write (such as `output: false` collections) stays unpublished even if named in configuration.
- Configuration keys, defaults, and glob-replacement rules follow `README.md`. Removed pre-0.4 keys and front matter (`llms`) do not take effect; the plugin warns and falls back to current keys or defaults.
- Licensed under the GNU Affero General Public License, version 3 (`LICENSE`).
