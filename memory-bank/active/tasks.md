# Task: README Demo Site and Output Contract Verification

* Task ID: issue-27-readme-demo
* Complexity: Level 2
* Type: Simple Enhancement

Add a 6-file demo site in `spec/fixtures/demo-site/`, add an RSpec suite (`spec/readme_spec.rb`) that builds the demo site once to verify every marked block in `README.md` and builds it in an isolated child process with `jekyll-sitemap`, `jekyll-feed`, and `jekyll-redirect-from` loaded, document the manual demo build and README check in `CONTRIBUTING.md`, and rewrite `README.md` per [issue #27](https://github.com/Texarkanine/jekyll-llm-sidecars/issues/27).

## Test Plan (TDD)

### Behaviors to Verify

- **README source blocks match fixtures**: `<!-- demo-source: <path> -->` followed by a fenced block in `README.md` → matches `spec/fixtures/demo-site/<path>` byte-for-byte.
- **README output blocks match built files**: `<!-- demo-output: <path> -->` followed by a fenced block in `README.md` → matches `<dest>/<path>` from a single clean demo-site build byte-for-byte.
- **README contains blocks match built file content**: `<!-- demo-output-contains: <path> -->` followed by a fenced block in `README.md` → `<dest>/<path>` contains the block line.
- **Mismatch failure naming**: editing any character in a marked README block → fails with a message naming both the README block marker and the target file path.
- **Missed/malformed marker detection**: `README.md` with zero demo markers, an unknown `<!-- demo-*: ... -->` marker, or a `<!-- demo-... -->` marker not immediately followed by a fenced code block → fails explicitly rather than silently skipping.
- **Fixture directory stays clean**: building the demo site in RSpec from a temporary copy with `disable_disk_cache: true` → writes no `.jekyll-cache/` or `_site/` into `spec/fixtures/demo-site/`.
- **Sibling plugin compatibility in isolation**: building the demo site in a fresh child Ruby process with `jekyll-sitemap`, `jekyll-feed`, and `jekyll-redirect-from` required → build exits 0, `sitemap.xml`, `feed.xml`, `llms.txt`, `llms-full.txt`, `meta/2024/05/01/hello-world.md`, `meta/2024/06/01/second.md`, and `about.md` exist in destination, `site.static_files` holds only `Jekyll::StaticFile` instances, and the parent RSpec process's `Jekyll::Generator` list remains unpolluted.

### Test Infrastructure

- Framework: RSpec (`bundle exec rspec`, `ENFORCE_COVERAGE=1 bundle exec rspec`), RuboCop (`bundle exec rubocop`), Mutant (`bundle exec mutant run`)
- Test location: `spec/`
- Conventions: `frozen_string_literal: true`, `require "spec_helper"`, `RSpec.describe JekyllLlmSidecars do`, double-quoted strings, max 20 lines/example and max 8 expectations/example (or helper methods in `spec/readme_spec.rb`), child process isolation modeled on `spec/version_spec.rb`
- New test files: `spec/readme_spec.rb`

## Implementation Plan

### 1. Demo site fixture, dev dependencies, and README/plugin specs — executable

- Files: `spec/readme_spec.rb`, `jekyll-llm-sidecars.gemspec`, `Gemfile.lock`, `spec/fixtures/demo-site/_config.yml`, `spec/fixtures/demo-site/_layouts/default.html`, `spec/fixtures/demo-site/_posts/2024-05-01-hello-world.md`, `spec/fixtures/demo-site/_posts/2024-06-01-second.md`, `spec/fixtures/demo-site/about.md`, `spec/fixtures/demo-site/contact.html`

1. Stub tests: Create `spec/readme_spec.rb` with `RSpec.describe JekyllLlmSidecars` and empty example stubs for README demo-block verification and isolated sibling-plugin build verification.
2. Stub interface: No `lib/` interface changes; define empty helper method signatures inside `spec/readme_spec.rb` (`parse_readme_blocks`, `build_demo_site`, `verify_demo_block`) with concise comments.
3. Write tests and run red: Implement `spec/readme_spec.rb` (checking every `<!-- demo-... -->` comment in `README.md`, building a temporary copy of `spec/fixtures/demo-site` once with `disable_disk_cache: true`, comparing `demo-source`, `demo-output`, and `demo-output-contains` blocks with failure messages naming the block and file, and running the isolated child Ruby process with `jekyll-sitemap`, `jekyll-feed`, and `jekyll-redirect-from` loaded). Run `bundle exec rspec spec/readme_spec.rb` and observe red failures.
4. Write code and run green (part 1 — fixture & dependencies): Add development dependencies `jekyll-sitemap` (`~> 1.4`), `jekyll-feed` (`~> 0.18`), and `jekyll-redirect-from` (`~> 0.17`) to `jekyll-llm-sidecars.gemspec`, run `bundle install` to update `Gemfile.lock`, and create the exact 6 files under `spec/fixtures/demo-site/`. Run `bundle exec rspec spec/readme_spec.rb` and verify the sibling-plugin example passes green while only the README-block example awaits Unit 2.

### 2. Rewrite `README.md` — prose/policy

- Files: `README.md`
- No tests: prose/policy artifact (verified by Unit 1's `spec/readme_spec.rb`)

1. Run the demo-site build into a temporary directory and capture the exact contents of `llms.txt`, `meta/2024/05/01/hello-world.md`, the `<link rel="alternate" ...>` tag from `meta/2024/05/01/hello-world.html`, and `llms-full.txt`.
2. Rewrite `README.md` following the exact Part 2 target outline, Title Case headings, `### Example` order, `## Configuration` intro/YAML/table, `## Output Details` bullets/paragraphs, and deletions specified in issue #27, placing `<!-- demo-source: ... -->`, `<!-- demo-output: ... -->`, and `<!-- demo-output-contains: ... -->` directly above each checked block, leaving `## Why?`, `## Requirements`, `## Installation`, `## Troubleshooting`, and `## Development` unchanged, and never using the phrase "worked example".
3. Run `bundle exec rspec spec/readme_spec.rb` and confirm both examples pass green. Temporarily edit one character of a marked README block, run `bundle exec rspec spec/readme_spec.rb` to confirm the failure message names the README block and file, then restore the character and re-run green.

### 3. Document demo site build and README check in `CONTRIBUTING.md` — prose/policy

- Files: `CONTRIBUTING.md`
- No tests: prose/policy artifact

1. Add clear instructions in `CONTRIBUTING.md` under `### Running Tests` (or a nearby subsection) explaining that README examples are checked by `spec/readme_spec.rb` against `spec/fixtures/demo-site/` and showing the manual build command (`bundle exec ruby -rjekyll-llm-sidecars -S jekyll build --source spec/fixtures/demo-site --destination /tmp/demo-site --disable-disk-cache`) so contributors do not leave `.jekyll-cache/` or `_site/` in the fixture directory.

## Technology Validation

Verified in the workspace Ruby 3.4.7 / Jekyll 4.4.1 environment:
- `jekyll-sitemap` (1.4.0), `jekyll-feed` (0.18.0), and `jekyll-redirect-from` (0.17.0) are compatible with `jekyll >= 4.4.0, < 5.0` and Ruby 3.3+, and load cleanly together with `jekyll-llm-sidecars`.
- Building a demo site with those three plugins produces `sitemap.xml`, `feed.xml`, `redirects.json`, `robots.txt`, and all `jekyll-llm-sidecars` files with `site.static_files` empty (only `Jekyll::StaticFile` objects).
- Setting `"disable_disk_cache" => true` (or `--disable-disk-cache` on CLI) prevents Jekyll from writing `.jekyll-cache/` into the source directory.
- Because `spec/fixtures/demo-site/_config.yml` omits a `plugins:` key and `Gemfile` does not use `:jekyll_plugins`, a manual CLI build loads the local plugin via `bundle exec ruby -rjekyll-llm-sidecars -S jekyll build --source spec/fixtures/demo-site --destination /tmp/demo-site --disable-disk-cache`.

## Dependencies

- `jekyll-sitemap ~> 1.4` (development dependency)
- `jekyll-feed ~> 0.18` (development dependency)
- `jekyll-redirect-from ~> 0.17` (development dependency)

## Challenges & Mitigations

- **Global `Jekyll::Generator` pollution**: Requiring `jekyll-sitemap`, `jekyll-feed`, or `jekyll-redirect-from` in the RSpec process registers generators globally for all subsequent builds. Mitigation: run the sibling-plugin build in a fresh child process via `Open3.capture3(Gem.ruby, ...)` inheriting the bundle setup (and respecting `JEKYLL_VERSION=4.4.0` in CI).
- **Disk cache polluting fixture**: Jekyll writes `.jekyll-cache/` into `source` unless disabled. Mitigation: copy `spec/fixtures/demo-site` to `@temp_dir` AND pass `"disable_disk_cache" => true` in the spec, and include `--disable-disk-cache` in `CONTRIBUTING.md`.
- **RuboCop `RSpec/ExampleLength` and `RSpec/MultipleExpectations`**: Keep each `it` block concise by extracting small helper methods in `spec/readme_spec.rb`.
- **Markdown hard-wrapping / styling rules**: Follow `.cursor/rules/ai-rizz/markdown-style.mdc` (no hard-wrapped prose paragraphs, Title Case headings in README).

## Pre-Mortem

- **Child process fails under `JEKYLL_VERSION=4.4.0` or `bundle exec mutant run` if `Bundler.with_unbundled_env` strips bundle gem paths**: Already mitigated by invoking `Open3.capture3(Gem.ruby, "-e", ...)` inside the active bundle environment rather than clearing `GEM_HOME`/`BUNDLER_SETUP` (unlike `version_spec.rb`, which specifically tests pre-Bundler `require`).
- **Sibling-plugin compatibility or README-marker edge case overlooked**: Adding `spec/readme_spec.rb` validation for unknown/unclosed `demo-*` markers ensures any future drift or typo in `README.md` markers fails loudly rather than silently passing.

## Status

- [x] Initialization complete
- [x] Test planning complete (TDD)
- [x] Implementation plan complete
- [x] Technology validation complete
- [x] Pre-Mortem complete
- [x] Preflight
- [x] Build
- [ ] QA

## QA Results

- **Result:** PASS
- **Finding:** The QA rework requires an immediately adjacent fence after each recognized `demo-*` marker and adds focused coverage for zero markers, unknown markers, blank-line-separated fences, missing fences, and mismatch error naming. No blocking semantic findings remain.
- **Verification:** `bundle exec rubocop` (30 files, 0 offenses), `ENFORCE_COVERAGE=1 bundle exec rspec` (245 examples, 0 failures, 100.00% line coverage), and `bundle exec mutant run` (3202/3202 kills, 100.00% coverage) pass.
- **Required action:** None. Proceed to reflection.
