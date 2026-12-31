# Project Brief

## User Story

As a language model reading `llms-full.txt`, I want each page to start with an unmistakable heading, its date and author, and its URL, so that I can tell where one page ends and the next begins, and can cite the page I quote.

Source specification: [GitHub issue #25](https://github.com/Texarkanine/jekyll-llm-sidecars/issues/25) (treated as approved intent).

## Use-Cases

### Root, Category, Collection, and Custom-Scope Corpora

When `create_llms_full` is enabled, each scope's `llms-full.txt` starts with the same H1 scope title and blockquote description as its matching `llms.txt`, followed by one block per included Markdown page in the same order as `llms.txt`.

### Shared Page Header Computation

Each included Markdown document computes its preamble header once via its `Entry` and shares it between its sidecar and any `llms-full.txt` corpora, reading `entry.summary` instead of recomputing `Summary.line`.

## Requirements

1. Each page block in `llms-full.txt` starts with exactly the header that page's sidecar starts with: an H1 of the title, then for a post the date line (`YYYY-MM-DD`, with ` - author` when `author` is a non-blank string).
2. Next, as its own paragraph, comes a line with the page's HTML URL (`Source: <url>`), built the same way as `llms.txt` links (using `absolute(site, entry.item.url)`).
3. Then the body follows, with front matter removed and Liquid rendered (unchanged from today).
4. Each `llms-full.txt` starts with the same header as the matching `llms.txt`: an H1 scope title (or `#` when missing) and a blockquote description (`> <description>`, omitted when missing), applying to root, category, collection, and custom-scope files.
5. One blank line separates blocks, and the file ends with exactly one newline.
6. Each page's header text is computed once and shared by its sidecar and its corpus blocks, reading `entry.summary` rather than recomputing `Summary.line`.
7. `README.md` (`llms-full.txt` section and scope docs) and `memory-bank/` notes (`productContext.md`, `systemPatterns.md`) describe the new format.

## Constraints

1. Sidecars are unchanged; adding the `Source:` URL line to sidecars is out of scope.
2. HTML-source pages remain excluded from `llms-full.txt`.
3. Must satisfy 100% SimpleCov line coverage (`ENFORCE_COVERAGE=1 bundle exec rspec`), RuboCop (`bundle exec rubocop`), and Mutant (`bundle exec mutant run`).
4. Do not open a pull request during `/niko`.

## Acceptance Criteria

1. Each page block starts with the exact header that page's sidecar starts with: an H1 of the title, then for a post the date line, with ` - author` when the author is set.
2. Next, as its own paragraph, comes `Source: <url>` with the page's HTML URL built the same way as `llms.txt` links.
3. Then the rendered source body follows, front matter removed and Liquid rendered.
4. Root, category, collection, and custom-scope `llms-full.txt` files start with the same scope header as the matching `llms.txt`, including the same missing-title (`#`) and missing-description rules.
5. One blank line separates blocks, and the file ends with exactly one newline.
6. Sidecars are unchanged (no `Source:` line).
7. Each page's header text is computed once and shared by its sidecar and its corpus blocks, and `Preamble.call` reads `entry.summary` instead of recomputing `Summary.line`.
8. `README.md` and `memory-bank/` notes describe the new format.
