---
task_id: issue-27-readme-demo
date: 2026-12-31
complexity_level: 2
---

# Reflection: README Demo Site and Output Contract Verification

## Summary

Delivered [issue #27](https://github.com/Texarkanine/jekyll-llm-sidecars/issues/27): created the 6-file demo site in `spec/fixtures/demo-site/`, added `spec/readme_spec.rb` to verify marked `README.md` blocks and isolated sibling-plugin compatibility (`jekyll-sitemap`, `jekyll-feed`, `jekyll-redirect-from`), updated `CONTRIBUTING.md`, and rewrote `README.md` around the demo outputs. All checks passed on QA rerun (245 RSpec examples, 100.00% line coverage, 0 RuboCop offenses, 3202/3202 Mutant kills).

## Requirements vs Outcome

Every requirement in issue #27 Part 1 and Part 2 (plus the author comment forbidding the phrase "worked example") was satisfied without modifying `lib/`. In addition to the base plan, Preflight's advisory to collect all block mismatches in a single test run and QA's requirement to test zero, unknown, blank-line-separated, and missing-fence markers plus mismatch message formatting were incorporated.

## Plan Accuracy

The Level 2 plan's sequence, file list, and technology validation were accurate. Probing the manual CLI build during planning caught a non-obvious gap: because `spec/fixtures/demo-site/_config.yml` omits `plugins:` and `Gemfile` does not use `:jekyll_plugins`, a plain `bundle exec jekyll build` silently skips loading `jekyll-llm-sidecars`; documenting `bundle exec ruby -rjekyll-llm-sidecars -S jekyll build ... --disable-disk-cache` in `CONTRIBUTING.md` prevented bad contributor instructions.

## Build & QA Observations

The first QA run failed because `parse_readme_blocks` allowed blank lines (`\r?\n+`) between a `<!-- demo-... -->` marker and its code fence, and lacked focused examples for malformed markers. Tightening the regex to `\r?\n` after writing a red test for blank-line separation and adding focused parser and mismatch-message examples resolved QA cleanly on the second run.

## Insights

### Technical
- `spec/fixtures/demo-site/_config.yml` intentionally omits `plugins:`, so manual CLI builds must load the local gem via `bundle exec ruby -rjekyll-llm-sidecars -S jekyll build --source spec/fixtures/demo-site --destination /tmp/demo-site --disable-disk-cache`.
- Sibling Jekyll plugins (`jekyll-sitemap`, `jekyll-feed`, `jekyll-redirect-from`) must be required only in a fresh child Ruby process inheriting the active bundle; requiring them in the parent RSpec process registers `Jekyll::Generator` subclasses globally and alters other specs.

### Process
- When writing a test for a parser or validator (not just its happy-path integration against `README.md`), include focused negative examples for each malformed input rule up front so QA does not have to bounce the build for missing edge-case coverage.

### Million-Dollar Question

Checking `README.md` examples directly via HTML comment markers (`demo-source`, `demo-output`, `demo-output-contains`) against a fixture site build is already minimal and self-enforcing: any future change to output format or configuration keys (such as issue #26) automatically flags stale README blocks without adding runtime coupling.
