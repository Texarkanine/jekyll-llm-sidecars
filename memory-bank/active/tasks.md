# Current Task: slobac-audit-fixes (rework)

**Complexity:** Level 1

- [x] Correct the `excluded_globs` path list in `README.md` (`fix(docs)` commit)
    - What was wrong: the list said patterns are compared with "the full source path on disk". `Census#candidate_paths` uses `page.path`, which Jekyll makes absolute for posts and collection documents but relative to the source for pages.
    - Checked by running the census with absolute and relative globs against a page, a post, and a collection document.
    - No test: this is README prose.
- [x] Add an example for a registered scope builder that returns a bare `nil`
    - File: `spec/scope_spec.rb`, "adds no scope when a registered builder returns nil"
    - The behavior already worked. With `Array(result)` replaced in a scratch copy so that bare `nil` breaks, only this example fails.
- [x] QA: PASS (details in `.qa-validation-status`)
    - Re-ran the suite with enforced coverage, RuboCop, and the full Mutant run: all pass (274 examples, 3493/3493 killed).
    - Planted a bare-`nil` fault in a scratch copy: only the new example failed.
    - Ran the README's path rules against the census: the corrected item is right for pages, posts, and collection documents.
    - Advisory: with `collections_dir` set, the README's "source path from the site root" item is wrong for posts and collection documents. Not caused by this rework; needs an operator decision.
    - Advisory: the "returns nothing" example in `spec/scope_spec.rb` returns `[]`, and its title is now easy to confuse with the new "returns nil" example.
