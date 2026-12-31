# Tasks: Issue #37 — Align CONTRIBUTING.md with Org Guidelines

## What Broke

`CONTRIBUTING.md` in `jekyll-llm-sidecars` overrode `Texarkanine/.github/.github/CONTRIBUTING.md` without carrying over the org-level welcome, `## Issues`, `## Pull requests` (specifically the Conventional Commits PR title rule and `release-please` note), or `## License` sections.

## Why

`Texarkanine/.github/.github/CONTRIBUTING.md` and the aligned `CONTRIBUTING.md` files in sibling Ruby gems (`jekyll-mermaid-prebuild` `962b8dd`, `jekyll-auto-thumbnails` `bc814ff`, `jekyll-highlight-cards` `8b34f69`) were updated on 2026-08-26. `jekyll-llm-sidecars` was created on 2026-09-24 with only a local `## Development Setup` section, shadowing the org default. `jekyll-llms` has no local `CONTRIBUTING.md`, so it inherits the org default automatically.

## What Changed

- Updated `CONTRIBUTING.md` to match the org welcome and aligned sibling Ruby gems:
  - Replaced `# Contributing to jekyll-llm-sidecars` with `# Contributing` plus the welcome line.
  - Added `## Issues` and `## Pull requests` (including the Conventional Commits PR title rule `feat`, `fix`, or `chore` and `release-please` release behavior).
  - Kept the existing `## Development Setup` section unchanged.
  - Appended the org `## License` contribution terms.
- No tests added because `CONTRIBUTING.md` is user-facing prose/policy (out of TDD scope per `always-tdd.mdc`; asserting on prose would be a change-detector).
- Ran `ENFORCE_COVERAGE=1 bundle exec rspec` (213 examples, 0 failures, 100% coverage) and `bundle exec rubocop` (29 files, 0 offenses).

## Files Affected

- `CONTRIBUTING.md`

## QA Results

**PASS** (2026-12-30). No blocking findings.

- All acceptance criteria are met, and `## Development Setup` is unchanged.
- The added sections match the three aligned sibling gems, and the release-please and issue-template wording is accurate for this repository.
- Re-ran `ENFORCE_COVERAGE=1 bundle exec rspec` (213 examples, 0 failures, 100% coverage) and `bundle exec rubocop` (0 offenses).
- Advisory: the repository's first commit is dated 2026-09-23 UTC, not 2026-09-24 as stated under "Why". The conclusion is unaffected.
