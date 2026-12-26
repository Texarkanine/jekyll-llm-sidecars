# Project Brief

## User Story

As a maintainer of [PR #33](https://github.com/Texarkanine/jekyll-llm-sidecars/pull/33), I want the surviving review findings fixed on `fix/issue-28` so that issue [#28](https://github.com/Texarkanine/jekyll-llm-sidecars/issues/28) can merge with green CI.

## Use-Case(s)

### Use-Case 1

Pull-request CI runs `Test Jekyll 4.4.0`. The job asserts that Bundler installed Jekyll 4.4.0, then runs `bundle exec rspec`.

### Use-Case 2

The branch includes the merged work from PRs #31 and #32 so the PR can land on current `main`.

## Requirements

1. Keep the full `Assert Jekyll version` command in `.github/workflows/ci.yaml` so YAML does not treat ` #{expected}` or ` #{Jekyll::VERSION}` as a comment.
2. `Test Jekyll 4.4.0` must assert `Jekyll::VERSION` and then run `bundle exec rspec`.
3. Both surviving findings in `.scratch/pr-33-judge.md` are `fix in this PR`: the Cursor inline on the unquoted `run:` scalar, and the failing `Test Jekyll 4.4.0` check.
4. CI must be green.
5. Rebase onto `origin/main` if this branch is behind after PRs #31 and #32 merged.

## Constraints

1. Work only on `fix/issue-28` in `/home/mobaxterm/worktrees/Texarkanine/jekyll-llm-sidecars/issue-28`.
2. Do not drop or shorten the version-assert command.
3. Quote the scalar or use a `|` block; either keeps the Ruby interpolation.

## Acceptance Criteria

1. The parsed `Assert Jekyll version` `run` value is the full Ruby command, including `#{expected}` and `#{Jekyll::VERSION}`.
2. GitHub Actions `Test Jekyll 4.4.0` asserts the installed Jekyll version and runs the suite.
3. Required PR checks are green.
4. The branch is rebased onto current `origin/main` when it is behind.
