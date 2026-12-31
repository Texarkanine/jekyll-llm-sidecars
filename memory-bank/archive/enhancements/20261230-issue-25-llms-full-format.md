---
task_id: issue-25-llms-full-format
complexity_level: 2
date: 2026-12-30
status: completed
---

# TASK ARCHIVE: Start each page in `llms-full.txt` with an H1, its sidecar header, and its URL

## SUMMARY

Implemented [GitHub issue #25](https://github.com/Texarkanine/jekyll-llm-sidecars/issues/25): every `llms-full.txt` file (root, category, collection, and custom scopes) now opens with the same H1 scope title and optional blockquote description as its matching `llms.txt`, formats each page block with its shared sidecar header (`Entry#preamble`), a `Source: <html_url>` paragraph, and its rendered source body, separates blocks with one blank line, and ends with exactly one newline. Each page's preamble computes once from `entry.summary` and is shared between sidecars and corpus blocks while sidecars remain unchanged. Documentation (`README.md`, `memory-bank/productContext.md`, `memory-bank/systemPatterns.md`) and SumMem were updated, and QA passed on the third run with 238 passing specs, 100.00% line coverage, 0 RuboCop offenses, and 3202/3202 Mutant kills.

## REQUIREMENTS

- Each page block in `llms-full.txt` starts with the exact header its sidecar starts with: an H1 of the title, plus for a post the `YYYY-MM-DD` date line (with ` - author` when `author` is a non-blank string).
- Followed as its own paragraph by `Source: <url>` using the page's HTML URL built identically to `llms.txt` links (`absolute(site, entry.item.url)`).
- Followed by the rendered source body (front matter removed, Liquid rendered), with HTML-source pages still excluded.
- Root, category, collection, and custom-scope `llms-full.txt` files open with the same scope header as the matching `llms.txt`, including the missing-title (`#`) and optional blockquote description rules.
- One blank line separates blocks, and the file ends with exactly one newline.
- Sidecars remain unchanged (no `Source:` line).
- Each page's header text is computed once and shared across its sidecar and corpus blocks, reading `entry.summary` instead of recomputing `Summary.line`.
- `README.md` and persistent `memory-bank/` notes describe the new format, and the suite maintains 100% SimpleCov line coverage, 0 RuboCop offenses, and 100% Mutant coverage.

## IMPLEMENTATION

The implementation followed a 3-unit TDD plan plus two QA-driven hardening fixes:

- **Shared preamble slot (`lib/jekyll-llm-sidecars/entry.rb`, `lib/jekyll-llm-sidecars/preamble.rb`, `lib/jekyll-llm-sidecars/census.rb`)**: Added a lazy `Entry#preamble` slot backed by an injected `preamble_computer:` keyword on `Entry.new` (matching `summary_computer:` and `body_computer:`), updated `Preamble.call(entry)` to read `entry.summary.name` and `entry.item` without recomputing `Summary.line`, wired `Census` to supply `->(entry) { Preamble.call(entry) }`, and updated `Generator#render_row` `:sidecar` to concatenate `"#{entry.preamble}#{entry.body}"`.
- **Shared scope header and corpus format (`lib/jekyll-llm-sidecars/generator.rb`)**: Extracted `scope_header_blocks(scope)` shared by `index_text` and `corpus_text`. Implemented `corpus_text(row, site)` and `corpus_block(entry, site)` to render `<preamble>Source: <html_url>`, strip trailing newlines via `sub(/\n+\z/, "")` (preserving Markdown two-space hard line breaks), omit the body paragraph when empty, join blocks with `"\n\n"`, and terminate with a single `"\n"`.
- **Scope header normalization (`lib/jekyll-llm-sidecars/scope.rb`)**: Two QA runs uncovered that dropping `index_text`'s old trailing `sub(/\n+\z/, "")` exposed untrimmed trailing newlines from YAML block scalars (`description: >`, `title: >`), causing double blank lines or double trailing newlines in `llms-full.txt` and empty `llms.txt`. Normalized both `@title = title.to_s.strip` and `description.to_s.strip` in `Scope#initialize` so every scope and both output files normalize identically.
- **Documentation and memory (`README.md`, `memory-bank/productContext.md`, `memory-bank/systemPatterns.md`, `.summem/`)**: Updated `### llms-full.txt` and `### Custom Scopes` in `README.md`, updated persistent product and system-pattern docs, and recorded a superseding SumMem root note.

Preflight passed with advisory (`PASS WITH ADVISORY`), confirming Jekyll's `YAML_FRONT_MATTER_REGEXP` strips blank lines after front matter so `corpus_block` only needs trailing-newline stripping; code comments and SumMem advisories were addressed during Build, while the optional idea to drop the injected `preamble_computer:` was intentionally left as-is to keep uniform slot decoupling on `Entry`.

## TESTING

Specs were added or updated across `spec/entry_spec.rb`, `spec/preamble_spec.rb`, `spec/census_spec.rb`, `spec/scope_spec.rb`, and `spec/generator_spec.rb`, covering lazy memoization and interning of `Entry#preamble`, `Preamble.call(entry)` avoiding `Summary.line`, compute-once sharing across sidecars and multiple corpora, root/category/collection/custom-scope headers, missing title/description combinations, empty-body and newline-only bodies, HTML-only corpora, `Source:` URL formatting (`baseurl` variants, spaces, non-ASCII, raw `?`, preserved `%3F`, `create_markdown: false`), sidecar non-regression, and YAML trailing-newline titles and descriptions.

- **QA Run 1 (FAIL)**: Caught trailing-newline `description` causing extra blank lines in `llms-full.txt` and double trailing newline in empty `llms.txt`; also flagged adding multi-newline and newline-only body specs. Resolved in Build (`Scope#initialize` description trim + new specs).
- **QA Run 2 (FAIL)**: Caught symmetric trailing-newline `title` causing extra blank lines after H1 and double trailing newline when description and entries are absent. Resolved in Build (`Scope#initialize` title trim + new specs).
- **QA Run 3 (PASS)**: Verified all blocking findings resolved, confirmed built-site output on trailing-newline and whitespace-only titles, and passed with only minor advisories: one spec example name in `spec/generator_spec.rb` (`"trims a trailing newline from the site description in llms-full.txt and empty llms.txt"`) now also tests a trailing-newline title, and three pre-existing out-of-scope edge cases (page `title` or post `author` ending in a newline, trailing CRLF runs in bodies, multi-paragraph descriptions) match `origin/main` or conflict with keeping sidecars unchanged.
- **Final automated checks**: `ENFORCE_COVERAGE=1 bundle exec rspec` (238 examples, 0 failures, 437/437 lines, 100.00% coverage), `bundle exec rubocop` (29 files, 0 offenses), and full `bundle exec mutant run` (3202/3202 mutations killed, 0 alive, 0 timeouts, 100.00% coverage).

## LESSONS LEARNED

- **Normalize YAML-fed metadata at the `Scope` boundary**: YAML folded and literal block scalars (`>` / `|`) append a trailing `\n`. Stripping both `title` and `description` in `Scope#initialize` guarantees consistent block spacing and a single trailing newline across `llms.txt` and `llms-full.txt` for every scope type.
- **100% line and Mutant coverage still misses unexercised input shapes**: Mutant only mutates existing code paths; when a refactor removes an implicit safety net (such as `index_text`'s final `sub(/\n+\z/, "")`), explicit boundary inputs (empty sites, trailing-newline YAML scalars) must be probed directly.
- **`SiteFixtures#process_site` shares `@temp_dir` per example**: Keep one `process_site` call per RSpec `it` block so a second site build does not overwrite the first site's `_site/`.

## PROCESS IMPROVEMENTS

- **Apply symmetric fixes together**: When QA flags an input-normalization gap on one field of a pair (`Scope#description`), check and fix its sibling (`Scope#title`) in the same pass instead of narrowly patching only the reported field and incurring an extra QA cycle.

## TECHNICAL IMPROVEMENTS

- **`Entry#preamble` injection tradeoff**: `Preamble` derives purely from `entry.summary` and `entry.item`, so `Entry#preamble` could optionally call `Preamble.call(self)` directly instead of requiring an injected `preamble_computer:`. Keeping the injected computer was chosen for uniform slot decoupling across `Entry`, at the cost of one extra keyword at `Entry.new` call sites.
- **Follow-up normalization candidates (out of scope here)**: Page `title` or post `author` values ending in a newline, trailing CRLF runs in bodies, and multi-paragraph scope descriptions remain unnormalized (matching `origin/main` and preserving untouched sidecars) and could be addressed in separate issues if needed.

## NEXT STEPS

None for this task. Branch `feat/issue-25` is verified and archived; open a pull request when the operator is ready.
