# Project Brief

## User Story

As the maintainer, I want the 35 findings in the SLOBAC audit of `spec/` fixed so that each test's title, assertions, and setup show what it really protects.

The audit report is `.slobac/2026-12-31T20-35-02/audit.md` (untracked). Finding numbers below refer to it, and its prescribed remediations apply unless this brief says otherwise.

## Use-Case(s)

### Use-Case 1

A contributor reads a failing example's title and can trust it to name the broken behavior.

### Use-Case 2

A contributor breaks a behavior and the example that claims to cover it fails.

## Requirements

1. Fix all 35 findings.
2. Findings 2 and 30-35: delete the duplicate examples, and move the few unique checks where the audit says.
3. Finding 19: change `lib/jekyll-llm-sidecars/body.rb` to `config.fetch("liquid")`, and have the example expect a `KeyError` for `liquid`.
4. Finding 29: keep the example, and document the skipped render as intended behavior in `lib/jekyll-llm-sidecars/summary.rb`.
5. Findings 7 and 8: check the full identifying error phrase. Do not restructure the helper's return value.
6. Findings 18, 26, and 27: strengthen the tests to match their titles.
7. Finding 35: delete the end-to-end copy.

## Constraints

1. Library changes are limited to findings 19 and 29.
2. Leave `.slobac/` untracked.

## Acceptance Criteria

1. Every finding is resolved as described above.
2. `ENFORCE_COVERAGE=1 bundle exec rspec`, `bundle exec rubocop`, and `bundle exec mutant run` all pass, with no surviving mutants and no new Mutant ignores.

## Rework

Operator feedback after reflection, 2026-12-31:

1. Correct `README.md`'s "Excluding Pages" list. It says patterns are compared with "the full source path on disk", which is true for posts and collection documents but not for pages. Commit it separately as `fix(docs)`.
2. Add an example for a registered scope builder that returns a bare `nil`.
3. Do not re-run the SLOBAC audit.

Acceptance: the README matches what the plugin does, the new example fails if bare `nil` support breaks, and the full test, RuboCop, and Mutant checks still pass.

## Rework 2

Operator feedback, 2027-01-01: do not merge an inaccurate README.

1. Correct the second path in `README.md`'s "Excluding Pages" list for sites that set `collections_dir`.
2. Correct the other README statements that a check against the plugin, Jekyll, and jekyll-archives showed to be wrong:
    - The custom-scopes example says it uses the directories that jekyll-archives uses for tag pages, but it falls back to `/tags/:name/` (jekyll-archives uses `/tag/:name/`) and ignores `slug_mode`.
    - `create_collection_scopes` says every written collection gets a scope, but a collection with no included pages gets none.
    - `jekyll serve` sets `url` only in Jekyll's `development` environment.
3. Commit the README changes as `fix(docs)`.

Acceptance: each corrected statement matches a real build, the README example's spec passes, and the full test, RuboCop, and Mutant checks still pass. No library change.

## Rework 3

Operator feedback, 2027-01-01: "No warn, only fix." Fix the crash instead of documenting it in the README.

1. With jekyll-archives making category pages, a `permalinks.category` that does not end in `/` must not stop the build with `Errno::EEXIST`.
    - `/x/:name.html`: write the scope files in `/x/:name/`.
    - `/x/:name`: Jekyll writes a file where the directory must go. Keep Jekyll's file, leave that scope's files out, and finish the build, as the plugin already does for an occupied sidecar path.
2. Remove the README sentences that say the permalink must end in `/`.
3. This rework changes library code, so Constraint 1 does not apply to it. Commit the change as `fix:`.

Acceptance: real jekyll-archives builds finish for all three permalink styles, new examples fail without the fix, and the full test, RuboCop, and Mutant checks pass.

## Rework 4

Operator feedback, 2027-01-01, from the PR #49 reviews: fix what is half-baked, but do not write code for one-in-a-trillion corner cases.

1. The check added in rework 3 must look at the directories that the plugin really creates, not at the directories in the URL path. The two differ when a scope's path holds a percent-encoded `/`: with a custom scope at `/tag/c%2Fcpp/` and a Jekyll file at `/tag/c`, the build still stops with `Errno::EEXIST`.
2. Do not add a special case or a test for `..` in a scope path, which is the example the reviewers gave. The same change covers it.
3. Commit the change as `fix:`.

Acceptance: a new example fails without the fix, the warnings for other blocked scopes stay the same, and the full test, RuboCop, and Mutant checks pass.
