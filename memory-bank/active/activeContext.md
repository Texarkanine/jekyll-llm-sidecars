# Active Context

## Current Task: slobac-audit-fixes (rework 2)
**Phase:** QA - COMPLETE (PASS)

## What Was Done
- `README.md`: corrected four statements, in three `fix(docs)` commits. After QA, a fourth commit (`ca4e600`) added that archive permalinks must end in `/` (QA advisory).
- `spec/readme_spec.rb`: the custom-scopes spec expects the jekyll-archives default directory, and a new example covers `permalinks.tag` and `slug_mode`.
- The full test suite, line coverage, RuboCop, and Mutant all pass.

## Next Step
- Operator runs `/niko-archive` to finalize.
- Open: with jekyll-archives enabled, a permalink without a trailing `/` stops the build with `Errno::EEXIST`. Library behavior, older than this branch, not changed.
