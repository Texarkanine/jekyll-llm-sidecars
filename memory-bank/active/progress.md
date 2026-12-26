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

## 2026-12-25 - BUILD - COMPLETE

* Work completed
    - Added a generator example for `permalink: /a%3Fb/` that asserts the decoded sidecar file and `%3F` public hrefs
    - Replaced the unescape-then-escape href round-trip with `Generator#href_path`
    - Recorded in `systemPatterns.md` that href escaping keeps reserved encodings
* Decisions made
    - Href escaping preserves existing `%HH` sequences instead of decoding and re-encoding the path
    - Destination decoding is unchanged
* Insights
    - `Jekyll::URL.escape_path` cannot be used after unescape when the path may contain reserved encodings such as `%3F`
    - Full-suite mutant survivors sit in files this rework did not change and that match `origin/main`

## 2026-12-25 - QA - COMPLETE

* Work completed
    - Reviewed the href rework against the brief: PASS
    - Re-ran the suite, RuboCop, and mutant on `#href_path` and `#absolute`
* Decisions made
    - The duplicate `token` branches in `#href_path` are advisory and do not require another build
* Insights
    - A raw `?` in a permalink now publishes as `%3F`, which matches the decoded destination file name

## 2026-12-25 - REFLECT - COMPLETE

* Work completed
    - Wrote `memory-bank/active/reflection/reflection-issue-23.md` for the original Level 2 cycle
    - Wrote `memory-bank/active/reflection/reflection-issue-23-rework.md` for the Level 1 href rework
* Decisions made
    - Reflection is complete; next phase is archive of the whole task
* Insights
    - Href escaping must keep reserved encodings such as `%3F`; unescape-then-`escape_path` turns those into query URLs
    - The original cycle treated a permalink containing `%3F` as out of scope; the rework brought that case into the public-href contract
