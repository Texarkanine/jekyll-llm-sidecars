# Reflection: issue-28 rework

## What Was Built

The `Assert Jekyll version` step in `.github/workflows/ci.yaml` now uses a YAML `|` block, so the full Ruby command survives parsing. `Test Jekyll 4.4.0` asserts `Jekyll::VERSION` and then runs `bundle exec rspec`. The branch was rebased onto `origin/main`. PR #33 checks are green.

## Key Decisions

- Treat the surviving judge findings as a Level 1 CI YAML bug.
- Use a `|` block rather than a quoted scalar so the command stays readable.
- Do not add a spec that reads workflow YAML; that assertion would be a change-detector.

## Friction

- The first `gh pr checks --watch` ran before GitHub registered the new checks.
- A local `JEKYLL_VERSION=4.4.0 bundle exec` can rewrite `Gemfile.lock`; restore the lockfile after a local pin.
