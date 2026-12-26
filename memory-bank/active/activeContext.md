# Active Context

**Current Task:** issue-20 — skip documents Jekyll does not write
**Phase:** LEVEL 1 COMPLETE
**Complexity:** Level 1

## What Was Done

Census now skips any page or document whose `write?` is false and logs one `Jekyll LLM Sidecars:` warning per listed collection that Jekyll does not write. The issue repro no longer writes `_site/notes/secret.md`, and `llms.txt` / `llms-full.txt` omit the private note. Pages, posts, and `output: true` collections still publish.

RSpec: 165 examples, 0 failures, 100% line coverage. RuboCop: no offenses. Census mutant: 297/297 kills.

## Next Step

Level 1 task complete. `memory-bank/active/` stays until the operator cleans it up.
