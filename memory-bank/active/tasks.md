# Task: Align gemspec support claims with CI

* Task ID: issue-28
* Complexity: Level 2
* Type: simple enhancement

Keep Ruby `>= 3.3.0`. Raise the Jekyll minimum to `4.4.0` because older Jekyll cannot run on every Ruby this gem supports. Add CI jobs that run the suite on Ruby 3.3 with `Gemfile.lock` and on Ruby 3.3 with Jekyll 4.4.0. Leave the main `Test` job on `.ruby-version` and `Gemfile.lock`. Update README, CONTRIBUTING, and tech context so they match the gemspec.

## Test Plan (TDD)

### Behaviors to Verify

No new executable behavior. The published contract change is the gemspec Jekyll floor. Semantic versioning and the gemspec already signal that floor; a spec that reads the gemspec or the workflow YAML would be a change-detector. The existing RSpec suite is the verification that each supported combination works.

Local probes already run during planning:

- Ruby 3.3.11 + Jekyll 4.4.1 (`Gemfile.lock`): 157 examples, 0 failures
- Ruby 3.3.11 + Jekyll 4.4.0: 157 examples, 0 failures
- Ruby 3.3.11 + Jekyll 4.3.3: 157 examples, 0 failures
- Ruby 3.3.11 + Jekyll 4.0.0: `Jekyll.configuration` raises `NoMethodError` in `logger.rb` (`@level_override`)
- Ruby 3.4.7 + Jekyll 4.3.3: `require "jekyll"` raises `LoadError` for `csv`
- Ruby 3.4.7 + Jekyll 4.3.4: same `csv` `LoadError`

### Test Infrastructure

- Framework: RSpec (`bundle exec rspec`)
- Test location: `spec/`
- Conventions: one `*_spec.rb` per class; `spec/spec_helper.rb` loads SimpleCov except under Mutant
- New test files: none

## Implementation Plan

### 1. Gemfile Jekyll override — prose/policy

- Files: `Gemfile`, `Gemfile.lock`
- No tests: prose/policy artifact. Bundler reads this file; a spec that asserts Gemfile text would only fail when someone edits the file.

1. Keep `source "https://rubygems.org"` and `gemspec`.
2. After `gemspec`, add `gem "jekyll", ENV["JEKYLL_VERSION"]` only when `ENV["JEKYLL_VERSION"]` is a non-empty string.
3. Run `bundle install` with `JEKYLL_VERSION` unset. If Bundler rewrites `Gemfile.lock` checksums, keep that lockfile change. Confirm `jekyll` stays `4.4.1`.
4. Run `JEKYLL_VERSION=4.4.0 bundle update jekyll --conservative` in a throwaway copy or restore `Gemfile.lock` afterward. Confirm `bundle exec ruby -e 'require "jekyll"; puts Jekyll::VERSION'` prints `4.4.0`. Restore the committed lockfile.

### 2. Gemspec Jekyll floor — prose/policy

- Files: `jekyll-llm-sidecars.gemspec`
- No tests: prose/policy artifact. The floor is the published contract; Bundler enforces it for users.

1. Change `spec.add_dependency "jekyll", ">= 4.0", "< 5.0"` to `spec.add_dependency "jekyll", ">= 4.4.0", "< 5.0"`.
2. Leave `required_ruby_version` at `>= 3.3.0`.

### 3. CI jobs for the oldest combinations — prose/policy

- Files: `.github/workflows/ci.yaml`
- No tests: prose/policy artifact. The proof is a green CI run, as the issue states.

1. Leave the existing `ruby-version` and `Test` jobs unchanged: container `ruby:${{ needs.ruby-version.outputs.version }}`, `bundle install`, `bundle exec rspec`, `bundle exec rubocop`. Do not add Mutant here.
2. Add job `test-ruby-3-3` named `Test Ruby 3.3`: `needs: ruby-version` is not required; `runs-on: ubuntu-latest`; `container.image: ruby:3.3`; checkout; `bundle install`; `bundle exec rspec`. Do not set `JEKYLL_VERSION`. Do not run RuboCop or Mutant.
3. Add job `test-jekyll-4-4-0` named `Test Jekyll 4.4.0`: same runner and `ruby:3.3` container; checkout; `bundle install`; `bundle exec rspec`. Set job or step env `JEKYLL_VERSION: "4.4.0"`. If `bundle install` keeps Jekyll 4.4.1 from the lockfile, use `bundle update jekyll --conservative` after install, then run RSpec. Do not run RuboCop or Mutant.
4. Keep the workflow trigger as pull requests targeting `main`.

### 4. Requirements docs and tech context — prose/policy

- Files: `README.md`, `CONTRIBUTING.md`, `memory-bank/techContext.md`
- No tests: prose/policy artifact

1. In README Requirements, keep `Ruby 3.3 or later` and change `Jekyll 4` to `Jekyll 4.4.0 or later`.
2. In CONTRIBUTING Prerequisites, keep `Ruby 3.3 or higher` and add `Jekyll 4.4.0 or later`.
3. In `memory-bank/techContext.md`, change the Jekyll dependency sentence to `>= 4.4.0`, `< 5.0`.

### 5. Local verification of each combination — prose/policy

- Files: none
- No tests: prose/policy artifact. This step runs the existing suite.

1. On the default Ruby, `bundle exec rspec` and `bundle exec rubocop` with `JEKYLL_VERSION` unset.
2. On Ruby 3.3.11, `bundle exec rspec` with `JEKYLL_VERSION` unset.
3. On Ruby 3.3.11, install with `JEKYLL_VERSION=4.4.0` and `bundle exec rspec`. Restore `Gemfile.lock` if the override rewrite is uncommitted.
4. The pull request shows the work with green CI for `Test`, `Test Ruby 3.3`, and `Test Jekyll 4.4.0`, plus the gemspec diff that raises Jekyll to 4.4.0 and the reason in the commit body.

## Technology Validation

No new runtime gem. Planning probes:

- Docker Hub tag `ruby:3.3` is active.
- GitHub Actions `jobs.<job_id>.container` and extra jobs are the existing CI shape.
- Jekyll 4.4.0 gemspec requires Ruby `>= 2.7.0` and depends on `csv`, `base64`, and `json`.
- Jekyll 4.3.4 gemspec does not declare `csv`.
- Official Jekyll 4.3.3 notes: logger fix for Ruby 3.3. https://jekyllrb.com/news/2023/12/27/jekyll-4-3-3-released/
- Jekyll 4.4.0 notes: adds `csv`, `base64`, and `json`. https://jekyllrb.com/news/2025/01/27/jekyll-4-4-0-released/

A fresh resolve of Jekyll 4.4.0 on Ruby 3.4.7 failed with `cannot load such file -- bigdecimal` after `google-protobuf` 4.37.0 dropped that dependency. That is a Jekyll/Liquid ecosystem break on current 4.4.1 as well (https://github.com/jekyll/jekyll/issues/9774, https://github.com/jekyll/jekyll/pull/10081). The main job keeps `Gemfile.lock`, which still pins `google-protobuf` 4.36.2. The Jekyll 4.4.0 CI job runs on Ruby 3.3, where `bigdecimal` is still a default gem. Adding `bigdecimal` to this gem is out of scope.

## Dependencies

- Existing Bundler, RSpec, and GitHub Actions container jobs
- Docker image `ruby:3.3`
- Jekyll 4.4.0 on RubyGems

## Challenges & Mitigations

- Bundler may keep Jekyll 4.4.1 when `JEKYLL_VERSION=4.4.0` because `Gemfile.lock` pins 4.4.1: after `bundle install`, run `bundle update jekyll --conservative` in that job if `Jekyll::VERSION` is not 4.4.0.
- Changing `Gemfile` changes the lockfile checksum: run `bundle install` on the main combination and commit checksum-only lockfile updates.
- `ruby:3.3` is the current 3.3 patch, not 3.3.0: the gemspec floor stays `>= 3.3.0`; CI uses the maintained 3.3 image, matching how the main job uses the current 3.4 patch from `.ruby-version`.
- Extra jobs that re-resolve on Ruby 3.4 can miss `bigdecimal`: run the Jekyll 4.4.0 job on `ruby:3.3`, and keep the main job on the lockfile.

## Pre-Mortem

- Raising Jekyll only to 4.3.3 would leave Ruby 3.4 + Jekyll 4.3.3 unloadable (`csv`). The plan raises to 4.4.0, the first release that declares `csv`, `base64`, and `json`.
- Testing Jekyll 4.0 as the gemspec currently allows would fail on Ruby 3.3 during `Jekyll.configuration`. The plan raises the floor instead of adding a job that cannot pass.
- A matrix that re-resolves gems on Ruby 3.4 could fail on `bigdecimal` even at Jekyll 4.4.1. The plan keeps the main job on `Gemfile.lock` and runs the oldest Jekyll job on Ruby 3.3.
- Editing CI YAML without a green run would not meet the issue's proof. Build verification includes local suite runs; the pull request waits on CI.

## Status

- [x] Initialization complete
- [x] Test planning complete (TDD)
- [x] Implementation plan complete
- [x] Technology validation complete
- [x] Pre-Mortem complete
- [ ] Preflight
- [ ] Build
- [ ] QA
