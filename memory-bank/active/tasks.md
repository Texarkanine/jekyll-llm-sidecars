# Current Task: slobac-audit-fixes (rework)

**Complexity:** Level 1

- [x] Correct the `excluded_globs` path list in `README.md` (`fix(docs)` commit)
    - What was wrong: the list said patterns are compared with "the full source path on disk". `Census#candidate_paths` uses `page.path`, which Jekyll makes absolute for posts and collection documents but relative to the source for pages.
    - Checked by running the census with absolute and relative globs against a page, a post, and a collection document.
    - No test: this is README prose.
- [x] Add an example for a registered scope builder that returns a bare `nil`
    - File: `spec/scope_spec.rb`, "adds no scope when a registered builder returns nil"
    - The behavior already worked. With `Array(result)` replaced in a scratch copy so that bare `nil` breaks, only this example fails.
- [ ] QA
