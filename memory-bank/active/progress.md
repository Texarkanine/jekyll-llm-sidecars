# Progress

Stop publishing pages and documents that Jekyll does not write. Census currently includes every document from an `include_paths` collection, so an `output: false` collection listed there leaks sidecars, `llms.txt` lines, and `llms-full.txt` text. Skip those documents, warn once when `include_paths` names such a collection, and leave written pages, posts, and collections unchanged.

**Complexity:** Level 1

## 2026-12-25 - COMPLEXITY-ANALYSIS - COMPLETE

* Work completed
    - Confirmed issue #20 is open and still reproduces on this branch
    - Classified the task as Level 1
* Decisions made
    - Treat the GitHub issue as the approved brief
    - Level 1 because this is a bug in census selection, isolated to one component
* Insights
    - `ScopeBuilder#collection_scopes` already checks `collection.write?`; census does not
    - On a default Jekyll 4.4.1 site, unpublished and future documents are already absent from `site.pages` and collection docs; the leak is documents whose `write?` is false, which is the `output: false` collection case

## 2026-12-25 - BUILD - COMPLETE

* Work completed
    - Census skips documents whose `write?` is false
    - Census warns once when `include_paths` names a collection Jekyll does not write
    - Specs cover the issue repro, scoped outputs, and the warning
    - ScopeBuilder still skips an unwritable collection when a caller supplies its entries
* Decisions made
    - Filter on `item.write?` so every unpublished-write case stays out of every output
    - Warn from census, keyed by unique include names, because that is where `include_paths` is read
    - Drop a `pages` skip in the warning loop: Jekyll has no `pages` collection, so a missing collection already skips
* Insights
    - After census stopped selecting unwritable documents, ScopeBuilder's `collection.write?` check needed a direct-entry spec or Mutant could no longer observe it
    - Full-suite Mutant still reports pre-existing survivors outside Census; Census itself is 297/297

## 2026-12-25 - QA - COMPLETE

* Work completed
    - Reviewed `Census`, `spec/census_spec.rb`, `spec/generator_spec.rb`, `spec/scope_spec.rb`, and `README.md` against `projectbrief.md` and `systemPatterns.md`
    - Independently verified RSpec (165 examples, 0 failures, 100% line coverage), RuboCop (0 offenses), and Mutant on `Census*` and `ScopeBuilder*` (0 alive in `Census*` and `ScopeBuilder#collection_scopes`; 1 pre-existing unrelated survivor in `ScopeBuilder#category_names`)
    - Recorded `PASS` in `memory-bank/active/.qa-validation-status`
* Findings
    - No blocking semantic issues; implementation is minimal, follows the `Hooks.write` warning pattern, restores global `scope_builders` in specs, and meets all acceptance criteria
    - Non-blocking advisories: optional `README.md` Troubleshooting bullet for `output: false` collections; minor overlap between the two unwritable-collection specs in `spec/scope_spec.rb`


