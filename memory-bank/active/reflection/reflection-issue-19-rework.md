---
task_id: issue-19-rework
date: 2026-12-26
complexity_level: 2
---

# Reflection: Issue 19 Rework — Resolve Post-Rebase Mutant Survivors

## Summary

Resolved all 19 surviving Mutant mutations introduced or surfaced by merged PR #36 after rebasing `ci/issue-19` onto `origin/main`, using 17 Bucket B observing-spec kills and 2 Bucket A simplification kills with zero new Mutant ignores. `ENFORCE_COVERAGE=1 bundle exec rspec` (213 examples, 430/430 lines), `bundle exec rubocop` (0 offenses), and `bundle exec mutant run` (3,175/3,175 kills, 100.00%) are all green and QA passed.

## Requirements vs Outcome

Every requirement was satisfied cleanly. All 19 survivors across `Census#warn_unknown_labels`, `Census#warn_unwritable_collections`, `Configuration#initialize`, `Configuration#warn_non_mapping`, and `Configuration#warn_unknown_keys` were killed without adding any `config/mutant.yml` ignore, changing `coverage_criteria`, touching `CONTRIBUTING.md`, stubbing the system under test, or invoking private methods with `send`.

## Plan Accuracy

The plan was accurate end to end and executed with zero deviations. Preflight passed on the first attempt (`PASS WITH ADVISORY`) and sharpened one detail (ensuring the `#initialize` Hash subclass example asserts both `warnings == []` and `configuration.markdown == false`). Every predicted kill worked on the first run.

## Build & QA Observations

Build went cleanly: targeted Mutant runs on `JekyllLlmSidecars::Configuration*` (5.85s) and `JekyllLlmSidecars::Census*` (9.98s) verified each unit immediately before the full 125.69s run. QA independently re-ran RSpec, RuboCop, and full Mutant and returned `PASS` with two non-blocking advisories (the now-overlapping Hash subclass spec under `#markdown`, and the potential future warning helper refactor).

## Insights

### Technical

- Adding a `describe "#initialize"` block narrows Mutant's expression selector for `#initialize` to only examples inside that block; Hash subclass initialization assertions under `#markdown` stop covering `#initialize` once `#initialize` has its own describe group.
- Capturing raw `Jekyll.logger.warn` argument arrays (`[topic, message]`) and asserting exact pairs prevents two subtle Mutant escapes: topic-argument mutations (`nil`, `""`, dropped arg) and `self.inspect` surviving substring assertions when `self` holds `@configuration`/`@block` containing the inspected key string.
- Moving `.uniq` upstream into `Configuration#include` turns downstream `.uniq` calls like `Census#warn_unwritable_collections` into redundant survivors.

### Process

- Using targeted Mutant subject globs during Build gives sub-10-second red/green verification before paying for the ~2-minute full suite run.

### Million-Dollar Question

If centralized warning logging had been a foundational assumption from the start, a single `JekyllLlmSidecars.warn(message)` helper holding the `"Jekyll LLM Sidecars:"` topic constant—paired with a shared `spec/support` warning capture helper returning `[topic, message]` tuples—would have eliminated topic-literal duplication across `census.rb`, `configuration.rb`, and `generator.rb` and prevented topic-drop survivors at every new warning site. Deferring that refactor kept this rework tightly scoped to issue #19.
