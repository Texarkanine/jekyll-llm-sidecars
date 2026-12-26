# Task: Clean `llms.txt` notes

* Task ID: issue-24
* Complexity: Level 2
* Type: bug fix

Render excerpt Liquid in `llms.txt` notes with the same context and rules as sidecar bodies, and strip leading and trailing whitespace from every note. Keep the existing note sources: `description`, then excerpt, then no note. Line breaks still become spaces. Markdown in the excerpt stays Markdown.

## Test Plan (TDD)

### Behaviors to Verify

- Excerpt Liquid: a post with no `description` and `{{ site.title }}` in the first paragraph → the index note shows the rendered site title, not the Liquid source
- Excerpt tags: a post excerpt that uses `{% post_url %}` or `{% link %}` → the note shows the rendered URL text
- Frozen excerpt: the same Liquid post with `render_with_liquid: false` → the note keeps the Liquid as written
- Excerpt trailing newline: a post whose excerpt ends in a newline → the note has no trailing space
- Description whitespace: `description` with leading or trailing whitespace → the note is stripped
- Description still wins: a non-blank `description` plus an excerpt that contains Liquid → the note is the stripped description, and the excerpt is unused
- Blank description: whitespace-only `description` → fall through to the excerpt, then apply excerpt rendering and strip
- Line breaks: newlines in `description` or excerpt still become spaces
- Empty sources: no `description` and no excerpt, or both blank after strip → no `: notes` part
- Markdown stays: `*emphasis*` in the excerpt remains `*emphasis*`
- Include HTML: a Liquid include in the first paragraph that produces HTML → the note shows that HTML
- Existing fixtures: `spec/generator_spec.rb` root, category, and garden indexes expect excerpt notes with no trailing space
- Sidecar body unchanged: Liquid rendering of sidecar bodies and `render_with_liquid: false` on bodies still match current `body_spec.rb` behavior

### Test Infrastructure

- Framework: RSpec (`bundle exec rspec`)
- Test location: `spec/`
- Conventions: `spec/summary_spec.rb` covers `Summary.line`; `spec/generator_spec.rb` covers built `llms.txt`; `spec/body_spec.rb` covers Liquid body rendering; real sites use `SiteFixtures#build_site` / `#process_site`
- New test files: none

## Implementation Plan

### 1. Shared Liquid render for a string — executable

- Files: `lib/jekyll-llm-sidecars/body.rb`, `spec/body_spec.rb`

1. Stub tests: add empty examples in `spec/body_spec.rb` for rendering a caller-supplied string with the page Liquid context, honoring `render_with_liquid: false`, and still rendering `item.content` from `.call`
2. Stub interface: add `Body.render(item, content)` with the same Liquid payload, registers, and strict flags that `.call` already uses; keep `.call` as the body-slot entry
3. Write tests and run red: `.render` returns rendered `{{ page.title }}`; `.render` returns source when `render_with_liquid` is false; `.call` still equals `.render(item, item.content)`
4. Write code and run green: move the current `.call` Liquid path into `.render`; `.call` delegates to `.render(item, item.content)`

### 2. Excerpt notes render Liquid and every note is stripped — executable

- Files: `lib/jekyll-llm-sidecars/summary.rb`, `spec/summary_spec.rb`, `spec/generator_spec.rb`

1. Stub tests: add empty examples in `spec/summary_spec.rb` for rendered excerpt Liquid, frozen excerpt Liquid, stripped description, stripped excerpt, and omitted blank-after-strip notes; add an empty generator example for a post whose first paragraph contains `{{ site.title }}`
2. Stub interface: no new public class; `Summary.line` stays the summary computer. Excerpt text is rendered through `Body.render` before notes are collapsed and stripped
3. Write tests and run red:
   - Convert excerpt examples that need a real Jekyll item to `build_site` posts or pages, because Liquid needs `item.site` and `item.render_with_liquid?`
   - Keep title and description doubles where Liquid does not run
   - Assert `Summary.line(post).notes` for the Liquid, frozen, strip, preference, and blank cases
   - Assert `read_dest(site, "/llms.txt")` contains the rendered site title for the new post and does not contain `{{ site.title }}`
   - Change generator index expectations from `"Alpha excerpt. "` / `"Garden body.#{" "}"` to the stripped notes
4. Write code and run green: `Summary.excerpt_text` renders excerpt source with `Body.render`; `Summary.notes` collapses newlines, strips, and returns nil when nothing remains. `description` is stripped and is not Liquid-rendered

### 3. README notes contract — prose/policy

- Files: `README.md`
- No tests: prose/policy artifact

1. State that an excerpt note is Liquid-rendered with the same rules as the sidecar body, including `render_with_liquid: false`
2. State that notes are stripped of leading and trailing whitespace
3. Keep the existing source order, newline-to-space rule, and the statement that Markdown in the excerpt stays Markdown

## Technology Validation

No new technology - validation not required

## Dependencies

- Existing `Body` Liquid path (`Liquid::Template.parse` and `render!`, not `site.liquid_renderer`)
- Jekyll excerpt on posts; pages without `description` often have no excerpt, so the new generator example must be a post
- `render_with_liquid: false` already used by sidecar bodies

## Challenges & Mitigations

- `summary_spec.rb` currently uses doubles with no site: excerpt Liquid examples will use real `build_site` documents; description-only examples can stay doubles
- Rendering `item.content` instead of the excerpt would pull later paragraphs into the note: render the excerpt string only
- Liquid-rendering `description` would change front-matter notes the issue does not ask to change: strip description, do not render it
- Pages named Liquid and Frozen in `generator_spec.rb` currently have no notes because pages often lack excerpts: the failing-then-passing spec uses a post
- Strict Liquid errors already raise for sidecar bodies: excerpt notes use the same `Body.render` path, so the same errors surface at generate time

## Pre-Mortem

- The plan rendered the sidecar body and reused that text as the note: already covered by the excerpt-only challenge; the generator example asserts the first-paragraph note, not the full body
- The plan stripped notes but left Liquid unrendered: the issue's required `{{ site.title }}` post spec fails until rendering exists
- The plan updated `summary_spec.rb` and left generator trailing-space expectations: step 2 updates those index strings in the same unit
- The plan used `site.liquid_renderer` and broke the later `:pre_render` rewrite contract: reuse `Body`'s existing `Liquid::Template.parse` path

## Status

- [x] Initialization complete
- [x] Test planning complete (TDD)
- [x] Implementation plan complete
- [x] Technology validation complete
- [x] Pre-Mortem complete
- [x] Preflight
- [x] Build
- [x] QA

## QA Result (2026-12-25) — PASS

Semantic review against this plan. No implementation edits made during QA.

- KISS: PASS — `Body.render(item, content)` extracts the existing Liquid path; `.call` delegates. No new abstraction.
- DRY: PASS — excerpt notes reuse `Body.render`; no duplicated Liquid setup.
- YAGNI: PASS — no speculative code; public surface is the planned `Body.render` only.
- Completeness: PASS — all test-plan behaviors are specced (rendered `{{ site.title }}`, `{% post_url %}`, frozen excerpt, strip, preference, blank-after-strip nil, Markdown kept, include HTML, generator `{{ site.title }}` post, trailing-space fixtures updated, body behavior unchanged).
- Regression: PASS — `Body.call` remains the body-slot entry, `render_liquid` stays private, `Summary` keeps its shape; renders the excerpt string only, not `item.content`; `description` is stripped, not Liquid-rendered.
- Integrity: PASS — no hardcoded shortcuts, magic numbers, or debug artifacts; strict-Liquid errors surface through the same path as bodies.
- Documentation: PASS — README states excerpt Liquid rendering with `render_with_liquid: false`, source order, newline-to-space, strip, and Markdown-stays rules.

Mechanical verification during QA: 171 examples, 0 failures; RuboCop 29 files, no offenses.
