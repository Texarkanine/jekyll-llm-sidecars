# Active Context

## Current Task: issue-25-llms-full-format
**Phase:** QA - COMPLETE (FAIL)

## What Was Done
- Implemented Unit 1: added `Entry#preamble` lazy slot with required `preamble_computer:` on `Entry.new`/`Entry#initialize`, changed `Preamble.call(entry)` to read `entry.summary.name` and `entry.item` without recomputing `Summary.line`, wired `Census` to pass `preamble_computer: ->(entry) { Preamble.call(entry) }`, and updated `Generator#render_row` `:sidecar` branch to use `entry.preamble`.
- Implemented Unit 2: extracted `Generator#scope_header_blocks(scope)` shared by `index_text` and `corpus_text`, updated `corpus_text(row, site)` and `corpus_block(entry, site)` to format `llms-full.txt` with the matching `llms.txt` scope header, `entry.preamble`, `Source: <html_url>` via `absolute(site, entry.item.url)`, stripped body (omitted when empty), single blank line between blocks, and single trailing newline.
- Implemented Unit 3: updated `README.md`, `memory-bank/productContext.md`, and `memory-bank/systemPatterns.md`, plus recorded a superseding SumMem note and completed its requested nap (addressing Preflight Advisory #1 and #2).
- Files modified:
  - `/home/mobaxterm/worktrees/Texarkanine/jekyll-llm-sidecars/jekyll-llm-sidecars-feat/issue-25/lib/jekyll-llm-sidecars/entry.rb`
  - `/home/mobaxterm/worktrees/Texarkanine/jekyll-llm-sidecars/jekyll-llm-sidecars-feat/issue-25/lib/jekyll-llm-sidecars/preamble.rb`
  - `/home/mobaxterm/worktrees/Texarkanine/jekyll-llm-sidecars/jekyll-llm-sidecars-feat/issue-25/lib/jekyll-llm-sidecars/census.rb`
  - `/home/mobaxterm/worktrees/Texarkanine/jekyll-llm-sidecars/jekyll-llm-sidecars-feat/issue-25/lib/jekyll-llm-sidecars/generator.rb`
  - `/home/mobaxterm/worktrees/Texarkanine/jekyll-llm-sidecars/jekyll-llm-sidecars-feat/issue-25/spec/entry_spec.rb`
  - `/home/mobaxterm/worktrees/Texarkanine/jekyll-llm-sidecars/jekyll-llm-sidecars-feat/issue-25/spec/preamble_spec.rb`
  - `/home/mobaxterm/worktrees/Texarkanine/jekyll-llm-sidecars/jekyll-llm-sidecars-feat/issue-25/spec/census_spec.rb`
  - `/home/mobaxterm/worktrees/Texarkanine/jekyll-llm-sidecars/jekyll-llm-sidecars-feat/issue-25/spec/scope_spec.rb`
  - `/home/mobaxterm/worktrees/Texarkanine/jekyll-llm-sidecars/jekyll-llm-sidecars-feat/issue-25/spec/generator_spec.rb`
  - `/home/mobaxterm/worktrees/Texarkanine/jekyll-llm-sidecars/jekyll-llm-sidecars-feat/issue-25/README.md`
  - `/home/mobaxterm/worktrees/Texarkanine/jekyll-llm-sidecars/jekyll-llm-sidecars-feat/issue-25/memory-bank/productContext.md`
  - `/home/mobaxterm/worktrees/Texarkanine/jekyll-llm-sidecars/jekyll-llm-sidecars-feat/issue-25/memory-bank/systemPatterns.md`
  - `.summem/` root store note and nap
- Key decisions: kept `preamble_computer:` injected on `Entry` for architectural consistency with `summary_computer:` and `body_computer:`; rebuilt `index_text` sections as blocks joined with `"\n\n"` and `"\n"` to share `scope_header_blocks(scope)` cleanly with `corpus_text`.
- Deviations from plan: split two planned combined-scenario examples in `spec/generator_spec.rb` into four single-site examples because `SiteFixtures#process_site` reuses `@temp_dir`.
- Verification: `ENFORCE_COVERAGE=1 bundle exec rspec` (232 examples, 0 failures, 436/436 100.00% line coverage), `bundle exec rubocop` (29 files, 0 offenses), `bundle exec mutant run` (3195/3195 mutations killed, 0 alive, 100.00% coverage).

## Next Step
- Transition to Level 2 QA phase (spawn subagent to run `/niko-qa`).
