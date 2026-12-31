# Progress

Update `llms-full.txt` to open with the matching `llms.txt` scope header, format each page block with its shared sidecar header, a `Source: <url>` paragraph using the HTML page URL, and its rendered body, end with a single newline, compute each page header once from `entry.summary`, and document the new format in `README.md` and `memory-bank/`.

**Complexity:** Level 2

## 2026-12-30 - COMPLEXITY-ANALYSIS - COMPLETE

* Work completed
    - Verified GitHub issue #25 against `main` and confirmed it is unimplemented.
    - Classified task as Level 2 (Simple Enhancement), matching prior `sidecar-preamble` work.
    - Initialized `memory-bank/active/` files (`projectbrief.md`, `activeContext.md`, `tasks.md`, `progress.md`).
* Decisions made
    - Treat issue #25 description as approved intent per operator instructions.
* Insights
    - `Entry` already uses lazy computer-injected slots (`summary`, `body`); adding a `preamble` slot fits the established pattern cleanly and avoids recomputing `Summary.line` or re-running `Preamble.call` across sidecar and corpus renders.
