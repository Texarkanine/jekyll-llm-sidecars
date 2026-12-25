# Active Context

* **Current Task:** Clean `llms.txt` notes (issue #24)
* **Phase:** COMPLEXITY-ANALYSIS - COMPLETE
* **Complexity:** Level 2

## What Was Done

Classified issue #24 as Level 2. It is a bug: excerpt notes leak raw Liquid and keep a trailing space. The fix spans `Summary` (notes), `Body` (Liquid context and `render_with_liquid`), generator and summary specs, and the README notes contract. That is more than a single-component Level 1 patch, and it does not need a Level 3 architecture pass.

Issue #24 is still open and still reproduces on `main`. Not `CLOSE_CANDIDATE`. Not `DEFERRED`.

## Next Step

Load the Level 2 workflow and run the plan phase.
