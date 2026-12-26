# Progress

Align the gemspec Ruby and Jekyll minimums with CI so "supported" means a combination that actually ran, as specified in issue #28.

**Complexity:** Level 2

## 2026-12-25 - COMPLEXITY-ANALYSIS - COMPLETE

* Work completed
    - Confirmed issue #28 is open and still true on `main`: gemspec allows Ruby `>= 3.3.0` and Jekyll `>= 4.0, < 5.0`; CI tests only Ruby 3.4.11 with Jekyll 4.4.1 from `Gemfile.lock`.
    - Recorded the approved issue text as the project brief.
    - Classified the task as Level 2.
* Decisions made
    - Level 2: contained enhancement across CI, gemspec, and docs, with a choice between testing the oldest allowed versions and raising the minimums.
* Insights
    - README Requirements already match the gemspec wording. `CONTRIBUTING.md` names Ruby 3.3 and does not name Jekyll.
    - Issue #19 (Mutant on PRs) is still open. Current `Test` job runs RSpec and RuboCop only.

## 2026-12-25 - PLAN - COMPLETE

* Work completed
    - Wrote the Level 2 plan in `memory-bank/active/tasks.md`.
    - Probed Ruby 3.3.11 and Ruby 3.4.7 against Jekyll 4.0.0, 4.3.3, 4.3.4, 4.4.0, and 4.4.1.
* Decisions made
    - Keep Ruby `>= 3.3.0`. The suite passed on Ruby 3.3.11 with Jekyll 4.4.1 and 4.4.0.
    - Raise Jekyll to `>= 4.4.0`. Jekyll 4.0.0 cannot configure on Ruby 3.3.11. Jekyll 4.3.4 cannot load on Ruby 3.4.7 because `csv` is missing. Jekyll 4.4.0 is the first release that declares `csv`, `base64`, and `json`.
    - Keep the main `Test` job on `.ruby-version` and `Gemfile.lock`. Add `Test Ruby 3.3` and `Test Jekyll 4.4.0` jobs that run RSpec only.
    - Extra Jekyll selection uses `JEKYLL_VERSION` in the `Gemfile`.
* Insights
    - Jekyll 4.3.3 can pass this suite on Ruby 3.3, but it is not a valid floor while Ruby 3.4 is supported.
    - A fresh gem resolve on Ruby 3.4 can fail to load `bigdecimal` after `google-protobuf` 4.37.0. That is outside this issue; the main job keeps the lockfile.

