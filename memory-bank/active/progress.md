# Progress

Rework PR #34 so public hrefs keep reserved encodings such as `%3F` while still escaping raw spaces and non-ASCII characters.

**Complexity:** Level 1

## 2026-12-25 - COMPLEXITY-ANALYSIS - COMPLETE

* Work completed
    - Rebased `fix/issue-23` onto `origin/main`
    - Recorded the PR #34 review finding as the rework brief
    - Classified the rework as Level 1
* Decisions made
    - The finding is a localized bug in `Generator#absolute`, not a new architecture change
    - Destination decoding stays as shipped; only public href escaping changes
* Insights
    - `Jekyll::URL.escape_path(Jekyll::URL.unescape_path("/a%3Fb/"))` yields `/a?b/` because `escape_path` leaves `?` unescaped
