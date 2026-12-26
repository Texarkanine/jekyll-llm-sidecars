# Project Brief: Issue 19 Rework — Resolve Post-Rebase Mutant Survivors

## User Story

As a maintainer of `jekyll-llm-sidecars`, after rebasing PR [#38](https://github.com/Texarkanine/jekyll-llm-sidecars/pull/38) (`ci/issue-19`) onto `origin/main` (which now includes merged PR [#36](https://github.com/Texarkanine/jekyll-llm-sidecars/pull/36)), all 19 remaining Mutant survivors must be resolved so `ENFORCE_COVERAGE=1 bundle exec rspec`, `bundle exec rubocop`, and `bundle exec mutant run` all pass and PR #38 can go green.

## Requirements

- Resolve all 19 surviving Mutant mutations across the 5 affected subjects so `bundle exec mutant run` exits 0 at 100.00% mutation coverage:
  - `JekyllLlmSidecars::Census#warn_unknown_labels` (4 alive)
  - `JekyllLlmSidecars::Census#warn_unwritable_collections` (2 alive)
  - `JekyllLlmSidecars::Configuration#initialize` (1 alive)
  - `JekyllLlmSidecars::Configuration#warn_non_mapping` (7 alive)
  - `JekyllLlmSidecars::Configuration#warn_unknown_keys` (5 alive)
- Follow `CONTRIBUTING.md` buckets A and B as the default: simplify redundant code (Bucket A) or add observing examples (Bucket B).
- Mutant ignore bar (exceptional only): an ignore in `config/mutant.yml` is allowed only when a survivor is unkillable or killing it would be incredibly contorted and impractical, backed by (1) proof showing the mutation, attempted observation/simplification, and why it fails, (2) proof that the code is the right way to write it, and (3) a comment in `config/mutant.yml` recording that proof. Do not ignore a whole subject and do not change `coverage_criteria`. For these 19 survivors, kill all 19 without ignores unless a check proves otherwise.
- Do not rewrite `CONTRIBUTING.md` or add a repo rule file in this rework.
- Do not use `send`/`__send__` on private methods and do not stub or mock the system under test.
- Keep `ENFORCE_COVERAGE=1 bundle exec rspec`, `bundle exec rubocop`, and `bundle exec mutant run` all green.
- Push branch `ci/issue-19` to `origin` so PR #38 can go green.

## Constraints

- Work strictly in `/home/mobaxterm/worktrees/Texarkanine/jekyll-llm-sidecars/issue-19` on branch `ci/issue-19` (base branch: `main`).
- Preserve all public behavior and warning contracts introduced by PR #36 (`Configuration` option validation warnings, `Hash` subclass acceptance, `include_paths` deduplication, and `Census` unknown-label and unwritable-collection warnings).
- Preserve all prior issue #19 CI and coverage gate changes already on `ci/issue-19`.
- Keep all new or updated RSpec examples nested under `#method` or `.method` describes so Mutant selects them for the intended subjects.

## Acceptance Criteria

- `ENFORCE_COVERAGE=1 bundle exec rspec` exits 0 with 100% line coverage.
- `bundle exec rubocop` exits 0 with 0 offenses.
- `bundle exec mutant run` exits 0 with 0 alive mutations and 0 timeouts (100.00% coverage).
- Branch `ci/issue-19` is pushed to `origin` cleanly.
