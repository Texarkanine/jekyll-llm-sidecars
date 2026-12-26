---
task_id: issue-19-rework
complexity_level: 2
date: 2026-12-26
status: completed
---

# TASK ARCHIVE: Issue 19 Rework — Resolve Post-Rebase Mutant Survivors

## SUMMARY

After rebasing `ci/issue-19` onto `origin/main` (merged PR #36), all 19 surviving Mutant mutations across `JekyllLlmSidecars::Census` and `JekyllLlmSidecars::Configuration` were killed with 17 Bucket B observing-spec updates and 2 Bucket A simplification kills. No new `config/mutant.yml` ignores were added. `ENFORCE_COVERAGE=1 bundle exec rspec` (213 examples, 430/430 lines), `bundle exec rubocop` (0 offenses), and `bundle exec mutant run` (3,175/3,175 kills, 0 alive, 0 timeouts, 100.00%) are green. QA result: `PASS`. The original issue-19 CI and coverage work remains archived at `memory-bank/archive/enhancements/20261226-issue-19.md`.

## REQUIREMENTS

As a maintainer of `jekyll-llm-sidecars`, after rebasing PR #38 (`ci/issue-19`) onto `origin/main` (which now includes merged PR #36), all 19 remaining Mutant survivors must be resolved so `ENFORCE_COVERAGE=1 bundle exec rspec`, `bundle exec rubocop`, and `bundle exec mutant run` all pass and PR #38 can go green.

- Kill all 19 survivors across `Census#warn_unknown_labels` (4), `Census#warn_unwritable_collections` (2), `Configuration#initialize` (1), `Configuration#warn_non_mapping` (7), and `Configuration#warn_unknown_keys` (5).
- Follow `CONTRIBUTING.md` buckets A and B. An ignore in `config/mutant.yml` is allowed only when a survivor is unkillable or killing it would be incredibly contorted, with proof recorded in the ignore comment. Do not ignore a whole subject or change `coverage_criteria`.
- Do not rewrite `CONTRIBUTING.md`, add a repo rule file, use `send`/`__send__` on private methods, or stub or mock the system under test.
- Preserve public behavior and warning contracts from PR #36, and preserve prior issue #19 CI and coverage gate changes already on `ci/issue-19`.
- Keep new or updated RSpec examples nested under `#method` or `.method` describes so Mutant selects them for the intended subjects.
- Keep the three gates green and push `ci/issue-19` so PR #38 can go green.

## IMPLEMENTATION

Preflight recorded `PASS WITH ADVISORY` on the first plan. Build followed that plan with zero deviations and zero `config/mutant.yml` changes. `lib/jekyll-llm-sidecars/configuration.rb` stayed unchanged: both `block.is_a?(Hash)` checks were already correct, and the missing observation was a Hash subclass example inside `describe "#initialize"`.

`warnings_for` in `spec/census_spec.rb` and `spec/configuration_spec.rb` now captures raw `Jekyll.logger.warn` argument arrays. Exact `[topic, message]` assertions killed dropped-topic, `nil`-topic, empty-topic, `self.inspect`, `self.class`, `block`, and `nil` interpolation mutations. Two new `#initialize` examples cover a known key before an unknown key, and a `Class.new(Hash)` block that must emit no warnings and still read `configuration.markdown` as `false`.

`Census#warn_unwritable_collections` dropped a leftover `.uniq` because PR #36 already made `Configuration#include` unique. `Census#documents` and `Census#warn_unknown_labels` already iterated `@configuration.include` directly.

Key files:

- `spec/configuration_spec.rb`: raw `warnings_for` capture, exact warning tuples, and two new `#initialize` examples
- `spec/census_spec.rb`: raw `warnings_for` capture and exact unknown-label warning tuple
- `lib/jekyll-llm-sidecars/census.rb`: `@configuration.include.each` in `warn_unwritable_collections`

`productContext.md`, `systemPatterns.md`, and `techContext.md` were left unchanged: product use cases, runtime architecture, and tooling contracts did not change.

## TESTING

QA independently re-ran the gates and recorded `PASS`. Under the locked gems, `ENFORCE_COVERAGE=1 bundle exec rspec` ran 213 examples with 0 failures and 430/430 lines (100.00%). `bundle exec rubocop` reported 0 offenses in 29 files. `bundle exec mutant run` exited 0 with 3,175/3,175 kills, 0 alive, and 0 timeouts (129.11s). Build had already confirmed the same three gates, using targeted Mutant runs on `JekyllLlmSidecars::Configuration*` (5.85s) and `JekyllLlmSidecars::Census*` (9.98s) before the full 125.69s suite.

QA findings: all 19 survivors resolved as planned; `census.rb` now matches the other `Configuration#include` iterators; specs observe the logged `[topic, message]` pair without stubbing the system under test or using `send`; README and CHANGELOG need no update because user-facing behavior did not change.

Advisories left open: `#markdown` "reads flags from a hash subclass" now overlaps the new `#initialize` Hash subclass example (harmless, non-blocking). Centralizing the five `Jekyll.logger.warn("Jekyll LLM Sidecars:", ...)` call sites stays out of scope.

## LESSONS LEARNED

Adding a `describe "#initialize"` block narrows Mutant's expression selector for `#initialize` to examples inside that block. Hash subclass assertions that live only under `#markdown` stop covering `#initialize` once `#initialize` has its own describe group.

Capturing raw `Jekyll.logger.warn` argument arrays and asserting the exact `[topic, message]` pair kills two Mutant escapes that substring checks miss: topic-argument mutations, and `self.inspect` surviving because `self` holds `@configuration` or `@block` containing the inspected key string.

Moving `.uniq` upstream into `Configuration#include` turns a downstream `.uniq` such as `Census#warn_unwritable_collections` into a redundant survivor.

## PROCESS IMPROVEMENTS

Targeted Mutant subject globs during Build give sub-10-second red/green verification before the roughly two-minute full suite run.

For Bucket B observing examples, RSpec can be green on the first run because production code is already correct. The red signal is the recorded Mutant baseline, not a forced RSpec failure.

## TECHNICAL IMPROVEMENTS

A single `JekyllLlmSidecars.warn(message)` helper holding the `"Jekyll LLM Sidecars:"` topic, paired with one shared `spec/support` capture helper that records `[topic, message]` tuples, would remove topic-literal duplication across `census.rb`, `configuration.rb`, and `generator.rb` and prevent topic-drop survivors at every new warning site. This rework left that refactor deferred so the change stayed scoped to issue #19.

## NEXT STEPS

Push `ci/issue-19` so PR #38 CI runs against the green commit. The overlapping `#markdown` Hash subclass example and the warning-helper refactor remain optional follow-ups.
