# Active Context

## Current Task: issue-23 rework — preserve reserved href encodings
**Phase:** BUILD - COMPLETE

## What Was Done
- Rebased onto `origin/main`.
- Added a generator example that fails when `%3F` becomes a query `?` in public hrefs.
- Replaced unescape-then-`escape_path` with `href_path`, which keeps reserved encodings and still escapes spaces and non-ASCII.
- Suite, RuboCop, and mutant on rewritten subjects are green.

## Next Step
- Spawn Level 1 QA.
