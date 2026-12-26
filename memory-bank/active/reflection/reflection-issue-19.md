---
task_id: issue-19
date: 2026-12-26
complexity_level: 2
---

# Reflection: Run Mutant on pull requests

## Summary

Added 100% SimpleCov line coverage enforcement (`ENFORCE_COVERAGE=1`), `bundle exec mutant run`, and `timeout-minutes: 30` to the main `Test` job in `.github/workflows/ci.yaml`, and resolved all 16 surviving Mutant mutations across 10 subjects so the full mutation suite reaches 100.00% coverage (3,029/3,029 kills, 0 alive, 0 timeouts).

## Requirements vs Outcome

Every requirement in issue #19 was satisfied without descoping or adding any `config/mutant.yml` ignore patterns. Both gates run exclusively in the `Test` job on `.ruby-version` and `Gemfile.lock`, leaving `Test Ruby 3.3`, `Test Jekyll 4.4.0`, and `release-please.yaml` unchanged.

## Plan Accuracy

The initial plan misclassified four genuine Jekyll compatibility boundaries as redundant code (`Preamble.post?` nil-safe collection lookup, `Scope#entry_time` `respond_to?(:to_time)` guard, `ScopeBuilder#category_names` and `Preamble.meta_line` stored `item.data[...]` lookups, and `item.data["date"]` bracket access vs `fetch`). Three Preflight passes caught every one of those regressions on real `Jekyll::PageWithoutAFile` subclasses and configured Jekyll front matter defaults before a single line of production code changed. Once Preflight passed on revision 3, Build executed cleanly in order with zero deviations.

## Build & QA Observations

Build completed cleanly on the first pass: 9 new observing examples killed 12 survivors across 8 subjects, and 2 genuine simplifications (`Generator#corpus_text` dropping `.to_s` and `Preamble.call` direct concatenation) killed the remaining 4 survivors. QA independently verified 201 RSpec examples at 100% line coverage (415/415), exit code 2 on a partial suite when `ENFORCE_COVERAGE=1` and exit code 0 when unset, 201 passing examples on Ruby 3.3.11 + Jekyll 4.4.0, 0 RuboCop offenses, and 3,029/3,029 Mutant kills.

## Insights

### Technical

- `Jekyll::Page#[]` dispatches through the concrete subclass's `ATTRIBUTES_FOR_LIQUID`, and `Hash#fetch` bypasses Jekyll's `data.default_proc` for front matter defaults. On real `Jekyll::PageWithoutAFile` subclasses, `item.data["key"]`, `item["key"]`, and `item.data.fetch("key")` are all distinct behaviors, not redundant indirections.
- Gating `SimpleCov.minimum_coverage line: 100` on `ENFORCE_COVERAGE=1` (instead of `ENV["CI"]` or unconditionally) keeps local single-file TDD runs passing and scopes the line-coverage gate strictly to the `Test` job without coupling Ruby 3.3 compatibility or release jobs.

### Process

- Preflight caught four subtle regressions across three passes by probing real `Jekyll::PageWithoutAFile` subclasses against proposed Bucket A simplifications. When a Mutant survivor looks like "redundant defensive code" on Jekyll objects, probing a real `Jekyll::PageWithoutAFile` subclass before simplifying avoids breaking plugin-generated pages.

### Million-Dollar Question

Nothing notable — gating SimpleCov on an explicit env var on `Test`, keeping Jekyll's stored-data lookups intact, and testing `Jekyll::PageWithoutAFile` boundaries via a shared fixture helper is already the cleanest design.
