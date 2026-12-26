# Task: Run Mutant on pull requests

* Task ID: issue-19
* Complexity: Level 2
* Type: Simple Enhancement

Enforce 100% line coverage via SimpleCov in CI, run `bundle exec mutant run` in the main `Test` job of `.github/workflows/ci.yaml` with an explicit timeout, and resolve all 16 surviving Mutant mutations across 6 library files so the full mutation suite exits 0 at 100% coverage.

## Test Plan

### Behaviors to Verify

- `Body.render_liquid` line numbers: `Body.call` on a page whose Liquid error occurs on line 2 raises `Liquid::UndefinedVariable` with `line_number == 2` and `"(line 2)"` in the error message.
- `Preamble.author_text` String subclasses: `Preamble.call` on a post whose `author` is a `String` subclass includes the author in `"YYYY-MM-DD - <author>"`.
- `Summary.excerpt_text` blank-excerpt short-circuit: `Summary.line` on a post with a blank excerpt returns `nil` notes and does not call `Body.render`.
- `Summary.notes` Liquid rendering to whitespace: `Summary.line` on a post whose excerpt contains Liquid that renders to whitespace returns `nil` notes instead of `""`.
- Simplified implementations preserve all existing observable behavior: `Generator#corpus_text`, `Preamble.call`, `Preamble.meta_line`, `Preamble.post?`, `Scope#entry_time`, and `ScopeBuilder#category_names` pass all RSpec examples and reach 100% Mutant kill rate.
- SimpleCov line coverage gate in CI: `CI=true bundle exec rspec` exits 0 at 100% line coverage; `CI=true bundle exec rspec spec/body_spec.rb` (partial coverage under 100%) exits non-zero (exit code 2); local `bundle exec rspec spec/body_spec.rb` without `CI` still exits 0.

### Test Infrastructure

- Framework: RSpec 3.13, SimpleCov 1.3.2 (`simplecov-cobertura` 4.0), Mutant 0.17 (`mutant-rspec`), RuboCop 1.81.
- Test location: `spec/`.
- Conventions: Frozen string literal comments, double-quoted strings, examples nested under `.method` or `#method` describes so Mutant selects them, collaborators may be spied with `and_call_original`, no `send`/`__send__` on private methods, no mocking the system under test.
- New test files: none.

## Implementation Plan

### 1. Kill missing-test survivors in Body, Preamble, and Summary — executable

- Files: `spec/body_spec.rb`, `spec/preamble_spec.rb`, `spec/summary_spec.rb`

1. Stub tests: add empty `it` blocks with descriptive comments in `spec/body_spec.rb` (under `.call` for line-numbered Liquid error), `spec/preamble_spec.rb` (under `.call` for `String`-subclass author), and `spec/summary_spec.rb` (under `.line` for blank-excerpt skipping `Body.render` and Liquid excerpt rendering to whitespace).
2. Stub interface: no new production interfaces required (all 4 behaviors already exist in `lib/jekyll-llm-sidecars/body.rb`, `lib/jekyll-llm-sidecars/preamble.rb`, and `lib/jekyll-llm-sidecars/summary.rb`).
3. Write tests and run red: fill in the 4 new examples and verify against the surviving mutations (`bundle exec mutant run` on `JekyllLlmSidecars::Body.render_liquid`, `JekyllLlmSidecars::Preamble.author_text`, `JekyllLlmSidecars::Summary.excerpt_text`, and `JekyllLlmSidecars::Summary.notes` fails before implementing the examples and transitions to 100% killed after).
4. Write code and run green: confirm `bundle exec rspec` and targeted `bundle exec mutant run` pass with 0 alive mutations on all 4 subjects.

### 2. Simplify redundant code in Generator, Preamble, Scope, and ScopeBuilder — executable

- Files: `lib/jekyll-llm-sidecars/generator.rb`, `lib/jekyll-llm-sidecars/preamble.rb`, `lib/jekyll-llm-sidecars/scope.rb`, `lib/jekyll-llm-sidecars/scope_builder.rb`

1. Stub tests: existing specs in `spec/generator_spec.rb`, `spec/preamble_spec.rb`, and `spec/scope_spec.rb` already specify all observable contracts for these 6 subjects (Bucket A simplifications); no new spec stubs needed.
2. Stub interface: no public signatures change.
3. Write tests and run red: confirm the 6 targeted subjects currently fail `bundle exec mutant run` with the 10 known Bucket A survivors (`Generator#corpus_text`, `Preamble.call`, `Preamble.meta_line`, `Preamble.post?`, `Scope#entry_time`, `ScopeBuilder#category_names`).
4. Write code and run green:
   - `lib/jekyll-llm-sidecars/generator.rb`: in `corpus_text`, change `title = row.scope.title.to_s` to `title = row.scope.title` (`Scope#initialize` already coerces `@title = title.to_s`).
   - `lib/jekyll-llm-sidecars/preamble.rb`: simplify `Preamble.call` to build the heading string directly without `""` array elements (`heading = "# #{Summary.line(item).name}\n\n"; meta = meta_line(item); meta ? "#{heading}#{meta}\n\n" : heading`); in `Preamble.meta_line`, use `item.date` and `item["author"]`; in `Preamble.post?`, change `item.collection&.label == "posts"` to `item.collection.label == "posts"`.
   - `lib/jekyll-llm-sidecars/scope.rb`: in `entry_time`, change `return date.to_time if date.respond_to?(:to_time)` to `return date.to_time if date`.
   - `lib/jekyll-llm-sidecars/scope_builder.rb`: in `category_names`, change `Array(item.data["categories"])` to `Array(item["categories"])`.
   - Run `bundle exec rspec` and targeted `bundle exec mutant run` on all 6 subjects until 0 alive mutations remain.

### 3. Enforce 100% line coverage in SimpleCov for CI — executable

- Files: `spec/spec_helper.rb`

1. Stub tests: no unit spec file (SimpleCov threshold enforcement is verified directly via `CI=true bundle exec rspec` exit codes).
2. Stub interface: none.
3. Write tests and run red: confirm `CI=true bundle exec rspec spec/body_spec.rb` currently exits 0 despite line coverage being well below 100%.
4. Write code and run green: in `spec/spec_helper.rb`, inside `SimpleCov.start`, group the `if ENV["CI"]` block to configure both `formatter SimpleCov::Formatter::CoberturaFormatter` and `minimum_coverage line: 100`. Verify `CI=true bundle exec rspec spec/body_spec.rb` now exits non-zero (code 2), `bundle exec rspec spec/body_spec.rb` (no `CI`) still exits 0, and `CI=true bundle exec rspec` exits 0 at 100% line coverage.

### 4. Add Mutant step and timeout to the CI Test job — prose/policy

- Files: `.github/workflows/ci.yaml`
- No tests: prose/policy artifact (CI workflow YAML; verified by running the exact commands locally and inspecting the YAML structure).

1. Add `timeout-minutes: 30` to the `test` (`name: "Test"`) job in `.github/workflows/ci.yaml`.
2. Add a `Run Mutant` step (`run: bundle exec mutant run`) at the end of the `test` job only, leaving `test-ruby-3-3` and `test-jekyll-4-4-0` unchanged.
3. Run the full verification suite locally: `CI=true bundle exec rspec`, `bundle exec rubocop`, and `bundle exec mutant run`.

## Technology Validation

No new technology - validation not required. Verified SimpleCov 1.3.2 supports `minimum_coverage line: 100` (exits with `SimpleCov::ExitCodes::MINIMUM_COVERAGE = 2` when below threshold) and Mutant 0.17 runs in ~135s locally (killtime ~1455s, ~6 min on 4-vCPU `ubuntu-latest`).

## Dependencies

- Prerequisite issues #28, #24, #23 (and #20) are already merged into `main` (`e93b205`).
- Existing gems in `Gemfile.lock`: `simplecov` 1.3.2, `simplecov-cobertura`, `mutant` 0.17, `mutant-rspec`, `rspec` 3.13, `rubocop` 1.81.

## Challenges & Mitigations

- Simplifying a method to kill one survivor can expose a different survivor on the rewritten AST: run targeted `bundle exec mutant run <subject>` immediately after each change and finish with a full `bundle exec mutant run`.
- Enforcing `minimum_coverage line: 100` unconditionally breaks single-file TDD runs (`bundle exec rspec spec/foo_spec.rb`): gate `minimum_coverage line: 100` on `if ENV["CI"]` alongside the existing `CoberturaFormatter` gate so GitHub Actions enforces 100% while local targeted runs still exit 0.
- Full `bundle exec mutant run` takes ~24 CPU-minutes (~6 minutes on 4-vCPU `ubuntu-latest`, longer on 2-vCPU runners): set `timeout-minutes: 30` on the `test` job only, and keep Mutant out of `test-ruby-3-3` and `test-jekyll-4-4-0`.
- `Jekyll::Page#[]` dispatches `ATTRIBUTES_FOR_LIQUID` to methods instead of `data`: verified `"categories"` is not in `Jekyll::Page::ATTRIBUTES_FOR_LIQUID` (`["content", "dir", "excerpt", "name", "path", "url"]`), and `Jekyll::Document#[]` delegates directly to `data[key]`.

## Pre-Mortem

- A rewritten method (`Preamble.call`, `Preamble.meta_line`, `Scope#entry_time`, `ScopeBuilder#category_names`) leaves a brand-new Mutant survivor: already covered by Challenge 1; targeted Mutant runs catch it before moving on.
- `CI=true` is also set on `test-ruby-3-3`, `test-jekyll-4-4-0`, and `release-please.yaml`'s `publish-gem` job, so gating `minimum_coverage line: 100` on `ENV["CI"]` applies to those jobs too: verified `lib/` has zero Ruby-version or Jekyll-version conditional branches, so line coverage is 100% across all matrix cells and release builds.
- `SimpleCov` with `CoberturaFormatter` might suppress or change exit behavior on threshold failure: Step 3 explicitly runs `CI=true bundle exec rspec spec/body_spec.rb` to confirm non-zero exit code with `CoberturaFormatter` active.
- `Preamble.meta_line` using `item.date` vs `item.data["date"]` could alter timezone handling in the Chicago offset test: verified `Jekyll::Document#date` returns `data["date"] ||= ...`, so when `data["date"]` is set it returns the exact same `Time` instance; the existing Chicago timezone spec verifies this directly.

## Status

- [x] Initialization complete
- [x] Test planning complete (TDD)
- [x] Implementation plan complete
- [x] Technology validation complete
- [x] Pre-Mortem complete
- [ ] Preflight
- [ ] Build
- [ ] QA
