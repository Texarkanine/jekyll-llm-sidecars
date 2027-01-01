---
task_id: slobac-audit-fixes
date: 2026-12-31
complexity_level: 2
---

# Reflection: SLOBAC audit fixes

## Summary

Fixed all 35 findings in the SLOBAC audit of `spec/`. The suite went from 281 to 274 examples, with line coverage at 100% and every Mutant mutation still killed.

## Requirements vs Outcome

Every requirement was met. Library changes stayed within findings 19 and 29. Two checks went slightly further than the audit asked: F4 compares every warning's option name instead of only a count, and F10 reports which load failed.

The first cycle left two items open, and the operator asked for both in a Level 1 rework:

- A registered scope builder that returns a bare `nil` now has its own example. A planted fault showed that no other example covered it.
- `README.md` said `excluded_globs` patterns are compared with "the full source path on disk". That is true for posts and collection documents, but for pages `page.path` is relative (`about.md`). The list now says so.

Still open: with `collections_dir` set, Jekyll makes post and collection source paths relative to that directory, so the README's "source path from the site root" is inexact in that setup.

## Plan Accuracy

The sequence and file list held. The audit's remediations for F19 and F29 would have failed CI if applied as plain deletions. Testing them with Mutant before asking the operator to approve the scope turned that into an early decision instead of a build failure. Preflight usefully pointed out two examples that were already at the length limit and the F12 near-duplicate.

## Build & QA Observations

The build was clean, and QA passed with no required changes. One planted fault (F13) first failed to run because of an escaping mistake. The checker reported "no example matched" as an error, so it could not be mistaken for a pass.

## Insights

### Technical
- Mutant is a good test of whether an "over-specified" or "vacuous" example can go. Both examples that the audit suggested deleting were the only thing killing a mutant.
- `Jekyll::Page#path` is relative to the source, and `Jekyll::Document#path` is absolute.

### Process
- Run the old and new example against the same planted fault. It confirms the audit finding and proves the fix in one step, and 15 faults took a few seconds in parallel scratch copies.

### Million-Dollar Question

Nothing notable. The suite's structure was sound, and the findings were local.
