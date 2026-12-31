---
task_id: issue-25-llms-full-format
date: 2026-12-30
complexity_level: 2
---

# Reflection: Start each page in `llms-full.txt` with an H1, its sidecar header, and its URL

## Summary

Implemented [GitHub issue #25](https://github.com/Texarkanine/jekyll-llm-sidecars/issues/25): `llms-full.txt` now opens with the same scope H1 and optional description blockquote as `llms.txt`, formats each page block with its shared sidecar header (`Entry#preamble`), a `Source: <html_url>` paragraph, and its rendered body, separates blocks with one blank line, and ends with one newline. Sidecars remain unchanged, page headers compute once from `entry.summary`, documentation and SumMem are updated, and QA passed on the third run with 238 passing specs, 100% line coverage, 0 RuboCop offenses, and 3202/3202 Mutant kills.

## Requirements vs Outcome

Every acceptance criterion in issue #25 was delivered with no descoping. Two hardening fixes emerged from QA beyond the original plan: `Scope#initialize` now strips leading and trailing whitespace/newlines from both `title` and `description` so YAML block scalars (`title: >`, `description: >`) never emit double blank lines or double trailing newlines in `llms-full.txt` or empty `llms.txt`.

## Plan Accuracy

The 3-unit TDD plan (Unit 1: `Entry#preamble` + `Preamble.call(entry)` + `Census` + sidecar wiring; Unit 2: `Generator` shared scope header and corpus format; Unit 3: `README.md` and `memory-bank/` docs) executed cleanly in sequence with zero backtracking. One small surprise during Build was `SiteFixtures#process_site` reusing `@temp_dir`, which required splitting two dual-site examples into four single-site examples. The bigger surprise came from QA: refactoring `index_text` dropped its trailing `sub(/\n+\z/, "")`, exposing untrimmed trailing newlines on `Scope#description` and `Scope#title`.

## Build & QA Observations

Build went smoothly and hit 100% line coverage and 100% Mutant coverage on the very first run (3195/3195 kills). Despite 100% line and mutation coverage, two independent QA passes caught real YAML block-scalar edge cases (`description: >` and `title: >`) by probing built sites against `origin/main` rather than trusting coverage alone. Fixing `Scope#description` first and only noticing the symmetric `Scope#title` bug on the second QA pass cost an extra QA cycle.

## Insights

### Technical
- **Normalize YAML-fed scope metadata at the `Scope` boundary**: YAML folded/literal block scalars (`>` / `|`) append a trailing `\n`. Stripping both `title` and `description` in `Scope#initialize` guarantees consistent block spacing and single trailing newlines across `llms.txt` and `llms-full.txt` for every scope type.
- **100% line + Mutant coverage still misses unexercised input shapes**: Mutant only tests mutations of code paths that exist; when a refactor removes an implicit safety net (like `index_text`'s final `sub(/\n+\z/, "")`), explicit boundary inputs (empty sites, trailing-newline YAML scalars) must be probed directly.
- **`SiteFixtures#process_site` shares `@temp_dir` per example**: Always use one `process_site` call per RSpec `it` block so a second site build does not overwrite the first site's `_site/`.

### Process
- **Apply symmetric fixes together**: When QA flags an input-normalization gap on one field of a pair (`Scope#description`), check and fix its sibling (`Scope#title`) in the same pass instead of narrowly patching only the reported field.

### Million-Dollar Question

What we built is close to the foundational ideal: `Entry` owns all three document-derived lazy slots (`summary`, `preamble`, `body`), `Scope` owns normalized scope metadata (`title`, `description`, sorted `entries`), and `Generator` renders `llms.txt`, `llms-full.txt`, and sidecars as pure views over those shared structures. The only alternative worth noting (also raised as a Preflight advisory) is letting `Entry#preamble` compute `Preamble.call(self)` directly instead of injecting `preamble_computer:`; keeping the injected computer trades a few extra spec arguments for uniform slot decoupling across `Entry`.
