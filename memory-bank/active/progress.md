# Progress

Make every URL the plugin writes match Jekyll's `absolute_url` filter, including irregular `baseurl` values, while keeping root-relative links when `url` is unset and keeping escaped path characters escaped.

**Complexity:** Level 1

## 2026-12-30 - COMPLEXITY-ANALYSIS - COMPLETE

* Work completed
    - Confirmed issue #21 is still open and reproducible on `origin/main`.
    - Classified the task as Level 1.
* Decisions made
    - Treat the GitHub issue description as the approved user story.
    - Level 1 because this is a bug fix isolated to `Generator#absolute`.
* Insights
    - Existing specs already cover a regular `/blog` baseurl, missing baseurl, missing url, and escaped paths. They do not cover `blog` or `/blog/`.
