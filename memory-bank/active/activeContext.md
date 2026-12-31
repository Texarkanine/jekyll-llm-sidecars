# Active Context

## Current Task

Issue #37: Restore org-level contribution rules (including conventional commit PR title guidance) in `CONTRIBUTING.md`.

**Phase:** QA - COMPLETE (PASS)

## What Was Done

- Aligned `CONTRIBUTING.md` with `Texarkanine/.github/.github/CONTRIBUTING.md` and sibling Texarkanine Jekyll gems (`jekyll-mermaid-prebuild`, `jekyll-auto-thumbnails`, `jekyll-highlight-cards`), restoring the welcome text, `## Issues`, `## Pull requests` (with Conventional Commits PR title and `release-please` guidance), and `## License` while preserving all existing `## Development Setup` content.
- Verified no regressions with `ENFORCE_COVERAGE=1 bundle exec rspec` (213 examples, 0 failures, 430/430 lines 100% coverage) and `bundle exec rubocop` (29 files, 0 offenses).

## Next Step

Transition to Level 1 QA phase (commit checkpoint and spawn QA subagent).
