# Project Brief

* Task ID: various-issues

## User Story

As the maintainer of jekyll-llm-sidecars, I want the approved GitHub issues in this wave implemented as independent non-draft pull requests, so that published output, supported versions, and CI gates match the tickets.

## Use-Case(s)

### Wave 1 issues

Workers implement [#28](https://github.com/Texarkanine/jekyll-llm-sidecars/issues/28), [#24](https://github.com/Texarkanine/jekyll-llm-sidecars/issues/24), [#23](https://github.com/Texarkanine/jekyll-llm-sidecars/issues/23), and [#20](https://github.com/Texarkanine/jekyll-llm-sidecars/issues/20) from `main`. Each ticket body is the approved task definition.

### Wave 2 issue

After [#28](https://github.com/Texarkanine/jekyll-llm-sidecars/issues/28), [#24](https://github.com/Texarkanine/jekyll-llm-sidecars/issues/24), and [#23](https://github.com/Texarkanine/jekyll-llm-sidecars/issues/23) merge into `main`, a worker implements [#19](https://github.com/Texarkanine/jekyll-llm-sidecars/issues/19). The issue body, including **Current constraints for the implementer**, is the approved task definition. The 2026-12-19 Mutant snapshot in the issue comment is historical. Launch that worker on Gemini Neon.

## Requirements

1. Each milestone uses its GitHub issue as the approved intent, including acceptance criteria.
2. Each completed milestone opens a non-draft pull request against `main`.
3. [#19](https://github.com/Texarkanine/jekyll-llm-sidecars/issues/19) starts only after [#28](https://github.com/Texarkanine/jekyll-llm-sidecars/issues/28), [#24](https://github.com/Texarkanine/jekyll-llm-sidecars/issues/24), and [#23](https://github.com/Texarkanine/jekyll-llm-sidecars/issues/23) are merged into `main`.
4. [#22](https://github.com/Texarkanine/jekyll-llm-sidecars/issues/22) is out of this wave. Vuap12 claimed it.

## Constraints

1. Base branch is `main`.
2. DoD workflow is `.cursor/skills/shared/nk-operator/references/dod/basic-workflow.md`.
3. Slot mappings: LocalReview `none`; LocalReviewJudge `operator`; OpenPR `/gh-open-pr` (`non-draft`); Landing `none`.
4. Coordinator checkout is `/home/mobaxterm/worktrees/Texarkanine/jekyll-llm-sidecars/jekyll-llm-sidecars-various-issues` on `chore/wave-various-issues`.
5. Workers work only in their assigned worktrees and never edit the coordinator checkout.
6. Landing is `none`: pull requests stay open for the Director to merge.

## Acceptance Criteria

1. Wave 1 pull requests exist for #28, #24, #23, and #20, or a milestone is closed as `CLOSE_CANDIDATE` / held as `DEFERRED` with evidence.
2. After the required merges, #19 has a non-draft pull request, or a recorded disposition.
3. Each merged change satisfies that issue's acceptance criteria.
4. #22 is not implemented by this wave.
