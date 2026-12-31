# Active Context

## Current Task: issue-27-readme-demo-rework
**Phase:** QA - COMPLETE (PASS)

## What Was Done
- Followed TDD in `spec/readme_spec.rb`: added failing regression test for truncated `demo-output-contains` `<link>` tag and replaced `Jekyll::Sitemap` assertion with `Jekyll::JekyllSitemap`, `JekyllFeed::Generator`, and `JekyllRedirectFrom::Generator`.
- Updated `verify_demo_block` `demo-output-contains` matching to require non-empty complete-tag boundary matching without modifying `README.md` or `lib/`.
- Verified `ENFORCE_COVERAGE=1 bundle exec rspec` (246/246, 100.00% line coverage), `bundle exec rubocop` (0 offenses), and `bundle exec mutant run` (3202/3202 kills).

## Next Step
- Commit changes and run `/niko-qa` via verification subagent.
