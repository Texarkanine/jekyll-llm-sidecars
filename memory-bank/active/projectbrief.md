# Project Brief

## User Story

As a site author, I want the plugin's links to match the links my own templates make with `absolute_url`, so that a `baseurl` written without a leading slash, or with a trailing one, still gives working links.

Source: [issue #21](https://github.com/Texarkanine/jekyll-llm-sidecars/issues/21). The operator treated the issue description as approved intent.

## Use-Case(s)

### Irregular baseurl

A site sets `url: https://example.com` and `baseurl` to `blog` or `/blog/`. Plugin-written links and `{{ "/about.md" | absolute_url }}` currently disagree:

| `baseurl` | Plugin writes | `{{ "/about.md" \| absolute_url }}` gives |
| --- | --- | --- |
| `blog` | `https://example.comblog/about.md` | `https://example.com/blog/about.md` |
| `/blog/` | `https://example.com/blog//about.md` | `https://example.com/blog/about.md` |

The same helper builds the `href` of each `<link rel="alternate">` tag, so those break the same way.

### Regular baseurl

A site with a regular `baseurl` such as `/blog` sees no change.

## Requirements

1. Every URL the plugin writes (`llms.txt` links, alternate-link `href`s, and any later URL output such as the page URL line in #25) equals what Jekyll's `absolute_url` filter returns for the same path on the same site.
2. Specs cover `baseurl` set to `blog`, `/blog/`, `/blog`, an empty string, and missing.
3. With no `url`, links stay root-relative paths, as now.
4. Escaped characters stay escaped in links, for example `/my%20page.md`.

## Constraints

1. Reuse Jekyll's URL filter logic rather than writing a second version of it.
2. When `url` ends in `/`, Jekyll's own filter keeps the double slash (`https://example.com//blog/about.md`). Matching Jekyll means keeping it too, because the site's own pages have the same links. Do not "fix" that case differently from Jekyll.
3. A spec with `baseurl: blog` fails before the fix and passes after it.

## Acceptance Criteria

1. Every URL the plugin writes equals what Jekyll's `absolute_url` filter returns for the same path on the same site.
2. Specs cover `baseurl` set to `blog`, `/blog/`, `/blog`, an empty string, and missing.
3. With no `url`, links stay root-relative paths.
4. Escaped characters stay escaped in links, for example `/my%20page.md`.
5. A spec with `baseurl: blog` fails before the fix and passes after it.
