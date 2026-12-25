# Active Context

**Current Task:** issue-20 — skip documents Jekyll does not write
**Phase:** COMPLEXITY-ANALYSIS - COMPLETE
**Complexity:** Level 1

## What Was Done

Issue #20 is open, valid, and still reproduces on `main` / `fix/issue-20`. Complexity is Level 1: a bug in census selection, isolated to one component. `Census` includes every document from an `include_paths` collection. `ScopeBuilder` already skips unwritable collections for collection scopes, but root indexes, sidecars, corpora, category scopes, and custom scopes still receive those census entries.

## Next Step

Load the Level 1 workflow and run the Level 1 build phase.
