# Project Brief: Issue #19 Rework — Resolve Post-PR #36 Mutant Survivors

## User Story

As a maintainer of `jekyll-llm-sidecars`, after rebasing PR [#38](https://github.com/Texarkanine/jekyll-llm-sidecars/pull/38) (`ci/issue-19`) onto `origin/main` (which now includes merged PR [#36](https://github.com/Texarkanine/jekyll-llm-sidecars/pull/36)), all 19 remaining Mutant survivors must be resolved so `ENFORCE_COVERAGE=1 bundle exec rspec`, `bundle exec rubocop`, and `bundle exec mutant run` all pass and PR #38 can go green.

## Requirements

- Resolve all 19 surviving mutations across 5 subjects introduced or surfaced by PR #36:
  - `JekyllLlmSidecars::Census#warn_unknown_labels` (4 alive)
  - `JekyllLlmSidecars::Census#warn_unwritable_collections` (2 alive)
  - `JekyllLlmSidecars::Configuration#initialize` (1 alive)
  - `JekyllLlmSidecars::Configuration#warn_non_mapping` (7 alive)
  - `JekyllLlmSidecars::Configuration#warn_unknown_keys` (5 alive)
- Follow `CONTRIBUTING.md`: resolve each survivor by simplifying redundant code (Bucket A) or adding observing examples (Bucket B).
- Do not ignore survivors, do not ignore whole subjects, do not change `coverage_criteria`, do not use `send`/`__send__` on private methods, and do not stub or mock the system under test.
- Keep `ENFORCE_COVERAGE=1 bundle exec rspec`, `bundle exec rubocop`, and `bundle exec mutant run` (100.00% mutation coverage, 0 alive, 0 timeouts) green.
- Push branch `ci/issue-19` so PR #38 can go green.

## Constraints

- Work strictly in `/home/mobaxterm/worktrees/Texarkanine/jekyll-llm-sidecars/issue-19` on branch `ci/issue-19` (base branch: `main`).
- Keep existing `config/mutant.yml` ignore patterns and `coverage_criteria` unchanged.
- Ensure all new/updated RSpec examples are nested under `#method` or `.method` describes so Mutant selects them for the intended subjects.

## Acceptance Criteria

- `ENFORCE_COVERAGE=1 bundle exec rspec` exits 0 with 100% line coverage.
- `bundle exec rubocop` exits 0 with 0 offenses.
- `bundle exec mutant run` exits 0 with 100.00% mutation coverage (0 alive, 0 timeouts).
- Branch `ci/issue-19` is pushed to remote with all changes committed cleanly.
