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

## 2026-12-26 - PREFLIGHT - COMPLETE

- Result: `FAIL (fixable)` in `.preflight-status`.
- Reproduced two regressions in the proposed simplifications: a generated Jekyll page with a nil collection and a string date builds on the baseline, but the proposed collection and date expressions raise. Replan both guards as missing-test cases before Build.
- Confirmed baseline CI-mode RSpec at 100% line coverage (192 examples), RuboCop with no offenses, and six live mutations with no timeouts on the four planned missing-test subjects.
