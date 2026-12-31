# Project Brief

## Task

Issue #29: Housekeeping: tighten RuboCop metrics, remove a CHANGELOG leftover, move a doc comment.

Source: https://github.com/Texarkanine/jekyll-llm-sidecars/issues/29

The operator approved the issue description as intent.

## User Story

As a maintainer, I want lint limits that catch growth, and files free of leftovers, so that small problems show up when they are introduced.

## Acceptance Criteria

- `.rubocop.yml`: remove the `lib/**/hooks.rb` excludes from `Metrics/AbcSize`, `Metrics/BlockLength`, `Metrics/MethodLength`, `Metrics/CyclomaticComplexity`, and `Metrics/PerceivedComplexity`. `hooks.rb` is 82 lines and passes without them. (On current `main`, `hooks.rb` is 66 lines; the exclude removal still applies.)
- `.rubocop.yml`: lower each `Metrics/*` `Max` to RuboCop's default. Where code exceeds the default, set it to the current worst case instead, and note why in a comment. Today `Metrics/AbcSize` is 100 and RuboCop's defaults flag 12 places, for example `ScopeBuilder#collection_scopes` at 17 lines against a limit of 10. Raising a limit later then shows up as a decision in a diff.
- `CHANGELOG.md`: delete the stray `## Changelog` line at the bottom. release-please only adds entries at the top.
- `lib/jekyll-llm-sidecars/generator.rb`: the `@param site` and `@return` tags sit above `priority :lowest`. Move them to `def generate`.
- `bundle exec rubocop` and `bundle exec rspec` stay green.

## How a Pull Request Shows It Works

RuboCop output before and after, and the green suite.

## What Changes for a User

Nothing.

## Notes

- Do this after #23 and #26. They reshape the code these limits measure. Both issues are closed and merged on `main`.
- Two tidy-ups from the same review are tracked elsewhere: `Preamble` reusing `entry.summary` is in #25, and the `BuildState` doc comment is in #23.

## Constraints

- Do not open a pull request during `/niko`.
- Work on branch `chore/issue-29`.
- Nothing user-facing changes.
