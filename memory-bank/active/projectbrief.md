# Project Brief

## Task

Make the gemspec support claims and CI agree for issue [#28](https://github.com/Texarkanine/jekyll-llm-sidecars/issues/28): CI does not test the oldest Ruby and Jekyll the gemspec allows.

The operator approved the issue text as intent.

## User Story

As a site author on the oldest Ruby or Jekyll this gem says it supports, I want that combination tested, so that "supported" means someone ran it.

## Current State

- The gemspec allows `required_ruby_version >= 3.3.0` and `jekyll >= 4.0, < 5.0`. The README says "Ruby 3.3 or later" and "Jekyll 4".
- The `Test` job in `.github/workflows/ci.yaml` runs one combination: the Ruby in `.ruby-version` (3.4.11) with the Jekyll in `Gemfile.lock` (4.4.1).
- Nothing shows the gem works on Ruby 3.3, or on any Jekyll before 4.4.1.

## Acceptance Criteria

- The gemspec and CI agree. Either CI also runs the suite on the lowest Ruby and the lowest Jekyll the gemspec allows, or the gemspec minimums are raised to the lowest versions CI runs.
- If CI varies the Jekyll version, the main job still uses `Gemfile.lock` as it is. For example, the extra job selects its Jekyll with an environment variable read in the `Gemfile`.
- README "Requirements" and the `CONTRIBUTING.md` prerequisites match the gemspec.

## How a Pull Request Shows It Works

A green CI run for each combination, or the gemspec diff that raises a minimum, with the reason it was raised.

## User-Visible Change

Either nothing, because the minimums are confirmed, or the minimum versions rise. A raised minimum is user-visible: Bundler will refuse the older version. It needs a `fix` or `feat` commit so it reaches `CHANGELOG.md`.

## Constraints

- Issue #19 adds Mutant to the same job. Run Mutant once, on the main combination, not in every matrix cell.
- Sibling Jekyll plugins have the same gap. They are out of scope.
