# Project Brief

## User Story

As a site author, I want public sidecar links to keep reserved percent-encodings such as `%3F`, so that a permalink like `/a%3Fb/` does not become a query URL in `llms.txt` or the alternate tag.

## Use-Case(s)

### Use-Case 1

A page uses `permalink: /a%3Fb/`. The sidecar file is written at the decoded destination `_site/a?b/index.md`. The public href stays `.../a%3Fb/index.md`.

### Use-Case 2

A page URL still has a raw space or non-ASCII character. Public hrefs continue to escape those characters, for example `/my%20page.md` and `/caf%C3%A9.md`.

## Requirements

1. Keep reserved encodings such as `%3F` in public hrefs (`llms.txt` and the alternate tag).
2. Still escape raw spaces and non-ASCII characters in public hrefs.
3. Keep writing sidecars at decoded destination paths, matching Jekyll.
4. Existing escaped-URL, occupation, keep, and fallback-href behavior stays green.

## Constraints

1. Rework is limited to the finding in https://github.com/Texarkanine/jekyll-llm-sidecars/pull/34#discussion_r5057989933.
2. Manifest row paths stay URL-form. Destination files still use `URL.unescape_path`.
3. Do not reopen the original issue-23 occupation, keep, or BuildState work except as needed for this href bug.

## Acceptance Criteria

1. A page with `permalink: /a%3Fb/` writes the sidecar at the decoded destination and links to the `%3F` href in `llms.txt` and the alternate tag.
2. Specs for `my page.md` and `café.md` still assert escaped public hrefs.
3. A permalink that left a space unescaped still produces an escaped fallback href.

## Rework Input

Director asked to rework completed PR #34 with one finding:

`llms.txt` and the alternate tag publish a query URL for a sidecar whose permalink encoded `?`. `absolute` unescapes the path and then calls `Jekyll::URL.escape_path`, which leaves `?` unescaped, so `permalink: /a%3Fb/` writes `_site/a?b/index.md` and links to `https://example.com/a?b/index.md`. Keep reserved encodings such as `%3F` in public hrefs, and still escape raw spaces and non-ASCII characters.
