# Reflection: issue-23 rework

## What Was Built

Public hrefs now keep reserved encodings such as `%3F`. A permalink `/a%3Fb/` still writes `_site/a?b/index.md`, and `llms.txt` plus the alternate tag keep `https://example.com/a%3Fb/index.md`. Raw spaces and non-ASCII characters are still escaped. Destination decoding is unchanged. QA passed.

## Key Decisions

- Replace unescape-then-`escape_path` with `Generator#href_path`, which preserves existing `%HH` sequences and encodes remaining unsafe characters.
- Keep destination decoding on `URL.unescape_path`.
- Classify the rework as Level 1: a localized href bug after the original Level 2 task.

## Friction

- The branch was rebased onto `origin/main` after PRs #31 and #32 merged, so the remote PR branch needs a force-with-lease push.
- QA left one non-blocking advisory: the two `token` branches in `#href_path` could be one condition.
