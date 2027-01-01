# Task: slobac-audit-fixes

* Task ID: slobac-audit-fixes
* Complexity: Level 2
* Type: test-suite correction

Fix the 35 findings in `.slobac/2026-12-31T20-35-02/audit.md` (finding numbers are written `F<n>`). `projectbrief.md` records the operator's decisions where the audit offered choices.


## Test Plan (TDD)

### Behaviors to Verify

One library behavior changes (F19):

- Absent `liquid` config: `Body.call(page)` on a site whose config has no `liquid` key → `KeyError` with `key == "liquid"` (today: an accidental `NoMethodError` on nil)
- Edge case, unchanged: `strict_filters` or `strict_variables` missing inside `liquid` → still renders
- Edge case, unchanged: blank excerpt → nil notes and no `Body.render` call (F29 adds documentation only)

Every other unit changes tests only. Each strengthened assertion must be shown to fail against a planted fault (unit 9):

- F3: a generated file added to `site.static_files` → example fails
- F7, F8: the built file is missing, so the helper reports the missing-file error → examples fail
- F9: `require "jekyll-llm-sidecars"` no longer loads `VERSION` → example fails
- F10: `jekyll/llm_sidecars` exists but its own require fails → example fails
- F12: the census reads the collection through `each` → example fails
- F16: both warnings name the same option → example fails
- F18: `Manifest` skips posts → example fails
- F26: an empty collection stops the later ones → example fails
- F27: the collection scope holds a copy of the Entry → example fails
- F4 (added after preflight): every removed-key warning names the same option → example fails
- F13 (added after preflight): the glob is compared with the sidecar path instead of the source path → example fails
- F30, F31: a page whose sidecar was skipped still gets an alternate link → examples fail

### Test Infrastructure

- Framework: RSpec, with SimpleCov, RuboCop, and Mutant 0.17
- Test location: `spec/`
- Conventions: one `<class>_spec.rb` per class, `describe "#method"` or `".method"` groups, shared helpers in `spec/support/`
- RuboCop limits that matter here: `RSpec/ExampleLength` 20, `RSpec/MultipleExpectations` 8, line length 120
- New test files: none

## Implementation Plan

### ✅ 1. Declared error for an absent `liquid` config (F19) — executable

- Files: `spec/body_spec.rb`, `lib/jekyll-llm-sidecars/body.rb`

1. Stub tests: none needed; the example "raises when the liquid config is absent" exists.
2. Stub interface: none; no signature changes.
3. Write tests and run red: change that example to expect `KeyError` with `key` equal to `"liquid"`, and run it. It must fail with `NoMethodError`.
4. Write code and run green: in `Body.render_liquid`, change `config["liquid"]` to `config.fetch("liquid")`.

### ✅ 2. `spec/body_spec.rb` and hook helper (F20, F21) — test-only

- Files: `spec/body_spec.rb`, `spec/support/site_fixtures.rb`

1. F20: add `SiteFixtures#with_jekyll_hook(owner, event, hook)`, which registers, yields, and removes the hook in `ensure`. It becomes the only place that touches `Jekyll::Hooks`' private registry. Use it in "lets a pre_render rewrite reach HTML while the sidecar keeps the fence". Both output assertions stay the same.
2. F21: rename to "renders the page's own content through Liquid" and drop the history comment. Move the example unchanged from `describe ".render"` to `describe ".call"`, because its subject is `.call`.

### ✅ 3. `spec/hooks_spec.rb` and its duplicates in `spec/generator_spec.rb` (F2, F5, F6, F30, F31, F32) — test-only

- Files: `spec/hooks_spec.rb`, `spec/generator_spec.rb`

1. F30: in the generator example "warns and leaves a decoded sidecar path occupied by another page", add the layout fixture, `not_to include("Café body.")` for the occupant, and a check that `café.html`'s head has no `text/markdown`. Then delete the hooks copy.
2. F31: in the generator example "warns and leaves a page that already occupies the sidecar path", add the layout fixture, `include("<html>")`, and `not_to include("text/markdown")`. Then delete the hooks copy. Keep that copy's `not_to include("about.md.md")` check only if the exact link check does not already cover it.
3. F2, F32: delete the generator example "writes llms.txt into the destination".
4. F6: replace `JekyllLlmSidecars.build_state = nil` with `site.reset`.
5. F5: split the hooks examples into `describe "site post_render"` (links), `describe "clean on_obsolete"` (cleanup survivors), and `describe "site post_write"` (file writes). Move them with no assertion changes.

### ✅ 4. `spec/generator_spec.rb`, remaining findings (F1, F3, F4, F33, F34, F35) — test-only

- Files: `spec/generator_spec.rb`

1. F1: rename to "trims trailing newlines from the site title and description in llms-full.txt and llms.txt".
2. F3: replace both checks with an exact comparison of `static_files` paths, and rename to "adds no generated files to site.static_files".
3. F4: derive the count as `legacy.size + 1`, with a comment for the extra front matter warning, and compare the option names in the messages with `legacy.keys`.
4. F33, F34, F35: delete the three duplicate examples.

### ✅ 5. `spec/census_spec.rb` (F11, F12, F13, F14, F15) — test-only

- Files: `spec/census_spec.rb`

1. F11: delete the file-level hook and its config key. In the example that used it, swap in the `Jekyll::Page` subclass between `build_site` and `census_for`.
2. F12: assert that the census logs no warning at all and selects the expected paths. Rename to "logs no warning for a default site".
3. F13: rename to "drops a document when a glob matches its source path from the site root", and give `about.md` a permalink so its source and sidecar paths differ. Rename the next example to "drops a document when a glob matches page.path".
4. F14, F15: rename to "drops a directory index when the glob is /dir/**/*" and "drops a page directly inside the directory when the glob is /dir/**/*".

### ✅ 6. `configuration`, `manifest`, `entry`, `preamble` specs (F16, F17, F18, F22, F23, F24) — test-only

- Files: `spec/configuration_spec.rb`, `spec/manifest_spec.rb`, `spec/entry_spec.rb`, `spec/preamble_spec.rb`

1. F16: compare the full list of two warnings.
2. F17: rename to "ignores settings under a top-level llms_txt block".
3. F18: add a `contain_exactly` check of all four sidecar paths, and keep the Baz and Slash checks.
4. F22: rename to "runs the body computer once and returns that slot on every read".
5. F23: rename to "emits only the title H1 and date when the body starts with the same H1".
6. F24: delete the `not_to receive(:line)` check, rename to "takes the title from entry.summary", and correct its comment.

### ✅ 7. `spec/scope_spec.rb` (F25, F26, F27, F28) — test-only

- Files: `spec/scope_spec.rb`

1. F25: rename to "breaks an epoch tie by path when the dated document has the earlier path".
2. F26: set the `drafts` collection to `output: true`, so it is writeable but empty.
3. F27: add a writeable `garden` collection whose document has the `record` category, include it in `included_collections`, and assert that the category, collection, and registered scopes hold the same Entry object.
4. F28: rename to "ignores a nil inside the array a registered builder returns".

### ✅ 8. `summary`, `readme`, `version` specs (F7, F8, F9, F10, F29) — test-only, plus one doc comment

- Files: `spec/summary_spec.rb`, `spec/readme_spec.rb`, `spec/version_spec.rb`, `lib/jekyll-llm-sidecars/summary.rb`

1. F29: document on `Summary.line` that a blank excerpt is not rendered. Keep the example and its focused interaction check.
2. F7, F8: check the full phrase that identifies the failure ("README block `<marker>` differs from <path>" and "README block `<marker>` snippet not found in <path>") as one string each.
3. F9: in the child process, after the require, check that `VERSION` is a valid gem version and that `Jekyll::LlmSidecars` is undefined. Delete the in-process example.
4. F10: in the child process, rescue `LoadError` and check that `error.path` is `jekyll/llm_sidecars`.

### ✅ 9. Prove the strengthened assertions — verification, no repo changes

- Files: none in the repo; scratch copies only

1. In a scratch copy per fault, plant each fault from "Behaviors to Verify" and run the matching example. Each must fail for the intended reason.
2. In the repo, run the full suite with enforced coverage, RuboCop, and the full Mutant run.

## Technology Validation

No new technology - validation not required

## Dependencies

- None added

## Challenges & Mitigations

- Mutant picks examples by the start of their full description, so moving, renaming, or deleting examples can drop a kill: the full Mutant run in unit 9 is the gate. If a mutant survives, strengthen the example that owns the behavior, and do not add an ignore.
- Folding fixtures into the two generator examples can exceed `RSpec/ExampleLength` 20: tighten the example, and do not raise the limit.
- F12's stronger check could expose a real warning for a default site: if so, stop and report it, because it would be a product bug.

## Pre-Mortem

- The suite is green but a "strengthened" test still cannot fail: unit 9 plants a fault for each one.
- A rename replaces one inaccurate title with another: read each new title against its body, and against its `describe` group, before finishing the unit.
- A deletion drops a check that only the duplicate had: units 3 and 4 move those checks first, and name each one.

## Status

- [x] Initialization complete
- [x] Test planning complete (TDD)
- [x] Implementation plan complete
- [x] Technology validation complete
- [x] Pre-Mortem complete
- [x] Preflight
- [x] Build
- [x] QA

## QA Results

PASS (2026-12-31). Details are in `.qa-validation-status`.

- QA re-ran the suite with enforced coverage (273 examples, 100%), RuboCop (clean), and Mutant (3493/3493 killed).
- All 35 findings map to a change in the diff. No KISS, DRY, YAGNI, completeness, regression, integrity, or documentation finding blocks.
- QA did not plant the 15 faults again.
- Advisories: no example for a builder that returns a bare `nil` (F28 gap, outside the 35); terse registered scope in the F27 example; all commits are `chore:` although `body.rb` changes an error class; re-running the SLOBAC audit is still open.
