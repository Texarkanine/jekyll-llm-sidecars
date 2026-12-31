# Project Brief

## User Story

As a maintainer of `jekyll-llm-sidecars`, I want the README demo verification and sibling-plugin isolation checks in `spec/readme_spec.rb` to catch truncated HTML `<link>` tags and real sibling-plugin constant leaks so regressions cannot pass silently.

## Requirements

1. Keep `README.md` and `lib/` unchanged. Do not require the `<link>` tag to be a complete line in the built HTML.
2. Change `demo-output-contains` in `spec/readme_spec.rb` so the needle must appear as a complete tag: it may sit inside a longer line, but a truncated tag missing the final `>` must fail. A boundary check such as matching the escaped needle only when the following character is not a continuation of the tag is enough.
3. Add a regression example in `spec/readme_spec.rb` verifying that a truncated `<link>` tag fails and names both the README block marker and target file path.
4. Update the sibling-plugin isolation example in `spec/readme_spec.rb` to assert after the child build that `Jekyll::JekyllSitemap`, `JekyllFeed::Generator`, and `JekyllRedirectFrom::Generator` are undefined in the parent process (replacing `defined?(Jekyll::Sitemap)`).

## Constraints

1. Work strictly in `/home/mobaxterm/worktrees/Texarkanine/jekyll-llm-sidecars/jekyll-llm-sidecars-feat/issue-27` on branch `feat/issue-27`.
2. Do not modify `README.md` or `lib/`.
3. Do not open a pull request during `/niko`.
4. Maintain 100% RSpec line coverage (`ENFORCE_COVERAGE=1 bundle exec rspec`), 0 RuboCop offenses (`bundle exec rubocop`), and 100% Mutant kills (`bundle exec mutant run`).

## Acceptance Criteria

1. `demo-output-contains` passes on `README.md` against the built demo site, while failing on a truncated `<link>` tag missing its closing `>` and naming the block marker and target file.
2. Sibling-plugin isolation checks `defined?(Jekyll::JekyllSitemap)`, `defined?(JekyllFeed::Generator)`, and `defined?(JekyllRedirectFrom::Generator)` are all `nil` in the parent process after the child build.
3. All test, lint, coverage, and mutation suites pass.
