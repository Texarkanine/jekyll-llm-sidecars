# Task: Start each page in `llms-full.txt` with an H1, its sidecar header, and its URL

* Task ID: issue-25-llms-full-format
* Complexity: Level 2
* Type: Simple Enhancement

Update `llms-full.txt` across root, category, collection, and custom scopes so each file starts with the matching `llms.txt` scope header, each page block starts with its shared sidecar header (H1 title, plus post date and optional author) followed by a `Source: <url>` paragraph using the page's HTML URL and its rendered body, blocks are separated by one blank line, and the file ends with exactly one newline. Compute each page's preamble once per `Entry` using `entry.summary` and share it between sidecars and corpus blocks. Update `README.md` and `memory-bank/` documentation to match.

## Test Plan (TDD)

### Behaviors to Verify

- **Entry preamble slot memoization**: Reading `entry.preamble` multiple times → runs `preamble_computer` once (passing `entry`) and returns the exact same object to every reader.
- **Entry preamble slot laziness**: Reading `entry.summary` or `entry.body` without reading `entry.preamble` → does not invoke `preamble_computer`.
- **Entry interning preserves preamble computer**: Calling `Entry.new` a second time for the same document with a different `preamble_computer` → returns the original `Entry` and its original `preamble` slot.
- **Preamble reads `entry.summary`**: Calling `Preamble.call(entry)` → uses `entry.summary.name` for the H1 and `entry.item` for post date/author metadata without calling `Summary.line`.
- **Census wires preamble slot**: `Census.call` → constructs each `Entry` with `preamble_computer: ->(entry) { Preamble.call(entry) }` so `entry.preamble` equals `Preamble.call(entry)`.
- **Sidecars unchanged**: Building a site with `create_markdown: true` → writes sidecars with `"#{entry.preamble}#{entry.body}"` and no `Source:` line.
- **Root `llms-full.txt` format**: Building a site with title, description, posts (with and without author), pages (titled and untitled, with H2 sections, Liquid, and `render_with_liquid: false`), and collection docs → starts with `# <title>\n\n> <description>`, formats each page block as `<preamble>Source: <html_url>\n\n<body_without_trailing_newlines>` in `llms.txt` order (Posts, Pages, other collections; newest date then path), separates blocks with `\n\n`, excludes HTML-source pages, and ends with exactly one `\n`.
- **Missing title and/or description in `llms-full.txt`**: Building a site with missing title and missing description → starts with `#\n\n`; with missing title and present description → starts with `#\n\n> <description>\n\n`; with present title and missing description → starts with `# <title>\n\n` (matching `llms.txt` rules).
- **Category, collection, and custom-scope `llms-full.txt`**: Building a site with `include_categories: true`, `include_collections: true`, and a registered custom scope builder → each scope's `llms-full.txt` opens with that scope's H1 title and blockquote description (`> Category: <name>`, `> Collection: <label>`, `> <custom description>`), followed by its scoped page blocks and a single trailing newline.
- **Empty corpus scope**: Building a site with `create_llms_full: true` and only HTML pages (no Markdown pages) → `llms-full.txt` contains only the scope header and a single trailing newline.
- **`Source:` URL rules**: Page URLs in `Source: <url>` use the HTML page URL via `absolute(site, entry.item.url)` — matching `llms.txt` `baseurl` slash rules (including no leading slash, trailing slash, unset `url`/`baseurl`), percent-encoding spaces/non-ASCII/raw `?` while preserving `%3F`, and staying the HTML URL whether `create_markdown` is `true` or `false`.
- **Body whitespace boundary cases**: Bodies ending in zero, one, or multiple newlines → exactly one blank line separates blocks and the file ends with one newline; a page with an empty or newline-only body → omits the body paragraph so no extra blank lines appear between blocks or at EOF.
- **Compute-once sharing**: Building a site with sidecars and multiple `llms-full.txt` corpora (root, category, collection) → `Preamble.call` runs once per Markdown document, `Summary.line` runs once per included document (never recomputed by `Preamble`), and `Body.call` runs once per Markdown document.

### Test Infrastructure

- Framework: RSpec (`ENFORCE_COVERAGE=1 bundle exec rspec` for 100% SimpleCov line coverage), RuboCop (`bundle exec rubocop`), Mutant 0.17 (`bundle exec mutant run`).
- Test location: `spec/` (`spec/entry_spec.rb`, `spec/preamble_spec.rb`, `spec/census_spec.rb`, `spec/scope_spec.rb`, `spec/generator_spec.rb`).
- Conventions: Fixture sites built via `SiteFixtures#build_site` and `SiteFixtures#process_site`; `Generator#generate` Mutant subjects must be killed by examples inside `spec/generator_spec.rb` under `describe "#generate"`.
- New test files: none.

## Implementation Plan

### 1. Shared page preamble slot on `Entry`, `Preamble.call(entry)`, and `Census` wiring — executable (done)

- Files:
  - `lib/jekyll-llm-sidecars/entry.rb`
  - `lib/jekyll-llm-sidecars/preamble.rb`
  - `lib/jekyll-llm-sidecars/census.rb`
  - `lib/jekyll-llm-sidecars/generator.rb`
  - `spec/entry_spec.rb`
  - `spec/preamble_spec.rb`
  - `spec/census_spec.rb`
  - `spec/scope_spec.rb`

1. Stub tests:
   - In `spec/entry_spec.rb`, add empty `describe "#preamble"` examples for memoizing once (passing `entry`) and lazy non-invocation when unread.
   - In `spec/preamble_spec.rb`, add an empty example verifying `Preamble.call(entry)` reads `entry.summary` without calling `Summary.line`.
   - Update existing `Entry.new` calls in `spec/entry_spec.rb`, `spec/scope_spec.rb`, and `spec/census_spec.rb` to pass `preamble_computer:`.
2. Stub interface:
   - In `lib/jekyll-llm-sidecars/entry.rb`, add `preamble_computer:` keyword parameter to `Entry.new` and `Entry#initialize` (with YARD `@param` comment) and stub `Entry#preamble` with YARD `@return` comment and empty body.
   - In `lib/jekyll-llm-sidecars/preamble.rb`, update `Preamble.call(entry)` signature and YARD `@param entry [Entry]` comment with empty body.
   - In `lib/jekyll-llm-sidecars/census.rb`, pass `preamble_computer: ->(entry) { Preamble.call(entry) }` to `Entry.new`.
3. Write tests and run red:
   - Implement the new `Entry#preamble` examples in `spec/entry_spec.rb` (and assert `second.preamble` preserves the original slot in `.new`).
   - Update `spec/preamble_spec.rb` helper and direct `described_class.call(...)` calls to pass an `Entry`, and implement the example asserting `Summary` does not receive `:line` when `entry.summary` is supplied.
   - In `spec/census_spec.rb`, assert `entries.first.preamble` equals `JekyllLlmSidecars::Preamble.call(entries.first)`.
   - Run `bundle exec rspec spec/entry_spec.rb spec/preamble_spec.rb spec/census_spec.rb` and verify the new/updated tests fail.
4. Write code and run green:
   - Implement `@preamble = UNSET` and `Entry#preamble` (`return @preamble unless @preamble.equal?(UNSET); @preamble = @preamble_computer.call(self)`) in `lib/jekyll-llm-sidecars/entry.rb`.
   - Implement `Preamble.call(entry)` reading `entry.summary.name` and `meta_line(entry.item)` in `lib/jekyll-llm-sidecars/preamble.rb`.
   - Update `Generator#render_row` `:sidecar` branch in `lib/jekyll-llm-sidecars/generator.rb` to `"#{entry.preamble}#{entry.body}"`.
   - Run `bundle exec rspec` and verify all tests pass.

### 2. New `llms-full.txt` format and shared scope header in `Generator` — executable (done)

- Files:
  - `lib/jekyll-llm-sidecars/generator.rb`
  - `spec/generator_spec.rb`

1. Stub tests:
   - In `spec/generator_spec.rb` under `describe "#generate"`, add empty examples for:
     - root `llms-full.txt` with post author, H2 inside body, scope header + blockquote, `Source:` HTML URLs, and single trailing newline
     - category, collection, and custom-scope `llms-full.txt` headers and blocks
     - missing title and/or missing description rules in `llms-full.txt`
     - empty-body page and empty corpus (HTML-only site) in `llms-full.txt`
     - `Source:` URL formatting matching `llms.txt` (`baseurl` without leading slash / with trailing slash, spaces/non-ASCII/`?`/`%3F`, and `create_markdown: false`)
     - compute-once sharing: `Preamble.call` once per Markdown doc and `Summary.line` once per included doc across sidecars and multiple corpora
     - sidecar unchanged (no `Source:` line)
2. Stub interface:
   - In `lib/jekyll-llm-sidecars/generator.rb`, stub private helper `scope_header_blocks(scope)` and update `corpus_text(row, site)` and `corpus_block(entry, site)` signatures (empty bodies) and `render_row` `:corpus` call to `corpus_text(row, site)`.
3. Write tests and run red:
   - Update the existing `llms-full.txt` expectations in `spec/generator_spec.rb` (`writes sidecars and joins corpus bodies...`, `leaves a blank line...`, `joins sidecar bodies...`, `starts each document in a category corpus...`) to assert the new format.
   - Implement all new stubbed examples in `spec/generator_spec.rb`.
   - Run `bundle exec rspec spec/generator_spec.rb` and verify the new and updated tests fail.
4. Write code and run green:
   - Implement `scope_header_blocks(scope)` returning `[scope.title.empty? ? "#" : "# #{scope.title}"]` plus `"> #{scope.description}"` when `scope.description` is truthy.
   - Update `index_text(scope, site, sidecar_paths)` to use `scope_header_blocks(scope)` and join blocks with `"\n\n"` plus trailing `"\n"`.
   - Implement `corpus_text(row, site)` combining `scope_header_blocks(row.scope)` and `ordered_entries(row.entries).map { |entry| corpus_block(entry, site) }`, joined with `"\n\n"` and ending with `"\n"`.
   - Implement `corpus_block(entry, site)` building `header = "#{entry.preamble}Source: #{absolute(site, entry.item.url)}"`, stripping trailing newlines from `entry.body`, returning `header` if `body.empty?`, else `"#{header}\n\n#{body}"`.
   - Run `ENFORCE_COVERAGE=1 bundle exec rspec`, `bundle exec rubocop`, and `bundle exec mutant run`, fixing any lint or mutation survivors.

### 3. Documentation updates — prose/policy (done)

- Files:
  - `README.md`
  - `memory-bank/productContext.md`
  - `memory-bank/systemPatterns.md`
- No tests: prose/policy artifact

1. Update `README.md`:
   - Rewrite `### llms-full.txt` to document the scope header (matching `llms.txt`, including missing title `#` and optional description blockquote across root, category, collection, and custom scopes), page block format (H1 title, post date/author line matching sidecars, `Source: <url>` with the HTML page URL, rendered source body with trailing newlines removed), single blank line between blocks, final newline, and exclusion of HTML source files.
   - Update `### Custom Scopes` so `title` and `description` are documented as becoming the H1 and blockquote of both `llms.txt` and `llms-full.txt`.
2. Update `memory-bank/productContext.md`:
   - Describe the updated `llms-full.txt` format (scope header matching `llms.txt`, shared sidecar header, `Source: <url>` HTML page URL, rendered source body, final newline) while keeping sidecars unchanged.
3. Update `memory-bank/systemPatterns.md`:
   - Document `Entry`'s three lazy slots (`summary`, `preamble`, `body`), `Preamble.call(entry)` reading `entry.summary.name`, sidecars using `entry.preamble + entry.body`, and `llms-full.txt` sharing both the `llms.txt` scope header and `entry.preamble` plus `Source: <url>` and body.

## Technology Validation

No new technology - validation not required.

## Dependencies

- Existing `JekyllLlmSidecars::UrlFilterHost` and `Generator#absolute` / `Generator#href_path` for `Source:` URL formatting.
- Existing `JekyllLlmSidecars::Entry` interning and lazy slot pattern.
- Existing `JekyllLlmSidecars::Preamble` date/author formatting.

## Challenges & Mitigations

- **Mutant 0.17 coverage on `Generator` and `Entry`**: Mutant selects `Generator#generate` examples only from `spec/generator_spec.rb` under `describe "#generate"`, and mutates every branch and argument. Mitigation: put all corpus/index/header/empty-body/URL edge-case tests inside `describe "#generate"` in `spec/generator_spec.rb`, cover every new `Entry#preamble` and `Preamble.call(entry)` branch in their own spec files, and run `bundle exec mutant run` as part of Build verification.
- **Preserving `llms.txt` byte-for-byte parity when extracting `scope_header_blocks`**: Refactoring `index_text` to share `scope_header_blocks` must not alter any existing `llms.txt` output (including missing title, missing description, and multi-section layout). Mitigation: keep all existing `llms.txt` exact-string assertions intact and verify zero regressions plus full coverage on missing-title and missing-description combinations.
- **Empty-body pages and empty corpora**: Concatenating `\n\n#{body}` unconditionally when `body` is empty would create extra blank lines between blocks or at EOF. Mitigation: return `header` directly when `body.empty?`, and test both an empty-body page followed by another page and an HTML-only site with `create_llms_full: true`.

## Pre-Mortem

- **Subtle `Source:` URL discrepancy (sidecar `.md` URL instead of HTML URL, or missed `baseurl`/escaping edge cases)**: Plan explicitly specifies `absolute(site, entry.item.url)` and dedicated tests covering HTML URL vs sidecar URL (with `create_markdown: true` and `false`), `baseurl` slash variants, spaces, non-ASCII, raw `?`, and `%3F`.
- **Overlooked `Entry.new` call site after adding required `preamble_computer:`**: Plan already audited every call site across `lib/` and `spec/` (`census.rb`, `entry_spec.rb`, `scope_spec.rb`, `census_spec.rb`) and updates all of them in Unit 1.
- **Mutant survivors on refactored `index_text` / `scope_header_blocks` / `corpus_block`**: Already covered by Challenge 1 and Challenge 2.
- **Incomplete doc updates leaving stale `## Title` or "does not repeat the sidecar's title" statements**: Plan explicitly updates `README.md` (`### llms-full.txt` and `### Custom Scopes`), `memory-bank/productContext.md`, and `memory-bank/systemPatterns.md` in Unit 3.

## Status

- [x] Initialization complete
- [x] Test planning complete (TDD)
- [x] Implementation plan complete
- [x] Technology validation complete
- [x] Pre-Mortem complete
- [x] Preflight
- [x] Build
- [x] QA

## QA Results

**FAIL** (resolved in Build rerun) - Full findings were in `memory-bank/active/.qa-validation-status`.

- [x] Blocking: a scope description that ends in a newline (YAML `description: >`) puts two blank lines after the `llms-full.txt` header, ends an HTML-only corpus with two newlines, and regresses the final newline of an `llms.txt` with no entries. Fixed in `Scope#initialize` using `description.to_s.strip` with failing examples added first in `spec/scope_spec.rb` and `spec/generator_spec.rb`.
- [x] Advisory: added examples for bodies ending in multiple newlines (`"Body\n\n\n"`) and newline-only bodies (`"\n\n"`) in `spec/generator_spec.rb`.
- [x] Advisory (evaluated, kept as-is): kept `sub(/\n+\z/, "")` in `corpus_block` rather than `rstrip` so Markdown trailing-space hard line breaks are preserved and behavior matches `README.md` ("trailing line breaks stripped") and `origin/main`.
- Advisory, no action for this issue: a body that starts with a Liquid tag keeps its leading blank lines, as in the sidecar.

### Second QA Run

**FAIL** (resolved in Build rerun) - Full findings were in `memory-bank/active/.qa-validation-status`.

- [x] Blocking: a scope title that ends in a newline (YAML `title: >`) puts two blank lines after the H1, and ends an `llms.txt` or `llms-full.txt` that has no description and no entries with two newlines. Fixed with `@title = title.to_s.strip` in `Scope#initialize` after writing failing examples in `spec/scope_spec.rb` and `spec/generator_spec.rb`.
- Advisory: a page `title` or post `author` that ends in a newline leaves two blank lines before `Source:`. Sidecars must stay unchanged, so this belongs in a separate issue.
- Advisory: `corpus_block` does not strip trailing CRLF runs or whitespace-only lines. Same as `origin/main`.
- Advisory: a description with an internal blank line leaves its second paragraph outside the blockquote. Same as `origin/main`.

### Third QA Run

**PASS** - Full findings are in `memory-bank/active/.qa-validation-status`.

- Resolved: the title fix (`@title = title.to_s.strip`) gives one blank line after the H1 and exactly one final newline in every case the second QA run reported. A whitespace-only title becomes `#`.
- Advisory: the existing example "trims a trailing newline from the site description in llms-full.txt and empty llms.txt" now also covers a title that ends in a newline, so its name is out of date. This is a naming issue only.
- Advisory: the three out-of-scope items from the second QA run still apply (page title or author ending in a newline, trailing CRLF in bodies, multi-paragraph descriptions).
