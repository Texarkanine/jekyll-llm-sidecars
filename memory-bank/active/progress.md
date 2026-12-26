# Progress

Add 100% line coverage enforcement and `bundle exec mutant run` to the `Test` job in `.github/workflows/ci.yaml`, and resolve all 16 surviving Mutant mutations on `main` so the CI gate passes at 100% mutation coverage.

**Complexity:** Level 2

## 2026-12-26 - COMPLEXITY-ANALYSIS - COMPLETE

* Work completed
    - Verified prerequisites #28, #24, #23, and #20 are merged on `main` (`e93b205`).
    - Confirmed baseline suite status: RSpec passes with 100.00% line coverage (416/416), RuboCop passes, and Mutant reports 16 alive mutations out of 3050 (99.47%).
    - Populated initial memory-bank ephemeral files for issue #19.
* Decisions made
    - Classified issue #19 as Level 2 (Simple Enhancement) because it adds CI gates and resolves localized mutation survivors without introducing new subsystems or architectural changes.
* Insights
    - Only 16 survivors remain across 6 library files (`body.rb`, `generator.rb`, `preamble.rb`, `scope.rb`, `scope_builder.rb`, `summary.rb`), down from the historical 46.
    - SimpleCov 1.3.2 is installed (`minimum_coverage` is available on `SimpleCov::Configuration`).

## 2026-12-26 - PLAN - COMPLETE

* Work completed
    - Analyzed all 16 alive Mutant mutations across 10 subjects and mapped each to Bucket A (simplify) or Bucket B (add observing test) with zero ignores needed.
    - Designed CI 100% line coverage enforcement (`minimum_coverage line: 100` under `if ENV["CI"]` in `spec/spec_helper.rb`) and `.github/workflows/ci.yaml` `Test` job updates (`timeout-minutes: 30`, `bundle exec mutant run`).
    - Populated `memory-bank/active/tasks.md` with TDD plan, ordered implementation steps, challenges, and pre-mortem.
* Decisions made
    - Gate `minimum_coverage line: 100` on `if ENV["CI"]` alongside `CoberturaFormatter` so CI fails below 100% without breaking local single-file RSpec runs.
    - Set `timeout-minutes: 30` on the `test` job only and keep Mutant out of `test-ruby-3-3` and `test-jekyll-4-4-0`.
    - Resolve all 16 survivors cleanly without adding any new `config/mutant.yml` ignore patterns.
* Insights
    - `Jekyll::Document#[]` directly delegates to `data[key]`, and `"categories"` is absent from `Jekyll::Page::ATTRIBUTES_FOR_LIQUID`, explaining why `item.data[...]` mutated to `item[...]` survived in `Preamble.meta_line` and `ScopeBuilder#category_names`.
    - `Summary.notes` survivor caught a real gap: an excerpt whose Liquid renders to whitespace must produce `nil` notes rather than `""`.

## 2026-12-26 - PLAN (REVISION) - COMPLETE

* Work completed
    - Incorporated Preflight `FAIL (fixable)` findings into `memory-bank/active/tasks.md`.
    - Reclassified `Preamble.post?` and `Scope#entry_time` from Bucket A (guard removal) to Bucket B (keep guards and add `Jekyll::PageWithoutAFile` subclass tests).
    - Scoped SimpleCov `minimum_coverage line: 100` to `ENFORCE_COVERAGE=1` on the `Test` job's `Run tests` step so compatibility matrix jobs and gem publish are unaffected.
* Decisions made
    - Keep `item.collection&.label` and `date.respond_to?(:to_time)` to preserve plugin-generated `Jekyll::PageWithoutAFile` subclass compatibility.
    - Use `ENFORCE_COVERAGE: "1"` on the `Test` job's `Run tests` step rather than coupling coverage failure to `ENV["CI"]`.
* Insights
    - Preflight caught that real `Jekyll::PageWithoutAFile` subclasses can respond to `collection` with `nil` or `date` with a non-convertible string.

## 2026-12-26 - PLAN (REVISION 2) - COMPLETE

* Work completed
    - Incorporated second Preflight `FAIL (fixable)` findings into `memory-bank/active/tasks.md`.
    - Reclassified `ScopeBuilder#category_names` and `Preamble.meta_line` (`item.data["author"]`, `item.data["date"]` vs `item["..."]`) to preserve stored `item.data` access and test `ATTRIBUTES_FOR_LIQUID` divergence via a `generated_page` helper in `spec/support/site_fixtures.rb`.
    - Planned `item.data.fetch("date")` with a matching `KeyError` spec in `spec/preamble_spec.rb` (consistent with `Manifest` and `manifest_spec.rb`).
* Decisions made
    - Keep `item.data["categories"]`, `item.data["author"]`, and `item.data.fetch("date")` so plugin-generated `Jekyll::PageWithoutAFile` subclasses with custom `ATTRIBUTES_FOR_LIQUID` or without a `date` method remain supported.
* Insights
    - `Jekyll::Convertible#[]` checks `self.class::ATTRIBUTES_FOR_LIQUID` on the concrete page subclass, so `item.data[key]` and `item[key]` are genuinely distinguishable behaviors.

## 2026-12-26 - PLAN (REVISION 3) - COMPLETE

* Work completed
    - Incorporated third Preflight `FAIL (fixable)` finding into `memory-bank/active/tasks.md`.
    - Kept `item.data["date"]` bracket access in `Preamble.meta_line` and replaced the `KeyError` test with a `Preamble.call` spec verifying Jekyll front matter defaults on a `Jekyll::PageWithoutAFile` subclass without an explicit `"date"` key.
* Decisions made
    - Keep `Preamble.meta_line` production code unchanged (`item.data["date"]` and `item.data["author"]`); only `Generator#corpus_text` and `Preamble.call` remain Bucket A simplifications (4 survivors), while 12 survivors are killed by observing specs.
* Insights
    - `Hash#fetch` bypasses Jekyll's `data.default_proc` for configured front matter defaults, so `item.data["date"]` and `item.data.fetch("date")` have distinct runtime behavior on real Jekyll sites.

## 2026-12-26 - PREFLIGHT - COMPLETE

* Work completed
    - Preflight validation passed with advisory (`PASS WITH ADVISORY`, recorded in `memory-bank/active/.preflight-status`).
* Decisions made
    - Use `page.data.merge!(data)` in the `generated_page` helper so Jekyll's `data.default_proc` is preserved.
    - Keep CI workflow focused on the required gates (skip optional failure-only artifact upload).
* Insights
    - Preflight confirmed that an in-memory run with `minimum_coverage line: 100` and `CoberturaFormatter` exits 2 on a partial suite.

## 2026-12-26 - BUILD - COMPLETE

* Work completed
    - Unit 1: Added `generated_page` helper in `spec/support/site_fixtures.rb` and 9 observing examples across `spec/body_spec.rb`, `spec/preamble_spec.rb`, `spec/scope_spec.rb`, and `spec/summary_spec.rb`, killing all 12 missing-test survivors across 8 subjects.
    - Unit 2: Simplified `Generator#corpus_text` (`row.scope.title`) and `Preamble.call` (direct heading/meta concatenation), killing the remaining 4 survivors across 2 subjects.
    - Unit 3: Added `minimum_coverage line: 100 if ENV.fetch("ENFORCE_COVERAGE", nil) == "1"` in `spec/spec_helper.rb`; verified exit 2 on partial suite with `ENFORCE_COVERAGE=1 CI=true`, exit 0 on partial suite locally, and exit 0 on full suite.
    - Unit 4: Added `timeout-minutes: 30`, `ENFORCE_COVERAGE: "1"` on `Run tests`, and `Run Mutant` (`bundle exec mutant run`) to the `test` (`Test`) job only in `.github/workflows/ci.yaml`.
    - Verified full suite: RSpec 201 examples / 0 failures / 100.0% line coverage (415/415), RuboCop 0 offenses, full Mutant 3029/3029 kills (100.00%, 0 alive, 0 timeouts).
* Decisions made
    - Built strictly to the Preflight-approved plan with zero deviations and zero `config/mutant.yml` ignore additions.
* Insights
    - Full Mutant runtime dropped to 118.68s (1285.59s killtime, ~5.4 min on 4-vCPU `ubuntu-latest`), leaving >5x headroom inside `timeout-minutes: 30`.

## 2026-12-26 - PREFLIGHT - COMPLETE

- Result: `FAIL (fixable)` in `.preflight-status`.
- Reproduced two regressions in the proposed simplifications: a generated Jekyll page with a nil collection and a string date builds on the baseline, but the proposed collection and date expressions raise. Replan both guards as missing-test cases before Build.
- Confirmed baseline CI-mode RSpec at 100% line coverage (192 examples), RuboCop with no offenses, and six live mutations with no timeouts on the four planned missing-test subjects.

## 2026-12-26 - PREFLIGHT RECHECK - COMPLETE

- Result: `FAIL (fixable)` in `.preflight-status`.
- Confirmed the revised plan keeps both guards and limits the coverage flag to the main `Test` job. Reproduced two remaining regressions in plan unit 2: the category accessor change can replace the archive URL for a generated page, and the date accessor change raises for a currently supported generated page with stored post metadata.
- On local Ruby 3.4.7 with locked gems, all 192 RSpec examples passed at 100% line coverage, a partial run still exited 0 at 84.62%, RuboCop was clean, and targeted Mutant reproduced all 16 survivors with no timeouts.

## 2026-12-26 - PREFLIGHT RECHECK 2 - COMPLETE

- Result: `FAIL (fixable)` in `.preflight-status`.
- The second plan revision resolved the stored-versus-Liquid accessor findings. Reproduced a remaining regression in plan unit 2: a generated post with no explicit `"date"` key currently gets its date from Jekyll's front matter defaults and builds a sidecar, but `data.fetch("date")` raises `KeyError`. Keep bracket access and plan an observing default-date example to kill that mutant.
- Baseline RSpec passed all 192 examples at 100% line coverage, a partial run still exited 0 at 84.62%, RuboCop was clean, and targeted Mutant reproduced all 16 survivors across 10 subjects with zero timeouts. No plan steps were changed.

## 2026-12-26 - PREFLIGHT RECHECK 3 - COMPLETE

- Result: `PASS WITH ADVISORY` in `.preflight-status`.
- Verified a real generated page picks up the configured date when it has no explicit date key and uses stored metadata and categories instead of differing Liquid values. The third plan revision resolves the remaining blocker. No plan steps were changed.
- Baseline RSpec passed all 192 examples at 100% line coverage, RuboCop was clean, and targeted Mutant reproduced 16 survivors across 10 subjects with zero timeouts. The partial suite exited 0 before the gate and 2 with the proposed gate applied in memory under the CI formatter.

## 2026-12-26 - QA - COMPLETE

- Result: `PASS` in `.qa-validation-status`. The reviewed changes preserve documented output and Jekyll behavior, and both coverage gates are scoped to the main `Test` job. No implementation changes are required.
- Independently verified 201 examples at 100% line coverage on locked dependencies, the expected partial-suite exits, all 201 examples on Ruby 3.3.11/Jekyll 4.4.0, zero RuboCop offenses, and 3029/3029 mutations killed with zero timeouts. GitHub-hosted timing on the pinned Ruby image remains unverified.

## 2026-12-26 - REFLECT - COMPLETE

* Work completed
    - Authored `memory-bank/active/reflection/reflection-issue-19.md` capturing plan revisions, Preflight/QA outcomes, and technical insights.
    - Reconciled persistent files: updated `memory-bank/techContext.md` Testing Process; skipped `productContext.md` and `systemPatterns.md` (no changes or new standing contracts).
* Decisions made
    - Documented `ENFORCE_COVERAGE=1` and the `Test` job gates in `memory-bank/techContext.md` so future contributors know how the coverage threshold is triggered.
* Insights
    - Real `Jekyll::PageWithoutAFile` subclasses make `item.data[...]`, `item[...]`, and `item.data.fetch(...)` distinct behaviors via `ATTRIBUTES_FOR_LIQUID` and `data.default_proc`.
