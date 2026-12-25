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
