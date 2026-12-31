---
task_id: issue-27-readme-demo
complexity_level: 2
date: 2026-12-31
status: completed
---

# TASK ARCHIVE: README Demo Site and Output Contract Verification

## SUMMARY

Delivered [GitHub issue #27](https://github.com/Texarkanine/jekyll-llm-sidecars/issues/27): created a 6-file Jekyll demo site in `spec/fixtures/demo-site/`, added `spec/readme_spec.rb` to verify every marked example block in `README.md` against a real demo build and verify compatibility with `jekyll-sitemap`, `jekyll-feed`, and `jekyll-redirect-from` in an isolated child Ruby process, documented the manual demo build and README check in `CONTRIBUTING.md`, and rewrote `README.md` around the demo build outputs without changing any runtime code under `lib/`. QA passed on the second run with 245 RSpec examples, 100.00% line coverage, 0 RuboCop offenses, and 3202/3202 Mutant kills.

## REQUIREMENTS

- **Demo site fixture (`spec/fixtures/demo-site/`)**: Create a 6-file demo site consisting of `_config.yml` (`title: Example Blog`, `description: Notes on things.`, `url: https://example.com`, `llm_sidecars: { create_llms_full: true }`), `_layouts/default.html`, `_posts/2024-05-01-hello-world.md`, `_posts/2024-06-01-second.md` (intentionally lacking `title` and `description`), `about.md`, and `contact.html`.
- **README contract spec (`spec/readme_spec.rb`)**: Build the demo site once from a temporary copy with `disable_disk_cache: true` (leaving `spec/fixtures/demo-site/` free of `.jekyll-cache/` or `_site/`) and verify every marked block (`<!-- demo-source: <path> -->`, `<!-- demo-output: <path> -->`, and `<!-- demo-output-contains: <path> -->`), reporting both the README block marker and target file path on mismatch and failing explicitly on zero, unknown, non-adjacent, or missing-fence markers.
- **Sibling plugin compatibility spec**: Build the demo site in an isolated child Ruby process with `jekyll-sitemap`, `jekyll-feed`, and `jekyll-redirect-from` required, asserting the build succeeds, `sitemap.xml`, `feed.xml`, `llms.txt`, `llms-full.txt`, `meta/2024/05/01/hello-world.md`, `meta/2024/06/01/second.md`, and `about.md` exist, `site.static_files` holds only `Jekyll::StaticFile` instances, and the parent RSpec process's `Jekyll::Generator` list stays unpolluted.
- **Development dependencies and contributor docs**: Add `jekyll-sitemap` (`~> 1.4`), `jekyll-feed` (`~> 0.18`), and `jekyll-redirect-from` (`~> 0.17`) as development dependencies in `jekyll-llm-sidecars.gemspec` (and update `Gemfile.lock`), keeping them unloaded during the README comparison build, and document the README check and manual demo build command in `CONTRIBUTING.md`.
- **README rewrite (`README.md`)**: Lead `## Usage` with `### Example` populated strictly from the demo build and marked with HTML comments directly above each checked block, preserve `### Leaving a Page Out`, follow issue #27's exact Title Case headings, `## Configuration` intro/YAML/7-row table, `## Output Details` subsections (`### llms.txt`, `### Sidecars`, `### llms-full.txt`), remove `## Features`, move `### Category and Collection Files` under `## Configuration`, preserve `## Why?`, `## Requirements`, `## Installation`, `## Troubleshooting`, and `## Development` (except anchor fixes), and never use the phrase forbidden by the issue #27 author comment.
- **Quality gates**: Leave `lib/` untouched and pass `ENFORCE_COVERAGE=1 bundle exec rspec`, `bundle exec rubocop`, and `bundle exec mutant run`.

## IMPLEMENTATION

- **Demo site fixture (`spec/fixtures/demo-site/`)**: Created the six required source files (`_config.yml`, `_layouts/default.html`, `_posts/2024-05-01-hello-world.md`, `_posts/2024-06-01-second.md`, `about.md`, and `contact.html`) with `_config.yml` omitting `plugins:` so the README verification build runs without sibling plugins loaded.
- **README and sibling-plugin spec (`spec/readme_spec.rb`)**: Followed TDD (stubbed helpers and examples, implemented RED specs, then fulfilled them). Implemented `parse_readme_blocks`, `build_demo_site`, and `verify_demo_block` using frozen hashes rather than test-scope constants to satisfy `RSpec/LeakyConstantDeclaration`, copying the fixture to a temp directory with `"disable_disk_cache" => true`, collecting every block mismatch before failing (`expect(errors).to be_empty, -> { errors.join("\n\n") }`), and isolating the sibling-plugin build in `Open3.capture3(Gem.ruby, ...)` inside the active bundle environment (so `JEKYLL_VERSION=4.4.0` in CI still works). During QA rework, tightened the marker regex from `\r?\n+` to `\r?\n` so fences must follow markers immediately on the next line, and added focused negative examples for zero markers, unknown markers, blank-line-separated fences, missing fences, and mismatch error naming.
- **Dependencies (`jekyll-llm-sidecars.gemspec`, `Gemfile.lock`)**: Added `jekyll-sitemap ~> 1.4`, `jekyll-feed ~> 0.18`, and `jekyll-redirect-from ~> 0.17` as development dependencies and updated `Gemfile.lock`.
- **Documentation (`README.md`, `CONTRIBUTING.md`)**: Rewrote `README.md` from captured demo-site build outputs with immediately adjacent `demo-source`, `demo-output`, and `demo-output-contains` markers, and updated `CONTRIBUTING.md` under `### Running Tests` with the README contract check explanation and `bundle exec ruby -rjekyll-llm-sidecars -S jekyll build --source spec/fixtures/demo-site --destination /tmp/demo-site --disable-disk-cache` so contributors load the local plugin without polluting `spec/fixtures/demo-site/`.
- **Persistent memory (`memory-bank/techContext.md`, `.summem/`)**: Updated `memory-bank/techContext.md` and recorded a SumMem root note covering `spec/readme_spec.rb` and manual demo builds.

Preflight passed with advisory (`PASS WITH ADVISORY`), suggesting collecting all block mismatches in one run; this was incorporated during Build.

## TESTING

- **QA Run 1 (FAIL)**: Automated checks passed (`bundle exec rspec spec/readme_spec.rb`, `ENFORCE_COVERAGE=1 bundle exec rspec` with 240 examples, `bundle exec rubocop`, `bundle exec mutant run` with 3202/3202 kills), but QA flagged that `parse_readme_blocks` allowed blank lines (`\r?\n+`) between a `demo-*` marker and its code fence and lacked focused negative examples for malformed markers.
- **QA Rework & QA Run 2 (PASS)**: Added RED tests for blank-line-separated fences plus zero, unknown, missing-fence, and mismatch-naming cases, tightened `parse_readme_blocks` to `\r?\n`, confirmed the six tracked fixture files contain no `.jekyll-cache/` or `_site/` artifacts, and verified all gates green: `bundle exec rubocop` (30 files, 0 offenses), `ENFORCE_COVERAGE=1 bundle exec rspec` (245 examples, 0 failures, 100.00% line coverage), and `bundle exec mutant run` (3202/3202 kills, 100.00% coverage).
- **Manual mutation check during Build**: Temporarily edited one character in a marked README block and confirmed `spec/readme_spec.rb` failed naming both the README marker and target file path before restoring it.

## LESSONS LEARNED

- **Manual CLI builds against minimal fixtures need `-rjekyll-llm-sidecars`**: Because `spec/fixtures/demo-site/_config.yml` intentionally omits `plugins:` and `Gemfile` does not use `:jekyll_plugins`, a plain `bundle exec jekyll build` silently skips the plugin; contributor docs must specify `bundle exec ruby -rjekyll-llm-sidecars -S jekyll build ... --disable-disk-cache`.
- **Isolate sibling Jekyll plugins in a child process**: Requiring `jekyll-sitemap`, `jekyll-feed`, or `jekyll-redirect-from` inside the RSpec process registers `Jekyll::Generator` subclasses globally and alters other specs; running the build via `Open3.capture3(Gem.ruby, ...)` keeps the active bundle (including CI's `JEKYLL_VERSION=4.4.0`) while leaving the parent process clean.

## PROCESS IMPROVEMENTS

- **Test custom helper and parser negative rules up front**: When introducing a spec helper that parses structured markers or contracts, write focused negative examples for each malformed-input rule during initial Build rather than relying solely on the happy-path integration run, avoiding an extra QA bounce.

## TECHNICAL IMPROVEMENTS

None. Keeping `README.md` examples verified directly via `demo-source`, `demo-output`, and `demo-output-contains` HTML comments in `spec/readme_spec.rb` is minimal and self-enforcing, automatically flagging stale documentation on future output or configuration changes (such as issue #26) without adding runtime coupling.

## NEXT STEPS

None. Branch `feat/issue-27` is verified and archived; open a pull request when ready.
