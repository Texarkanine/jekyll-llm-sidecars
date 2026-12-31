# Project Brief: Issue #37 — Align CONTRIBUTING.md with Org Guidelines

## User Story

As a contributor to `jekyll-llm-sidecars`, I want `CONTRIBUTING.md` to include the organization's contribution rules — especially the conventional commit PR title requirement and release-please guidance — so that the local `CONTRIBUTING.md` does not silently override and hide the org-level `.github/CONTRIBUTING.md` rules.

## Source

- Issue: [Texarkanine/jekyll-llm-sidecars#37](https://github.com/Texarkanine/jekyll-llm-sidecars/issues/37)
- Org default: `Texarkanine/.github/.github/CONTRIBUTING.md`
- Sibling Ruby gems checked: `jekyll-mermaid-prebuild`, `jekyll-auto-thumbnails`, `jekyll-highlight-cards`, `jekyll-llms`

## Requirements

1. Restore the org-level contribution guidance in `CONTRIBUTING.md` (welcome text, `## Issues`, `## Pull requests` with the conventional commit PR title rule and release-please behavior, and `## License`), matching the established pattern in the sibling Texarkanine Jekyll gems (`jekyll-mermaid-prebuild`, `jekyll-auto-thumbnails`, `jekyll-highlight-cards`).
2. Keep all existing `jekyll-llm-sidecars` development setup, testing, mutation testing, and code quality documentation intact.
3. Verify whether any other Texarkanine Ruby gems have the same override gap and record the findings.

## Acceptance Criteria

- `CONTRIBUTING.md` includes the welcome intro, `## Issues`, `## Pull requests` (stating PR titles must follow Conventional Commits `feat`, `fix`, or `chore` and noting `release-please` release behavior), and `## License` matching `Texarkanine/.github/.github/CONTRIBUTING.md` and the aligned sibling Ruby gems.
- Existing `## Development Setup` content in `CONTRIBUTING.md` remains accurate and intact.
- Sibling Ruby gem audit findings are documented in the task record.
- Existing test and lint suites pass without regressions.
