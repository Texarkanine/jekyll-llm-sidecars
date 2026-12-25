# Progress

Render excerpt Liquid in `llms.txt` notes with the same rules as sidecar bodies, and strip leading and trailing whitespace from every note.

**Complexity:** Level 2

## 2026-12-25 - COMPLEXITY ANALYSIS - COMPLETE

* Work completed
    - Confirmed issue #24 is open and still reproduces on `main`
    - Classified the task as Level 2
    - Wrote `projectbrief.md`, `activeContext.md`, `tasks.md`, and `progress.md`
* Decisions made
    - Level 2: notes live in `Summary`, Liquid rules live in `Body`, and the README is the output contract
    - Intent is the approved issue #24 definition
* Insights
    - `Summary.notes` turns excerpt newlines into spaces and leaves the trailing space
    - `spec/generator_spec.rb` currently expects that trailing space
    - Pages without `description` often have no excerpt, so the Liquid leak shows up on posts and excerpted collections
