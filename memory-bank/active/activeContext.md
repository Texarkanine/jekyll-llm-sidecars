# Active Context

## Current Task: issue-26-standardize-names
**Phase:** QA - COMPLETE (FAIL)

## What Was Done
- Implemented all 9 planned units in bottom-up TDD order across `lib/` (`configuration.rb`, `entry.rb`, `summary.rb`, `preamble.rb`, `body.rb`, `census.rb`, `scope.rb`, `scope_builder.rb`, `manifest.rb`, `generator.rb`), `spec/` (`configuration_spec.rb`, `entry_spec.rb`, `summary_spec.rb`, `preamble_spec.rb`, `census_spec.rb`, `scope_spec.rb`, `manifest_spec.rb`, `generator_spec.rb`, `hooks_spec.rb`, `readme_spec.rb`, `spec/fixtures/demo-site/_config.yml`), and docs (`README.md`, `CONTRIBUTING.md`, `memory-bank/systemPatterns.md`, `memory-bank/productContext.md`).
- Incorporated all Preflight advisories: split `include_paths` fixtures into `include_pages: false` + `included_collections` where standalone pages were omitted, pinned exact warning strings for Mutant, and added a full `process_site` hard-break upgrade example in `spec/generator_spec.rb`.
- Refactored `Configuration#warn_invalid_values` to iterate `@block.each` with `#warn_invalid_value`, used `instance_of?(TrueClass) || instance_of?(FalseClass)` in `Configuration#boolean?` and `Census#opted_out?`, and added `next`-vs-`break` coverage in `spec/census_spec.rb` to reach 100% Mutant coverage.
- Verification results: `ENFORCE_COVERAGE=1 bundle exec rspec` passed (281 examples, 0 failures, 462/462 lines = 100.00%); `bundle exec rubocop` passed (30 files, 0 offenses); `bundle exec mutant run` passed (96 subjects, 3494/3494 kills = 100.00%, 0 alive, 0 timeouts).

## Next Step
- Commit breaking implementation (`feat!:`) and phase checkpoint, then roll a fresh verification model and spawn QA subagent to run `/niko-qa`.
