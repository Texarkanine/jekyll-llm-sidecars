# Project Brief

## User Story

As a maintainer of `jekyll-llm-sidecars`, I want pull requests to enforce 100% line coverage and 100% Mutant mutation coverage in the main `Test` job of `.github/workflows/ci.yaml` so that regressions and major dependency bumps meet the repository's testing gates automatically.

## Use-Case

### Use-Case 1: Pull Request CI Gate

When a pull request targets `main`, the `Test` job in `.github/workflows/ci.yaml` runs RSpec with 100% line coverage enforcement, runs RuboCop, and runs `bundle exec mutant run`, failing the job if line coverage drops below 100% or if any mutation survives.

## Requirements

1. Enforce 100% line coverage in the `Test` job of `.github/workflows/ci.yaml` so the job fails when line coverage is under 100%.
2. Run `bundle exec mutant run` in the `Test` job of `.github/workflows/ci.yaml` and fail the job when it exits non-zero, with enough job timeout for the full mutation run to complete.
3. Resolve all remaining surviving mutations on current `main` (branched after #28, #24, #23, and #20 merged) so `bundle exec mutant run` achieves 100% mutation coverage and exits 0.

## Constraints

1. Start from `main` after #28, #24, and #23 have merged (verified: `HEAD` is `e93b205`).
2. Keep the main `Test` job on `.ruby-version` (`ruby:<.ruby-version>` container) and `Gemfile.lock`. Run Mutant once, on that main combination, not in the Ruby 3.3 or Jekyll 4.4.0 matrix jobs.
3. Follow `CONTRIBUTING.md` when resolving each surviving mutation: simplify redundant code or add an observing example. An ignore is allowed only when a structure check shows the variants cannot be told apart. Do not ignore whole subjects, do not change `coverage_criteria`, do not use `send`/`__send__` to test private methods, and do not stub/mock the system under test.
4. Keep `bundle exec rspec`, `bundle exec rubocop`, and `bundle exec mutant run` green.
5. Source issue: https://github.com/Texarkanine/jekyll-llm-sidecars/issues/19

## Acceptance Criteria

1. `bundle exec rspec` passes with 100% line coverage, and line coverage under 100% fails the `Test` job in `.github/workflows/ci.yaml`.
2. `bundle exec mutant run` exits 0 with 100% mutation coverage (0 alive mutations, 0 timeouts).
3. `bundle exec rubocop` passes with no offenses.
4. `.github/workflows/ci.yaml` runs `bundle exec mutant run` once in the `Test` job (not in `test-ruby-3-3` or `test-jekyll-4-4-0`) with an adequate timeout.
