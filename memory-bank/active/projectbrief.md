# Project Brief

## User Story

As the maintainer, I want the 35 findings in the SLOBAC audit of `spec/` fixed so that each test's title, assertions, and setup show what it really protects.

The audit report is `.slobac/2026-12-31T20-35-02/audit.md` (untracked). Finding numbers below refer to it, and its prescribed remediations apply unless this brief says otherwise.

## Use-Case(s)

### Use-Case 1

A contributor reads a failing example's title and can trust it to name the broken behavior.

### Use-Case 2

A contributor breaks a behavior and the example that claims to cover it fails.

## Requirements

1. Fix all 35 findings.
2. Findings 2 and 30-35: delete the duplicate examples, and move the few unique checks where the audit says.
3. Finding 19: change `lib/jekyll-llm-sidecars/body.rb` to `config.fetch("liquid")`, and have the example expect a `KeyError` for `liquid`.
4. Finding 29: keep the example, and document the skipped render as intended behavior in `lib/jekyll-llm-sidecars/summary.rb`.
5. Findings 7 and 8: check the full identifying error phrase. Do not restructure the helper's return value.
6. Findings 18, 26, and 27: strengthen the tests to match their titles.
7. Finding 35: delete the end-to-end copy.

## Constraints

1. Library changes are limited to findings 19 and 29.
2. Leave `.slobac/` untracked.

## Acceptance Criteria

1. Every finding is resolved as described above.
2. `ENFORCE_COVERAGE=1 bundle exec rspec`, `bundle exec rubocop`, and `bundle exec mutant run` all pass, with no surviving mutants and no new Mutant ignores.

## Rework

Operator feedback after reflection, 2026-12-31:

1. Correct `README.md`'s "Excluding Pages" list. It says patterns are compared with "the full source path on disk", which is true for posts and collection documents but not for pages. Commit it separately as `fix(docs)`.
2. Add an example for a registered scope builder that returns a bare `nil`.
3. Do not re-run the SLOBAC audit.

Acceptance: the README matches what the plugin does, the new example fails if bare `nil` support breaks, and the full test, RuboCop, and Mutant checks still pass.
