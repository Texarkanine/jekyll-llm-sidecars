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

## 2026-12-30 - BUILD - COMPLETE

* Work completed
    - Added failing specs for irregular `baseurl` values, then made `Generator#absolute` call Jekyll's `absolute_url` filter.
    - Kept `href_path` in front of the filter so a raw `?` stays a path character.
    - `ENFORCE_COVERAGE=1 bundle exec rspec`: 221 examples, 0 failures, 435/435 lines.
    - `bundle exec rubocop`: 29 files, no offenses.
    - `bundle exec mutant run`: 3186/3186 kills, 0 alive, 0 timeouts.
* Decisions made
    - Reuse Jekyll's filter through `UrlFilterHost` rather than reimplementing baseurl slash rules.
    - Keep `href_path` because Addressable leaves a raw `?` as a query.
* Insights
    - After the filter started encoding spaces, Mutant needed a raw-`?` observer to keep `href_path` from looking redundant.

## 2026-12-30 - QA - COMPLETE

* Work completed
    - Evaluated `Generator#absolute` and `UrlFilterHost` implementation against `projectbrief.md`.
    - Verified all acceptance criteria: irregular and regular baseurls, missing baseurl/url, escaped characters, and double slash preservation.
    - Verified full test suite (221 examples, 0 failures), coverage (100%), RuboCop (clean), and Mutant (3186/3186 killed).
* Decisions made
    - Approved implementation as meeting all quality and semantic design standards (PASS).
* Insights
    - Delegating URL construction to `Jekyll::Filters` ensures complete fidelity with Jekyll's Liquid templates without duplicating Jekyll's path normalization logic.
