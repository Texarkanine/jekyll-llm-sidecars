# Active Context

## Current Task: issue-23 rework — preserve reserved href encodings
**Phase:** QA - COMPLETE (PASS)

## What Was Done
- Rebased onto `origin/main`.
- Added a generator example that fails when `%3F` becomes a query `?` in public hrefs.
- Replaced unescape-then-`escape_path` with `href_path`, which keeps reserved encodings and still escapes spaces and non-ASCII.
- Suite, RuboCop, and mutant on rewritten subjects are green.
- QA passed with one non-blocking advisory on combining the two `token` branches in `#href_path`.

## Next Step
- Level 1 rework of a Level 2 task is complete. Run `/niko-archive` to archive the whole task.
