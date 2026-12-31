# Active Context

## Current Task: issue-26-standardize-names
**Phase:** BUILD - COMPLETE (QA rework addressed)

## What Was Done
- Resolved both QA blocking findings and advisory:
  - Renamed remaining `index` / `corpus` / `corpora` references across `spec/generator_spec.rb`, `spec/readme_spec.rb`, and `spec/hooks_spec.rb` to `llms_txt` / `llms-full.txt`.
  - Updated `jekyll-llm-sidecars.gemspec` `summary` and `description` to use `llms.txt`, `llms-full.txt`, and Markdown source sidecars.
  - Aligned `CONTRIBUTING.md` naming rule to explicitly cover specs alongside config keys, methods, and symbols.
- Re-verified `ENFORCE_COVERAGE=1 bundle exec rspec` (281 examples, 0 failures, 100.00% line coverage) and `bundle exec rubocop` (30 files, 0 offenses); `lib/` is unchanged since the 100.00% Mutant run (3494/3494 kills).

## Next Step
- Commit QA fixes (`chore: saving work before qa phase`), delete stale `.qa-validation-status`, and re-run `/niko-qa`.
