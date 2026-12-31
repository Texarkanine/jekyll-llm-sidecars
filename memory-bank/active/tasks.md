# Current Task: issue-27-readme-demo-rework

**Complexity:** Level 1

## Completed Fix

- **What broke:**
  1. `verify_demo_block` in `spec/readme_spec.rb` checked `actual.include?(needle)` for `demo-output-contains`, allowing a truncated `<link>` tag missing its trailing `>` to pass as a substring of `..."></head>`.
  2. The sibling-plugin isolation example checked `defined?(Jekyll::Sitemap)` instead of `Jekyll::JekyllSitemap`, `JekyllFeed::Generator`, and `JekyllRedirectFrom::Generator`, so it could not detect a parent-process leak.
- **What changed:**
  - Updated `verify_demo_block` in `spec/readme_spec.rb` for `demo-output-contains` to require a non-empty needle, complete `<...>` closure when starting with `<`, and boundary delimiters `(?:\A|[\s>])...(?=\s|<|\z)`.
  - Added regression example `"rejects a truncated demo-output-contains tag and names the block and file"` (verified RED before fix, GREEN after fix).
  - Updated sibling-plugin isolation example in `spec/readme_spec.rb` to assert `defined?(Jekyll::JekyllSitemap)`, `defined?(JekyllFeed::Generator)`, and `defined?(JekyllRedirectFrom::Generator)` are all `nil`.
- **Files affected:**
  - `spec/readme_spec.rb` (`README.md` and `lib/` left untouched).
- **Verification:**
  - `ENFORCE_COVERAGE=1 bundle exec rspec`: 246 examples, 0 failures, 100.00% line coverage (437/437).
  - `bundle exec rubocop`: 30 files inspected, 0 offenses.
  - `bundle exec mutant run`: 3202/3202 kills, 0 alive, 100.00% coverage.

## QA Result: PASS

- The tag-boundary matching rejects the truncated `<link>` regression while the documented inline tag still passes.
- The sibling-plugin example now checks all three actual plugin constants in the parent process.
- Independent verification passed: RSpec (246 examples, 100.00% coverage), RuboCop (0 offenses), and Mutant (3202 kills, 0 alive).
