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
