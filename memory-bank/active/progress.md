# Progress

Update `llms-full.txt` to open with the matching `llms.txt` scope header, format each page block with its shared sidecar header, a `Source: <url>` paragraph using the HTML page URL, and its rendered body, end with a single newline, compute each page header once from `entry.summary`, and document the new format in `README.md` and `memory-bank/`.

**Complexity:** Level 2

## 2026-12-30 - COMPLEXITY-ANALYSIS - COMPLETE

* Work completed
    - Verified GitHub issue #25 against `main` and confirmed it is unimplemented.
    - Classified task as Level 2 (Simple Enhancement), matching prior `sidecar-preamble` work.
    - Initialized `memory-bank/active/` files (`projectbrief.md`, `activeContext.md`, `tasks.md`, `progress.md`).
* Decisions made
    - Treat issue #25 description as approved intent per operator instructions.
* Insights
    - `Entry` already uses lazy computer-injected slots (`summary`, `body`); adding a `preamble` slot fits the established pattern cleanly and avoids recomputing `Summary.line` or re-running `Preamble.call` across sidecar and corpus renders.

## 2026-12-30 - PLAN - COMPLETE

* Work completed
    - Completed Level 2 Test Plan (13 behaviors + edge cases) and 3-unit TDD Implementation Plan in `memory-bank/active/tasks.md`.
    - Completed Challenges & Mitigations, Pre-Mortem, and Technology Validation.
    - Updated `memory-bank/active/activeContext.md` to `PLAN - COMPLETE`.
* Decisions made
    - Add required `preamble_computer:` to `Entry.new` and lazy `Entry#preamble` slot; update `Preamble.call(entry)` to read `entry.summary.name` and `entry.item`.
    - Extract `Generator#scope_header_blocks(scope)` shared between `index_text` and `corpus_text`.
    - Return `header` without `\n\n` when a corpus page body is empty after stripping trailing newlines.
* Insights
    - Grouping `Entry#preamble`, `Preamble.call(entry)`, `Census` wiring, and `Generator#render_row` `:sidecar` into Unit 1 avoids backtracking and keeps the entire suite green between units.

## 2026-12-30 - PREFLIGHT - COMPLETE

* Work completed
    - Ran Level 2 preflight checks (TDD encoding, conventions, dependency impact, conflicts, completeness). `.preflight-status` first line: `PASS WITH ADVISORY`.
* Decisions made
    - No plan edits; no TDD step swaps or strikes were needed.
* Insights
    - Jekyll's front-matter regex consumes blank lines after the closing `---`, so `item.content` has no leading newlines and stripping only trailing newlines in `corpus_block` is sufficient.
    - Advisories: record superseding SumMem notes for the old H2-per-page corpus format, refresh the `Entry`/`Preamble` class comments, keep the `index_text` refactor minimal, and optionally derive `Entry#preamble` without an injected computer.

## 2026-12-30 - BUILD - COMPLETE

* Work completed
    - Unit 1: Added `Entry#preamble` lazy slot with `preamble_computer:`, changed `Preamble.call(entry)` to read `entry.summary.name` and `entry.item`, wired `Census`, updated `Generator#render_row` `:sidecar`, and updated/added unit specs (`spec/entry_spec.rb`, `spec/preamble_spec.rb`, `spec/census_spec.rb`, `spec/scope_spec.rb`).
    - Unit 2: Extracted `Generator#scope_header_blocks(scope)` shared by `index_text` and `corpus_text`, implemented the new `llms-full.txt` format (`entry.preamble`, `Source: <html_url>`, stripped body, blank-line separation, single trailing newline) in `Generator`, and updated/added specs in `spec/generator_spec.rb`.
    - Unit 3: Updated `README.md`, `memory-bank/productContext.md`, `memory-bank/systemPatterns.md`, and recorded a superseding SumMem note (+ requested nap).
    - Verified `ENFORCE_COVERAGE=1 bundle exec rspec` (232 examples, 0 failures, 100.00% line coverage), `bundle exec rubocop` (29 files, 0 offenses), and `bundle exec mutant run` (3195/3195 kills, 0 alive, 100.00% coverage).
* Decisions made
    - Kept `preamble_computer:` injected on `Entry` for consistency with `summary_computer:` and `body_computer:`.
    - Split two dual-site examples into four single-site examples in `spec/generator_spec.rb` because `SiteFixtures#process_site` reuses `@temp_dir`.
* Insights
    - Sharing `scope_header_blocks` and expressing `index_text` sections as blocks simplified `Generator` while achieving 100% mutation coverage on the first Mutant run.

## 2026-12-30 - QA - COMPLETE (FAIL)

* Work completed
    - Reviewed the implementation against the plan, the project brief, and issue #25.
    - Reran rspec (232 examples, 0 failures, 100% line coverage), RuboCop (0 offenses), and Mutant (3195/3195 killed).
    - Compared built output from `origin/main` and this branch on edge-case sites.
* Decisions made
    - FAIL: a scope description that ends in a newline breaks acceptance criterion 5 in `llms-full.txt` and regresses the final newline of an `llms.txt` with no entries. Build must rerun; the plan stands.
* Insights
    - Full line and mutation coverage did not catch this, because no spec uses a description that ends in a newline.

## 2026-12-30 - BUILD - COMPLETE (QA fix)

* Work completed
    - Wrote failing specs in `spec/scope_spec.rb` and `spec/generator_spec.rb` reproducing the trailing-newline description bug across `llms-full.txt`, HTML-only `llms-full.txt`, and empty `llms.txt`, plus non-string description coercion, newline-only bodies, and multi-trailing-newline bodies.
    - Fixed `Scope#initialize` in `lib/jekyll-llm-sidecars/scope.rb` to strip `description.to_s` before storing `@description` when non-empty.
    - Verified `ENFORCE_COVERAGE=1 bundle exec rspec` (236 examples, 0 failures, 100.00% line coverage), `bundle exec rubocop` (29 files, 0 offenses), and `bundle exec mutant run` (3198/3198 kills, 0 alive, 100.00% coverage).
* Decisions made
    - Stripped `description` centrally in `Scope#initialize` so every scope and both `llms.txt` and `llms-full.txt` share the same normalized description.
    - Retained `sub(/\n+\z/, "")` in `corpus_block` rather than `rstrip` to avoid stripping Markdown two-space hard line breaks.
* Insights
    - Stripping in `Scope#initialize` also fixes the pre-existing extra blank line after `description: >` in `llms.txt` when entries exist.

## 2026-12-30 - QA - COMPLETE (FAIL, second run)

* Work completed
    - Reviewed the full branch diff against the plan and the issue's acceptance criteria.
    - Ran `ENFORCE_COVERAGE=1 bundle exec rspec` (236 examples, 0 failures, 100% line coverage), `bundle exec rubocop` (0 offenses), and `bundle exec mutant run` (3198/3198 killed).
    - Compared built output from `origin/main` and this branch on edge-case sites. Confirmed that the description fix works.
* Decisions made
    - FAIL: a scope title that ends in a newline breaks acceptance criterion 5 and regresses the final newline of an `llms.txt` with no description and no entries. Build must rerun; the plan stands.
* Insights
    - The first QA run reported this defect for the description only. The title goes through the same header helper and needs the same trim.

## 2026-12-30 - BUILD - COMPLETE (second QA fix)

* Work completed
    - Wrote failing specs in `spec/scope_spec.rb` and `spec/generator_spec.rb` reproducing the trailing-newline title defect on `llms-full.txt` and empty `llms.txt`.
    - Updated `Scope#initialize` in `lib/jekyll-llm-sidecars/scope.rb` to `@title = title.to_s.strip`.
    - Verified `ENFORCE_COVERAGE=1 bundle exec rspec` (238 examples, 0 failures, 100.00% line coverage), `bundle exec rubocop` (29 files, 0 offenses), and `bundle exec mutant run -- 'JekyllLlmSidecars::Scope#initialize'` (41/41 kills, 0 alive, 100.00% coverage).
* Decisions made
    - Stripped `title` alongside `description` in `Scope#initialize` so both header fields share identical normalization.
* Insights
    - Both `Scope#title` and `Scope#description` now strip leading and trailing whitespace/newlines symmetrically.

## 2026-12-30 - QA - COMPLETE (PASS, third run)

* Work completed
    - Reviewed the full branch diff, and the change since the second QA run, against the plan and the acceptance criteria.
    - Ran `ENFORCE_COVERAGE=1 bundle exec rspec` (238 examples, 0 failures, 100% line coverage), `bundle exec rubocop` (0 offenses), and a full `bundle exec mutant run` (3202/3202 killed).
    - Built sites with a title that ends in a newline and with a whitespace-only title. The headers and final newlines are now correct.
* Decisions made
    - PASS: no remaining findings block acceptance. The advisories are a stale example name and three known out-of-scope edge cases.
* Insights
    - Trimming both scope header fields in `Scope#initialize` fixes `llms.txt` and `llms-full.txt` together, because both files use `scope_header_blocks`.

## 2026-12-30 - REFLECT - COMPLETE

* Work completed
    - Wrote reflection document `memory-bank/active/reflection/reflection-issue-25-llms-full-format.md`.
    - Reconciled persistent memory bank files (`productContext.md`, `systemPatterns.md`, `techContext.md`); all three skipped with receipts.
    - Updated `memory-bank/active/activeContext.md` to `REFLECT COMPLETE`.
* Decisions made
    - Stop at terminal Reflect node; await operator input for `/niko-archive` (no PR opened per operator instructions).
* Insights
    - Applying symmetric normalization across sibling fields (`Scope#title` and `Scope#description`) together avoids redundant QA cycles.
