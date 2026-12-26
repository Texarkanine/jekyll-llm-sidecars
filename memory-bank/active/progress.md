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
