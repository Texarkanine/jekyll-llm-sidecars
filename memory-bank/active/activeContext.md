# Active Context

## Current Task: Sidecar paths for escaped URLs (issue #23)
**Phase:** PREFLIGHT - COMPLETE (FAIL (fixable))

## What Was Done
- Confirmed the bug still reproduces on this branch
- Classified the task as Level 2
- Wrote a TDD plan: decode sidecar destinations with `Jekyll::URL.unescape_path`, keep escaped public links, decide occupation once in generate, and store hrefs/files/keep-paths on one module-level `BuildState`

## Next Step
- Run Level 2 preflight on the plan in `memory-bank/active/tasks.md`
