---
task_id: issue-24
date: 2026-12-25
complexity_level: 2
---

# Reflection: Clean `llms.txt` notes

## Summary

Excerpt notes now Liquid-render through `Body.render` with the same rules as sidecar bodies, and every note is stripped of leading and trailing whitespace. QA passed; the implementation matches the Level 2 plan and the issue #24 acceptance criteria.

## Requirements vs Outcome

Every acceptance criterion landed: excerpt Liquid renders (including `render_with_liquid: false`), notes are stripped, source order stays `description` then excerpt then no note, newlines still become spaces, Markdown stays Markdown, and the generator fixtures that expected a trailing space were updated. `description` is stripped and is not Liquid-rendered, which the plan chose and the issue did not ask to change. No requirement was dropped or added.

## Plan Accuracy

The sequence held: share Body's Liquid path, then render excerpt notes and strip, then document the README contract. The plan correctly named that `summary_spec.rb` doubles cannot host excerpt Liquid, that the failing generator example must be a post, and that rendering `item.content` would pull later paragraphs into the note. The surprise was small: preflight named an `excerpt_source` double that is not in the current spec; the excerpt-backed doubles that were present still needed real `build_site` documents, which unit 2 already required.

## Build & QA Observations

Build was clean. `Body.call` now delegates to `Body.render`; `Summary.excerpt_text` renders the excerpt string only. QA found no blocking issues and made no implementation edits. Mechanical checks during QA: 171 examples, 0 failures; RuboCop clean.

## Insights

### Technical

- Jekyll 4.4 `render_with_liquid?` is `has_liquid_construct?(content)` on `item.content`, not on the string passed to `Body.render`. A `Body.render` example must put Liquid in the document body even when it renders a different caller-supplied string, or Liquid never runs.
- Excerpt Liquid is safe on that check because Jekyll's excerpt is taken from the same body. A later caller that renders a string other than `item.content` must still satisfy the body's Liquid check.
- Double rendering (excerpt note plus sidecar body) remains the accepted cost; it mirrors Jekyll's own excerpt model.

### Process

- Preflight advisories that name a specific fixture should be checked against the current spec file before build. The named `excerpt_source` double was already gone; the convert-to-`build_site` instruction still applied to the doubles that remained.

### Million-Dollar Question

Sharing one Liquid path for bodies and excerpt notes is the design that would have been chosen from the start. Rendering the sidecar body once and slicing the first paragraph out of that text would couple notes to body conversion and would not match Jekyll's excerpt, which is taken from source. The current split is the elegant fit.
