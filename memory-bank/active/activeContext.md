# Active Context

## Current Task: readme-demo-site-check
**Phase:** QA - COMPLETE (FAIL)

## What Was Done
- Added `jekyll-feed` (`~> 0.18`), `jekyll-redirect-from` (`~> 0.17`), and `jekyll-sitemap` (`~> 1.4`) as development dependencies in `jekyll-llm-sidecars.gemspec` and updated `Gemfile.lock`.
- Created the 6-file demo site in `spec/fixtures/demo-site/` (`_config.yml`, `_layouts/default.html`, `_posts/2024-05-01-hello-world.md`, `_posts/2024-06-01-second.md`, `about.md`, `contact.html`).
- Created `spec/readme_spec.rb` verifying all marked blocks (`demo-source`, `demo-output`, `demo-output-contains`) in `README.md` against a single clean demo-site build (collecting all mismatch errors with block marker and file path), checking malformed/unclosed markers, and running an isolated child-process build with `jekyll-sitemap`, `jekyll-feed`, and `jekyll-redirect-from` loaded.
- Rewrote `README.md` strictly per issue #27 Part 2 from actual demo-site build output.
- Updated `CONTRIBUTING.md` to document the suite's README check and the manual demo-site build command (`--disable-disk-cache`).
- Verified `bundle exec rubocop` (30 files, 0 offenses), `ENFORCE_COVERAGE=1 bundle exec rspec` (240 examples, 0 failures, 437/437 lines, 100.00% coverage), and `bundle exec mutant run` (3202/3202 kills, 100.00% coverage).

## Next Step
- Rerun Build: require README demo-marker fences to be immediately adjacent and add focused malformed-marker examples, then rerun QA.
