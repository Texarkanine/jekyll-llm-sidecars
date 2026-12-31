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

## 2026-12-30 - PLAN - COMPLETE

* Work completed
    - Completed Level 2 Test Plan (13 behaviors + edge cases) and 3-unit TDD Implementation Plan in `memory-bank/active/tasks.md`.
    - Completed Challenges & Mitigations, Pre-Mortem, and Technology Validation.
    - Updated `memory-bank/active/activeContext.md` to `PLAN - COMPLETE`.
* Decisions made
    - Add required `preamble_computer:` to `Entry.new` and lazy `Entry#preamble` slot; update `Preamble.call(entry)` to read `entry.summary.name` and `entry.item`.
    - Extract `Generator#scope_header_blocks(scope)` shared between `index_text` and `corpus_text`.
    - Return `header` without `\n\n` when a corpus page body is empty after stripping trailing newlines.
* Insights
    - Grouping `Entry#preamble`, `Preamble.call(entry)`, `Census` wiring, and `Generator#render_row` `:sidecar` into Unit 1 avoids backtracking and keeps the entire suite green between units.

## 2026-12-30 - PREFLIGHT - COMPLETE

* Work completed
    - Ran Level 2 preflight checks (TDD encoding, conventions, dependency impact, conflicts, completeness). `.preflight-status` first line: `PASS WITH ADVISORY`.
* Decisions made
    - No plan edits; no TDD step swaps or strikes were needed.
* Insights
    - Jekyll's front-matter regex consumes blank lines after the closing `---`, so `item.content` has no leading newlines and stripping only trailing newlines in `corpus_block` is sufficient.
    - Advisories: record superseding SumMem notes for the old H2-per-page corpus format, refresh the `Entry`/`Preamble` class comments, keep the `index_text` refactor minimal, and optionally derive `Entry#preamble` without an injected computer.
