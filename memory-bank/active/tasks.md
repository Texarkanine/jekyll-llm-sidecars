# Task: Run Mutant on pull requests

* Task ID: issue-19
* Complexity: Level 2
* Type: Simple Enhancement

Enforce 100% line coverage via SimpleCov in the `Test` job of `.github/workflows/ci.yaml`, run `bundle exec mutant run` in that same `Test` job with an explicit timeout, and resolve all 16 surviving Mutant mutations across 10 subjects so the full mutation suite exits 0 at 100% coverage.

## Test Plan

### Behaviors to Verify

- `Body.render_liquid` line numbers: `Body.call` on a page whose Liquid error occurs on line 2 raises `Liquid::UndefinedVariable` with `line_number == 2` and `"(line 2)"` in the error message.
- `Preamble.author_text` String subclasses: `Preamble.call` on a post whose `author` is a `String` subclass includes the author in `"YYYY-MM-DD - <author>"`.
- `Preamble.post?` nil collection guard: `Preamble.call` on a `Jekyll::PageWithoutAFile` subclass whose `collection` returns `nil` returns `"# <title>\n\n"` without raising `NoMethodError`.
- `Preamble.meta_line` stored metadata precedence: `Preamble.call` on a `Jekyll::PageWithoutAFile` subclass belonging to `site.posts` whose Liquid `date` and `author` attributes differ from `data["date"]` and `data["author"]` uses the stored `data` values.
- `Preamble.meta_line` Jekyll front matter defaults: `Preamble.call` on a `Jekyll::PageWithoutAFile` subclass belonging to `site.posts` whose `data` omits an explicit `"date"` key resolves `"date"` through Jekyll's configured front matter defaults (`data.default_proc`) rather than raising `KeyError`.
- `Scope#entry_time` non-convertible date guard: `Scope.new` with a `Jekyll::PageWithoutAFile` subclass whose `date` returns a truthy string falls back to `Time.at(0)` and sorts after a newer dated document without raising `NoMethodError`.
- `ScopeBuilder#category_names` stored categories precedence: `ScopeBuilder.call` on a `Jekyll::PageWithoutAFile` subclass whose Liquid `categories` attribute differs from `data["categories"]` creates scopes from `data["categories"]`, not the Liquid attribute.
- `Summary.excerpt_text` blank-excerpt short-circuit: `Summary.line` on a post with a blank excerpt returns `nil` notes and does not call `Body.render`.
- `Summary.notes` Liquid rendering to whitespace: `Summary.line` on a post whose body and excerpt contain Liquid that renders to whitespace returns `nil` notes instead of `""`.
- Simplified implementations preserve all existing observable behavior: `Generator#corpus_text` and `Preamble.call` pass all RSpec examples and reach 100% Mutant kill rate.
- SimpleCov line coverage gate in `Test`: `ENFORCE_COVERAGE=1 bundle exec rspec` exits 0 at 100% line coverage; `ENFORCE_COVERAGE=1 bundle exec rspec spec/body_spec.rb` (partial coverage under 100%) exits non-zero (exit code 2); local `bundle exec rspec spec/body_spec.rb` without `ENFORCE_COVERAGE` still exits 0.

### Test Infrastructure

- Framework: RSpec 3.13, SimpleCov 1.3.2 (`simplecov-cobertura` 4.0), Mutant 0.17 (`mutant-rspec`), RuboCop 1.81.
- Test location: `spec/`.
- Conventions: Frozen string literal comments, double-quoted strings, examples nested under `.method` or `#method` describes so Mutant selects them, collaborators may be spied with `and_call_original`, no `send`/`__send__` on private methods, no mocking the system under test.
- New test files: none (small `generated_page` helper added to `spec/support/site_fixtures.rb`).

## Implementation Plan

### 1. Kill missing-test survivors in Body, Preamble, Scope, ScopeBuilder, and Summary — executable

- Files: `spec/support/site_fixtures.rb`, `spec/body_spec.rb`, `spec/preamble_spec.rb`, `spec/scope_spec.rb`, `spec/summary_spec.rb`

1. Stub tests: add a small `generated_page` factory in `spec/support/site_fixtures.rb` for `Jekyll::PageWithoutAFile` subclasses (supporting `data`, optional `ATTRIBUTES_FOR_LIQUID` additions, and subclass methods) and add 9 empty `it` blocks with descriptive comments:
   - `spec/body_spec.rb` (under `.call`): line-numbered Liquid error on line 2.
   - `spec/preamble_spec.rb` (under `.call`): `String`-subclass post author; `Jekyll::PageWithoutAFile` subclass whose `collection` returns `nil`; `Jekyll::PageWithoutAFile` subclass in `site.posts` whose Liquid `date`/`author` attributes differ from stored `data`; `Jekyll::PageWithoutAFile` subclass in `site.posts` with no explicit `"date"` key receiving its date from Jekyll's configured front matter defaults (`defaults` in `_config.yml`).
   - `spec/scope_spec.rb` (under `.call`): `Jekyll::PageWithoutAFile` subclass whose `date` returns a truthy string falls back to epoch ordering behind a dated entry; `Jekyll::PageWithoutAFile` subclass whose Liquid `categories` attribute differs from stored `data["categories"]`.
   - `spec/summary_spec.rb` (under `.line`): blank-excerpt skipping `Body.render`; post whose body and excerpt contain Liquid rendering to whitespace returning `nil` notes.
2. Stub interface: no new production interfaces required (all behaviors already exist in `lib/jekyll-llm-sidecars/body.rb`, `lib/jekyll-llm-sidecars/preamble.rb`, `lib/jekyll-llm-sidecars/scope.rb`, `lib/jekyll-llm-sidecars/scope_builder.rb`, and `lib/jekyll-llm-sidecars/summary.rb`).
3. Write tests and run red: confirm the 8 targeted subjects currently fail `bundle exec mutant run` (`JekyllLlmSidecars::Body.render_liquid`, `JekyllLlmSidecars::Preamble.author_text`, `JekyllLlmSidecars::Preamble.post?`, `JekyllLlmSidecars::Preamble.meta_line`, `JekyllLlmSidecars::Scope#entry_time`, `JekyllLlmSidecars::ScopeBuilder#category_names`, `JekyllLlmSidecars::Summary.excerpt_text`, `JekyllLlmSidecars::Summary.notes`), then fill in all 9 examples.
4. Write code and run green: confirm `bundle exec rspec` passes and targeted `bundle exec mutant run` reports 0 alive mutations on all 8 subjects.

### 2. Simplify redundant code in Generator and Preamble — executable

- Files: `lib/jekyll-llm-sidecars/generator.rb`, `lib/jekyll-llm-sidecars/preamble.rb`

1. Stub tests: existing specs in `spec/generator_spec.rb` and `spec/preamble_spec.rb` already specify all observable contracts for `Generator#corpus_text` and `Preamble.call`; no new spec stubs needed.
2. Stub interface: no public signatures change.
3. Write tests and run red: confirm `Generator#corpus_text` and `Preamble.call` currently fail `bundle exec mutant run` with the 4 remaining Bucket A survivors (`row.scope.title.to_s` -> `row.scope.title`/`.to_str` and `""` -> `nil` in `Preamble.call`).
4. Write code and run green:
   - `lib/jekyll-llm-sidecars/generator.rb`: in `corpus_text`, change `title = row.scope.title.to_s` to `title = row.scope.title` (`Scope#initialize` already coerces `@title = title.to_s`).
   - `lib/jekyll-llm-sidecars/preamble.rb`: simplify `Preamble.call` to build the heading string directly without `""` array elements (`heading = "# #{Summary.line(item).name}\n\n"; meta = meta_line(item); meta ? "#{heading}#{meta}\n\n" : heading`). Keep `Preamble.meta_line` (`item.data["date"]`, `item.data["author"]`) and nil-safe `Preamble.post?` unchanged.
   - Run `bundle exec rspec` and targeted `bundle exec mutant run` on `Generator#corpus_text` and `Preamble.call` until 0 alive mutations remain.

### 3. Enforce 100% line coverage in SimpleCov when enabled — executable

- Files: `spec/spec_helper.rb`

1. Stub tests: no unit spec file (SimpleCov threshold enforcement is verified directly via `ENFORCE_COVERAGE=1 bundle exec rspec` exit codes).
2. Stub interface: none.
3. Write tests and run red: confirm `ENFORCE_COVERAGE=1 CI=true bundle exec rspec spec/body_spec.rb` currently exits 0 despite line coverage being well below 100%.
4. Write code and run green: in `spec/spec_helper.rb`, inside `SimpleCov.start`, keep `formatter SimpleCov::Formatter::CoberturaFormatter if ENV["CI"]` and add `minimum_coverage line: 100 if ENV.fetch("ENFORCE_COVERAGE", nil) == "1"`. Verify `ENFORCE_COVERAGE=1 CI=true bundle exec rspec spec/body_spec.rb` now exits non-zero (code 2), `bundle exec rspec spec/body_spec.rb` (unset) still exits 0, and `ENFORCE_COVERAGE=1 CI=true bundle exec rspec` exits 0 at 100% line coverage.

### 4. Add coverage gate, Mutant step, and timeout to the CI Test job — prose/policy

- Files: `.github/workflows/ci.yaml`
- No tests: prose/policy artifact (CI workflow YAML; verified by running the exact commands locally and inspecting the YAML structure).

1. Add `timeout-minutes: 30` to the `test` (`name: "Test"`) job in `.github/workflows/ci.yaml`.
2. Add `env: { ENFORCE_COVERAGE: "1" }` to the `Run tests` step of the `test` job only, keeping `test-ruby-3-3`, `test-jekyll-4-4-0`, and `release-please.yaml` untouched.
3. Add a `Run Mutant` step (`run: bundle exec mutant run`) at the end of the `test` job only.
4. Run the full verification suite locally: `ENFORCE_COVERAGE=1 CI=true bundle exec rspec`, `bundle exec rubocop`, and `bundle exec mutant run`.

## Technology Validation

No new technology - validation not required. Verified SimpleCov 1.3.2 supports `minimum_coverage line: 100` (exits with `SimpleCov::ExitCodes::MINIMUM_COVERAGE = 2` when below threshold) and Mutant 0.17 runs in ~135s locally (killtime ~1455s, ~6 min on 4-vCPU `ubuntu-latest`).

## Dependencies

- Prerequisite issues #28, #24, #23 (and #20) are already merged into `main` (`e93b205`).
- Existing gems in `Gemfile.lock`: `simplecov` 1.3.2, `simplecov-cobertura`, `mutant` 0.17, `mutant-rspec`, `rspec` 3.13, `rubocop` 1.81.

## Challenges & Mitigations

- Simplifying a method to kill one survivor can expose a different survivor on the rewritten AST: run targeted `bundle exec mutant run <subject>` immediately after each change and finish with a full `bundle exec mutant run`.
- Plugin-generated `Jekyll::PageWithoutAFile` subclasses can return `nil` from `collection`, return a non-convertible `String` from `date`, inherit `"date"` via Jekyll's front matter defaults (`data.default_proc`), or define custom `ATTRIBUTES_FOR_LIQUID` entries that differ from stored `data`: preserve `item.data["..."]` bracket lookups in `ScopeBuilder#category_names` and `Preamble.meta_line`, preserve guards in `Preamble.post?` and `Scope#entry_time`, and cover each boundary with real `Jekyll::PageWithoutAFile` subclass specs.
- Jekyll 4.4 decides `render_with_liquid?` from `item.content`, not from a caller-supplied string: in the whitespace excerpt test, place the Liquid construct (`{% assign unused = 1 %}`) in the post body itself so both `item.content` and `excerpt.content` trigger Liquid rendering.
- Enforcing `minimum_coverage line: 100` unconditionally breaks local single-file TDD runs, and gating on `ENV["CI"]` couples coverage enforcement to the Ruby 3.3 compatibility matrix and gem-publish jobs: gate `minimum_coverage line: 100` on `ENV.fetch("ENFORCE_COVERAGE", nil) == "1"` and set `ENFORCE_COVERAGE: "1"` on the `Test` job's `Run tests` step.
- Full `bundle exec mutant run` takes ~24 CPU-minutes (~6 minutes on 4-vCPU `ubuntu-latest`, longer on 2-vCPU runners): set `timeout-minutes: 30` on the `test` job only, and keep Mutant out of `test-ruby-3-3` and `test-jekyll-4-4-0`.

## Pre-Mortem

- A rewritten method (`Preamble.call`) leaves a brand-new Mutant survivor: already covered by Challenge 1; targeted Mutant runs catch it before moving on.
- `SimpleCov` with `CoberturaFormatter` might suppress or change exit behavior on threshold failure: Step 3 explicitly runs `ENFORCE_COVERAGE=1 CI=true bundle exec rspec spec/body_spec.rb` to confirm non-zero exit code with `CoberturaFormatter` active.
- Local Ruby is 3.4.7 while `.ruby-version` pins CI to 3.4.11: monitor the first GitHub Actions run to confirm container runtime and `timeout-minutes: 30` headroom.

## Status

- [x] Initialization complete
- [x] Test planning complete (TDD)
- [x] Implementation plan complete
- [x] Technology validation complete
- [x] Pre-Mortem complete
- [x] Preflight
- [x] Build
- [x] QA — PASS

## QA Findings

- Both gates are scoped to `Test` with a 30-minute job timeout. Neither compatibility job nor the release workflow changed.
- The production simplifications preserve the documented output and the nine new examples observe the planned edge cases without adding mutation ignores.
- Independent verification passed: 201 RSpec examples and 100% locked line coverage, partial-suite exits 2 with enforcement and 0 without, 201 examples on Ruby 3.3.11/Jekyll 4.4.0, RuboCop clean, and all 3029 mutations killed with no timeouts. First hosted-run timing on `ruby:3.4.11` remains unverified.
