---
task_id: issue-28
date: 2026-12-25
complexity_level: 2
---

# Reflection: Align gemspec support claims with CI

## Summary

Raised the Jekyll floor to 4.4.0 and added CI jobs for Ruby 3.3 and Jekyll 4.4.0. The suite passed locally on those combinations. QA passed.

## Requirements vs Outcome

The gemspec, CI, README, and CONTRIBUTING now agree. Ruby stays `>= 3.3.0`. The main `Test` job still uses `.ruby-version` and `Gemfile.lock`. The extra Jekyll job selects 4.4.0 through `JEKYLL_VERSION`. The raised floor landed as a `fix:` commit.

## Plan Accuracy

The first plan assumed the gemspec floors could be tested as written. Probes showed Jekyll 4.0 cannot configure on Ruby 3.3, and Jekyll 4.3 cannot load on Ruby 3.4 without `csv`. Preflight then caught lockfile order, RuboCop `ENV.fetch`, and a missing CI version assertion. After those plan fixes, build followed the revised sequence.

## Build & QA Observations

Build was mechanical after the probes. The suite stayed at 157 examples and 0 failures on the default Ruby, Ruby 3.3.11 with the lockfile, and Ruby 3.3.11 with Jekyll 4.4.0. QA passed with no rework.

## Insights

### Technical

- A gemspec floor is the intersection of every supported Ruby and Jekyll, not the oldest version number each tool independently advertises. Jekyll 4.3.3 can pass this suite on Ruby 3.3 and still be an invalid floor while Ruby 3.4 is supported.
- `JEKYLL_VERSION=4.4.0 bundle install` can override a lockfile that pins 4.4.1. The CI job still asserts `Jekyll::VERSION` so a silent fallback cannot pass.

### Process

- For a support-matrix issue, run the suite on the claimed floors before writing the plan. The original "test 4.0" path could not succeed.

### Million-Dollar Question

If oldest-supported testing had been a founding CI assumption, the gemspec floor would have been 4.4.0 from the first release that claimed Ruby 3.3, and CI would have had a Ruby 3.3 job plus a minimum-Jekyll job from the start. The implementation matches that shape. Deriving the CI versions from the gemspec would prevent the next drift; this task left those values explicit in the workflow.
