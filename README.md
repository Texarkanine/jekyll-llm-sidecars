# jekyll-llm-sidecars

[![Gem Version](https://badge.fury.io/rb/jekyll-llm-sidecars.svg)](https://rubygems.org/gems/jekyll-llm-sidecars)
[![code coverage](https://codecov.io/gh/Texarkanine/jekyll-llm-sidecars/graph/badge.svg)](https://codecov.io/gh/Texarkanine/jekyll-llm-sidecars)

Publish [`llms.txt`](https://llmstxt.org/) and Markdown sidecars of your pages when Jekyll builds your site.

## Why?

Language models read Markdown more easily than HTML pages full of navigation, styles, and scripts. The [llms.txt proposal](https://llmstxt.org/) gives them a Markdown index at the root of a site, with links to Markdown versions of its pages. This plugin makes those files from your Jekyll sources at build time, so they always match the site you publish.

## Requirements

- Ruby 3.3 or later
- Jekyll 4.4.0 or later, below 5.0

## Installation

Add the gem to your `Gemfile`:

```ruby
group :jekyll_plugins do
  gem "jekyll-llm-sidecars"
end
```

Run:

```bash
bundle install
```

Jekyll loads every gem in the `jekyll_plugins` group. If you do not use that group, also add `jekyll-llm-sidecars` to the `plugins` list in `_config.yml`.

## Usage

Build your site as usual. You do not need any configuration.

```bash
bundle exec jekyll build
```

### Example

This site's `_config.yml` turns on `llms-full.txt`, which is off by default:

<!-- demo-source: _config.yml -->
```yaml
title: Example Blog
description: Notes on things.
url: https://example.com
llm_sidecars:
  create_llms_full_txt: true
```

It has this post:

<!-- demo-source: _posts/2024-05-01-hello-world.md -->
```markdown
---
layout: default
title: Hello, World
description: The first post.
author: Ada
categories: [meta]
---
Welcome to {{ site.title }}.

## Why a blog

To think out loud.
```

It also has a second post with no title or `description`, an `about.md` page, and an HTML page, `contact.html`. The build adds these files to `_site`:

**`llms.txt`**

<!-- demo-output: llms.txt -->
```markdown
# Example Blog

> Notes on things.

## Posts

- [Second](https://example.com/meta/2024/06/01/second.md): Second post body.
- [Hello, World](https://example.com/meta/2024/05/01/hello-world.md): The first post.

## Pages

- [About](https://example.com/about.md)
- [Contact](https://example.com/contact.html)
```

`Hello, World` has a `description`, so that text follows its link. `Second` has neither a title nor a `description`, so Jekyll's title from the filename is the link text and Jekyll's excerpt follows the link. `Contact` is an HTML source file, so it links to its HTML page and has no sidecar.

**`meta/2024/05/01/hello-world.md`**, the post's sidecar:

<!-- demo-output: meta/2024/05/01/hello-world.md -->
```markdown
# Hello, World

2024-05-01 - Ada

Welcome to Example Blog.

## Why a blog

To think out loud.
```

**`meta/2024/05/01/hello-world.html`** gets this tag right before `</head>`:

<!-- demo-output-contains: meta/2024/05/01/hello-world.html -->
```html
<link rel="alternate" type="text/markdown" href="https://example.com/meta/2024/05/01/hello-world.md">
```

**`llms-full.txt`**

<!-- demo-output: llms-full.txt -->
```markdown
# Example Blog

> Notes on things.

# Second

2024-06-01

Source: https://example.com/meta/2024/06/01/second.html

Second post body.

# Hello, World

2024-05-01 - Ada

Source: https://example.com/meta/2024/05/01/hello-world.html

Welcome to Example Blog.

## Why a blog

To think out loud.

# About

Source: https://example.com/about.html

Who writes here, and why.
```

### Leaving a Page Out

To leave a page out of all output, add this to its front matter:

```yaml
create_llm_sidecars: false
```

## Configuration

Put settings in an `llm_sidecars` block in `_config.yml`. You only need the keys you want to change. For example, to also write `llms-full.txt` and a scope for each category:

```yaml
llm_sidecars:
  create_llms_full_txt: true
  create_category_scopes: true
```

| Key | Default | Effect |
| --- | --- | --- |
| `create_llms_txt` | `true` | Write `llms.txt`, listing included pages, at the site root and for each category or collection scope that is on. |
| `create_sidecars` | `true` | Write a sidecar `.md` beside each Markdown page, link `llms.txt` entries to it, and add a `<link rel="alternate" type="text/markdown">` tag to the page's `<head>`. |
| `create_llms_full_txt` | `false` | Write `llms-full.txt`, the text of all included Markdown pages in one file, at the site root and for each category or collection scope that is on. |
| `create_category_scopes` | `false` | Create a scope (`llms.txt` and optionally `llms-full.txt`) for each category that has included pages. |
| `create_collection_scopes` | `false` | Create a scope in `/<label>/` for each collection in `included_collections`, except `posts`, that Jekyll writes out and that has included pages. |
| `include_pages` | `true` | Include standalone Jekyll pages. |
| `included_collections` | `[posts]` | Labels of Jekyll collections with `output: true` to include. |
| `excluded_globs` | `[/README.md, /CHANGELOG.md, /404.html, /assets/**/*]` | Glob patterns for pages to leave out. See [Excluding Pages](#excluding-pages). |

### Excluding Pages

The plugin compares each `excluded_globs` pattern with three paths of each page, and leaves the page out if any of them match:

- The page URL, for example `/notes/`.
- The source path from the site root, with a leading `/`, for example `/_posts/2024-05-01-hello-world.md`. If you set `collections_dir`, leave that directory out of the path for posts and collection documents.
- For a post or collection document, the full source path on disk. For any other page, the source path with no leading `/`, for example `about.md`.

Patterns use Ruby's [`File.fnmatch`](https://docs.ruby-lang.org/en/master/File.html#method-c-fnmatch) with `File::FNM_PATHNAME`. To leave out a directory and everything in it, use `/dir/**/*`. This pattern also matches the directory index URL `/dir/`. The shorter `/dir/**` does not match pages in subdirectories.

When you set `excluded_globs`, your list replaces the default list. Copy the default entries into your list if you still want them.

### Category and Collection Scopes

A category scope has the category name as its H1 and `Category: <name>` as its blockquote. A collection scope has the collection label as its H1 and `Collection: <label>` as its blockquote.

Category scope files go in the category archive directory. If jekyll-archives sets `permalinks.category`, the plugin uses that template. If not, it uses `/category/:name/`, which is the jekyll-archives default. If jekyll-archives sets `slug_mode`, the plugin uses that mode to make `:name`. The plugin does not need jekyll-archives.

Collection scope files go in `/<label>/`.

If a scope's path ends in `.html`, its files go in the directory without `.html`. For example, `/category/:name.html` puts them in `/category/:name/`. If Jekyll writes a file with the same name as a scope's directory, or as a directory above it, the plugin warns and leaves out that scope's files.

### Custom Scopes

A scope is one group of pages with its own `llms.txt` and (optionally) `llms-full.txt`. You can add scopes from a plugin in your site's `_plugins` directory, for example for tags, authors, or other archives.

This example makes a scope for each tag, in the directories that jekyll-archives uses for tag pages:

<!-- readme-plugin: custom-scopes -->
```ruby
# _plugins/llms_tag_scopes.rb
JekyllLlmSidecars.register_scope_builder do |site, _config, entries|
  archives = site.config["jekyll-archives"] || {}
  template = archives.dig("permalinks", "tag") || "/tag/:name/"
  site.tags.filter_map do |name, items|
    scoped = entries.select { |entry| items.include?(entry.page) }
    next if scoped.empty?

    slug = Jekyll::Utils.slugify(name, mode: archives["slug_mode"])
    JekyllLlmSidecars::Scope.new(
      path_prefix: template.sub(":name", slug),
      title: name,
      description: "Tag: #{name}",
      entries: scoped
    )
  end
end
```

With this plugin and the default jekyll-archives settings, `/tag/foo/llms.txt` lists the included posts with the tag `foo`.

The block gets the site, the configuration, and the list of included entries. `entry.page` is the Jekyll page or document. The block returns a list of `JekyllLlmSidecars::Scope` objects. The plugin ignores `nil` values and scopes with no entries. `title` and `description` become the H1 and blockquote of that scope's `llms.txt` and `llms-full.txt`.

## Output Details

### llms.txt

- If the site has no `title`, the first line is only `#`. If it has no `description`, there is no blockquote.
- Each section is one collection, headed by its label with the first letter in uppercase: `Posts`, then `Pages`, then other collections in alphanumeric order. Sections with no entries are left out.
- Entries run newest first. Entries with the same date are in source-path order.
- Link text is the title Jekyll stored. A page without a title shows its filename, for example `about.md`. Link text is not escaped.
- Line breaks in notes become spaces, so each entry stays on one line.
- Links are the page path, with the site `url` and `baseurl` in front when those are set.

### Sidecars

A sidecar is the source of a Markdown page, not a conversion of its HTML. For posts, the date line adds ` - author` only when `author` is a non-blank string; pages get no date line. Liquid is rendered, and `render_with_liquid: false` in front matter keeps tags as written.

A source file is Markdown when its extension is in the site's `markdown_ext` list. Jekyll's default list is `markdown`, `mkdown`, `mkdn`, `mkd`, and `md`. HTML source files get no sidecar.

The sidecar URL is the page URL with its extension changed to `.md`:

- `/foo/bar/baz.html` becomes `/foo/bar/baz.md`.
- `/foo/bar/` is a directory index, so it becomes `/foo/bar/index.md`.
- `/about` has no extension, so it becomes `/about.md`.

The sidecar file is written at the decoded destination path, matching Jekyll. `llms.txt` and the alternate tag use the escaped URL.

If that destination file is already where Jekyll wrote a page, a post, or a static file, the plugin warns and leaves that file in place. `llms.txt` lists that page at its own URL, and the page gets no alternate link. A sidecar from an earlier build is not one of those files, so the next build replaces it.

### llms-full.txt

`llms-full.txt` is a common extension, not part of the llms.txt proposal. It has the same pages in the same order as `llms.txt`, except HTML source files.

## Troubleshooting

### A Page Is Missing From llms.txt

Check these causes:

- The page has `create_llm_sidecars: false` in its front matter.
- The page matches a pattern in `excluded_globs`. Remember the default list if you did not set your own.
- The page is a standalone page and `include_pages` is `false`.
- The page is in a collection that is not in `included_collections`.

### A Page Has No Alternate Link

The plugin adds the tag only to pages that have a sidecar, and only when the page output contains `</head>`. Check that:

- The page is a Markdown source file, not an HTML source file.
- The page uses a layout that has a `<head>` element.
- `create_sidecars` is not `false`.

### Links Use the Wrong Host

Links are the page path, with `url` and `baseurl` in front when those are set. In the `development` environment, which is the default, `jekyll serve` sets `url` to the local server address.

## Development

See [CONTRIBUTING.md](CONTRIBUTING.md) for setup, tests, and guidelines.
