# Project Brief

Canonical specification: [GitHub issue #27](https://github.com/Texarkanine/jekyll-llm-sidecars/issues/27) (including its author comment: never use the phrase "worked example").

## User Story

- As a new user, I want to see what the plugin writes for a real post before I read any rules, so that I understand it at a glance and read rules only for edge cases.
- As a maintainer, I want every README example checked against a real build, so that the README, which is this gem's output contract, cannot drift from the code.

## Requirements

### Part 1: Demo Site and README Check

1. Create a demo site in `spec/fixtures/demo-site/` containing exactly these six files:
   - `_config.yml` (`title: Example Blog`, `description: Notes on things.`, `url: https://example.com`, `llm_sidecars: { create_llms_full: true }`)
   - `_layouts/default.html`
   - `_posts/2024-05-01-hello-world.md`
   - `_posts/2024-06-01-second.md` (intentionally no title and no description)
   - `about.md`
   - `contact.html`
2. Add a spec that builds the demo site once (from a temporary copy or with `disable_disk_cache: true` so `.jekyll-cache/` is never written into `spec/fixtures/demo-site/`) and compares each marked README block with the file it names:
   - Source-file blocks (`<!-- demo-source: <path> -->`) match the fixture file.
   - Output blocks (`<!-- demo-output: <path> -->`) match the built file.
   - Contains blocks (`<!-- demo-output-contains: <path> -->`) match a line contained in the built file (used for the `<link>` tag).
   - Failing comparison reports a failure message naming both the README block and the file.
   - Unmarked/missed blocks are flagged if applicable (spec checks all marked blocks cleanly and ensures none are missed/broken).
3. Add a second example that builds the same demo site in an isolated child process (as `spec/version_spec.rb` does, so other specs are unaffected by global `Jekyll::Generator` subclasses) with `jekyll-sitemap`, `jekyll-feed`, and `jekyll-redirect-from` loaded, asserting:
   - the build finishes;
   - `sitemap.xml` and `feed.xml` exist;
   - this plugin's files exist;
   - `site.static_files` holds only Jekyll static files.
4. Add `jekyll-sitemap`, `jekyll-feed`, and `jekyll-redirect-from` as development dependencies in `jekyll-llm-sidecars.gemspec` (and update `Gemfile.lock`), keeping them unloaded during the README comparison build.
5. Update `CONTRIBUTING.md` to explain how to build the demo site by hand, and that README examples are checked by the suite.

### Part 2: README Rewrite

1. Lead `## Usage` with `### Example` populated strictly from the demo build (never hand-written), using HTML comments above each checked block, and preserving `### Leaving a Page Out` unchanged.
2. Follow the exact target outline, Title Case headings, exact `## Configuration` intro, sample YAML, and 7-row table (`create_llms_txt`, `create_markdown`, `create_llms_full`, `include_categories`, `include_collections`, `include_paths`, `exclude_paths`), exact `## Output Details` facts (`### llms.txt`, `### Sidecars`, `### llms-full.txt`), and deletions specified in issue #27.
3. Do not modify `## Why?`, `## Requirements`, `## Installation`, `## Troubleshooting`, or `## Development` except to fix anchors.
4. Delete `## Features` entirely, move `### Category and Collection Files` under `## Configuration`, and do not add sections, features, or explanations beyond issue #27.

## Constraints

1. No changes to the gem's runtime behavior (`lib/` stays untouched).
2. Never use the phrase "worked example" anywhere (issue #27 comment).
3. Keep 100% SimpleCov line coverage (`ENFORCE_COVERAGE=1 bundle exec rspec`), 0 RuboCop offenses (`bundle exec rubocop`), and 100% Mutant coverage (`bundle exec mutant run`).
4. Do not leave `.jekyll-cache/` or `_site/` artifacts in `spec/fixtures/demo-site/`.
5. Do not open a pull request during `/niko`.

## Acceptance Criteria

1. `spec/fixtures/demo-site/` exists with the exact 6 specified files.
2. The README check spec passes, and editing one character of a marked README block makes it fail with a message naming the block and file.
3. The sibling-plugin compatibility example passes in an isolated child process with `jekyll-sitemap`, `jekyll-feed`, and `jekyll-redirect-from` loaded.
4. `CONTRIBUTING.md` documents building the demo site by hand and that README examples are checked by the suite.
5. `README.md` matches the exact Part 2 specification and renders cleanly.
6. All verification checks (`ENFORCE_COVERAGE=1 bundle exec rspec`, `bundle exec rubocop`, `bundle exec mutant run`) pass.
