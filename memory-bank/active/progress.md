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

## 2026-12-25 - PLAN - COMPLETE

* Work completed
    - Wrote the Level 2 TDD plan in `tasks.md`
    - Mapped excerpt Liquid, `render_with_liquid: false`, strip, and generator index updates to existing specs
* Decisions made
    - Share Body's Liquid path as `Body.render(item, content)` so excerpt notes use the same context and rules as sidecar bodies
    - Render the excerpt string, not `item.content`
    - Strip `description` notes; do not Liquid-render them
* Insights
    - `summary_spec.rb` doubles cannot host excerpt Liquid examples
    - The generator pages named Liquid and Frozen currently have no notes, so the required failing spec must be a post
