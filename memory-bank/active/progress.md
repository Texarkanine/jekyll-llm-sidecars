# Progress

Write sidecars to decoded destination paths so escaped URLs resolve, keep public links escaped, detect occupation of those decoded paths, and keep per-build sidecar state in one object.

**Complexity:** Level 2

## 2026-12-25 - COMPLEXITY-ANALYSIS - COMPLETE

* Work completed
    - Confirmed issue #23 is still open and reproduces on the current branch
    - Recorded the approved issue as the project brief
    - Classified the task as Level 2
* Decisions made
    - Level 2: bug fix plus contained consolidation across the plugin's generate/write/clean path; the issue already specifies the destination, link, occupation, and state contracts
* Insights
    - `Manifest#sidecar_path` currently uses `item.url` as-is, so escaped URLs become escaped destination files
    - Occupation is computed twice (`Generator#site_destinations` and `Hooks.site_destinations`), and per-build state is split between `JekyllLlmSidecars.current_destinations` and `site.instance_variable_set(:@llm_sidecars, ...)`

## 2026-12-25 - PLAN - COMPLETE

* Work completed
    - Wrote the Level 2 TDD plan in `memory-bank/active/tasks.md`
* Decisions made
    - Keep Manifest row paths and public hrefs escaped; decode with `Jekyll::URL.unescape_path` only at the destination boundary
    - Make the occupied-path decision in `Generator#generate` and let `Hooks.write` write the kept files without a second scan
    - Hold hrefs, files, and keep destinations on one module-level `BuildState` so the clean hook can read them without the site
* Insights
    - Jekyll 4.4.1 `Page#destination` already unescapes with `URL.unescape_path`; the plugin currently writes the escaped URL as a file name
    - `Jekyll::URL.unescape_path` is a no-op for plain paths such as `/about.md`

## 2026-12-25 - PREFLIGHT - COMPLETE

* Work completed
    - Validated the plan against the code; `.preflight-status` first line is `FAIL (fixable)`
* Decisions made
    - Return to planning: fix cross-step TDD ordering, two tests that cannot fail, state leaking between sites, and unescaped permalink links
* Insights
    - Jekyll escapes URL placeholders only, so a literal permalink keeps its spaces and non-ASCII characters in `item.url`

## 2026-12-25 - PLAN - COMPLETE

* Work completed
    - Revised `memory-bank/active/tasks.md` against the six preflight findings
* Decisions made
    - Escape public hrefs with `Jekyll::URL.escape_path(Jekyll::URL.unescape_path(path))` so permalink literals are covered
    - Observe keep with `generate` plus `cleanup`, not a full `process`
    - Detect decoded occupation with a separate occupant page at `permalink: /café.md`
    - Clear module `BuildState` on `:site, :after_reset`
    - Store hrefs plus a hash of absolute decoded destination to content; the keep list is that hash's keys
* Insights
    - A `café.md` page whose own permalink is `/café.md` is already treated as occupied on current code
    - Permalink `/my café/` currently writes `_site/my café/index.md` and links the unescaped URL

## 2026-12-25 - PREFLIGHT - COMPLETE

* Work completed
    - Validated the revised plan against the code; `.preflight-status` first line is `FAIL (fixable)`
* Decisions made
    - Return to planning for one test recipe: the removed-source rebuild example needs `site.reset` and `site.read` before `generate`
* Insights
    - `Jekyll::Site#generate` does not re-read source, so a deleted page stays in `site.pages` until reset and read

## 2026-12-25 - PLAN - COMPLETE

* Work completed
    - Revised the removed-source rebuild recipe, red-test wording, and href escaping location
* Decisions made
    - Escape every public href path in `Generator#absolute`, including HTML and occupied-page fallbacks
    - Removed-source rebuild runs `site.reset`, `site.read`, `site.generate`, and `site.cleanup`
* Insights
    - After write-path decode, generate-time occupation is still observable through the alternate tag and the source page's index link

## 2026-12-25 - PREFLIGHT - COMPLETE

* Work completed
    - Validated the third plan revision against the code; `.preflight-status` first line is `FAIL (fixable)`
* Decisions made
    - Return to planning for one missing test: escaping of fallback page URLs (HTML or occupied pages)
* Insights
    - `Jekyll::URL.escape_path` leaves `?` unescaped, so unescape-then-escape turns a literal `%3F` into `?`

## 2026-12-25 - PLAN - COMPLETE

* Work completed
    - Added the fallback HTML link example and tightened occupied-path and state-reset observers
* Decisions made
    - Observe fallback escaping with `two.html` at `permalink: /a b.html`
    - Assert the café source index entry by link text and URL together
    - Treat a permalink containing `%3F` as out of scope
* Insights
    - After href escaping, the occupant index entry also ends in `/caf%C3%A9.md`, so a whole-file exclusion cannot pass

## 2026-12-25 - PREFLIGHT - COMPLETE

* Work completed
    - Validated the fourth plan revision against the code; `.preflight-status` first line is `PASS WITH ADVISORY`
* Decisions made
    - Proceed to build with the plan unchanged; the advisories are optional
* Insights
    - A scratch run of steps 1-5 passed the existing suite and the planned examples

## 2026-12-25 - BUILD - COMPLETE

* Work completed
    - Implemented decoded sidecar destinations, escaped public hrefs, one occupation decision, and one module-level `BuildState`
    - Full suite: 169 examples, 0 failures, 100% line coverage; RuboCop clean
    - Mutant on rewritten subjects: `Generator#generate`, `Generator#site_destinations`, `Generator#destination_path`, `Generator#absolute`, `Hooks.*`, and `BuildState` at 100%
* Decisions made
    - Store decoded absolute destinations in `BuildState.files`; hooks write those keys and do not decode again
    - Keep occupation observers in `spec/generator_spec.rb` under `#generate` so Mutant can kill generate mutations
    - Ignore Mutant `send{selector=destination}` because Jekyll 4 `in_dest_dir` ignores the dest argument
* Insights
    - Mutant selects `Generator#generate` from `spec/generator_spec.rb` `#generate` examples only; hooks examples do not kill that subject
    - Fourteen Mutant survivors in Body, Preamble, Scope, ScopeBuilder, and `Generator#corpus_text` already exist on pre-build HEAD

## 2026-12-25 - QA - COMPLETE

* Work completed
    - Completed semantic review of the implementation, specs, config, and docs against `projectbrief.md`, `tasks.md`, and `systemPatterns.md`
    - Verified `bundle exec rspec` (169 examples, 0 failures, 100% line coverage), `bundle exec rubocop` (29 files, 0 offenses), and `bundle exec mutant run` on all 9 rewritten subjects (456/456 killed, 100% coverage)
    - Recorded `PASS` in `memory-bank/active/.qa-validation-status`
* Decisions made
    - PASS WITH ADVISORY: all requirements and acceptance criteria are met with no blocking defects
* Insights
    - Non-blocking advisories noted: unused `_site` parameter and stale `@param site` comment on `Hooks.write`, inline `<head>` regex in `spec/hooks_spec.rb:214` bypassing the `head` helper, broad `send{selector=destination}` Mutant ignore in `config/mutant.yml` (structurally valid per Jekyll 4 `in_dest_dir`), and the standalone comment in `Generator#site_destinations`

## 2026-12-25 - REFLECT - COMPLETE

* Work completed
    - Wrote `memory-bank/active/reflection/reflection-issue-23.md`
    - Recorded the URL-form versus decoded-destination path-layer contract in `memory-bank/systemPatterns.md`
* Decisions made
    - Reflection is complete; next phase is archive
    - Left `productContext.md` and `techContext.md` unchanged: the product picture and test-process pointers still hold
* Insights
    - Jekyll URL space and destination space are different layers; generate is the translation point that shipped, and a row that stored both `url` and `dest` would have been the foundational shape
    - Preflight's four plan revisions were tests that could not fail; after that, build and QA needed no rework
