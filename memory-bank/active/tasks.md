# Task: Issue #29 housekeeping

* Task ID: issue-29
* Complexity: Level 2
* Type: housekeeping / simple enhancement

Tighten RuboCop metric limits so growth is visible, drop leftover `hooks.rb` excludes, delete the stray `CHANGELOG.md` heading, and move YARD tags onto `Generator#generate`. Keep `bundle exec rubocop` and `bundle exec rspec` green. Nothing user-facing changes.

## Test Plan (TDD)

### Behaviors to Verify

No new executable behavior. Plugin output, config keys, and generated files stay the same.

Existing suite: `bundle exec rspec` stays green.

Lint gate: `bundle exec rubocop` stays green under the tightened limits.

Do not add tests that assert `.rubocop.yml`, `CHANGELOG.md`, or YARD comment text. Those assertions would be change-detectors.

### Test Infrastructure

- Framework: RSpec via `bundle exec rspec`; RuboCop via `bundle exec rubocop`
- Test location: `spec/`
- Conventions: existing plugin specs; CI also runs coverage and Mutant, which this task does not change
- New test files: none

## Implementation Plan

Measured on current `main` (`764016b`) with RuboCop 1.93.0. Re-measure at Build if the tree has moved. Defaults below come from RuboCop 1.93.0 `config/default.yml`.

| Cop | Current Max | RuboCop default | Current worst case | Planned Max |
| --- | --- | --- | --- | --- |
| Metrics/AbcSize | 100 | 17 | 38.72 `Generator#generate` | 38.72 |
| Metrics/BlockLength | 30 | 25 | 14 `ScopeBuilder` block | 25 |
| Metrics/ClassLength | 200 | 100 | 114 `Generator` | 114 |
| Metrics/ModuleLength | 200 | 100 | 50 `SiteFixtures` | 100 |
| Metrics/MethodLength | 60 | 10 | 30 `spec/generator_spec.rb` helper | 30 |
| Metrics/CyclomaticComplexity | 25 | 7 | 9 `ScopeBuilder#collection_scopes` | 9 |
| Metrics/PerceivedComplexity | 25 | 8 | 9 `ScopeBuilder#collection_scopes` | 9 |
| Metrics/ParameterLists | 10 | 5 | 4 `Entry#initialize` | 5 |

`hooks.rb` produced no Metrics offenses at RuboCop defaults, so the leftover excludes can be removed.

### 1. Tighten `.rubocop.yml` Metrics — prose/policy

- Files: `.rubocop.yml`
- No tests: prose/policy artifact

1. [x] Re-run RuboCop with each `Metrics/*` `Max` at the RuboCop 1.93.0 default and with the `lib/**/hooks.rb` excludes removed. Record the current worst case for any cop whose default still flags code.
2. [x] Remove the `lib/**/hooks.rb` excludes from `Metrics/AbcSize`, `Metrics/BlockLength`, `Metrics/MethodLength`, `Metrics/CyclomaticComplexity`, and `Metrics/PerceivedComplexity`. Keep the existing `Metrics/BlockLength` excludes for `spec/**/*` and `*.gemspec`.
3. [x] Set each `Metrics/*` `Max` to the RuboCop default when the current tree already passes that default: `BlockLength` 25, `ModuleLength` 100, `ParameterLists` 5.
4. [x] Where the current tree exceeds the default, set `Max` to the current worst case and add a comment naming the default and the location that needs the higher limit: `AbcSize` 38.72 (`Generator#generate`), `ClassLength` 114 (`Generator`), `MethodLength` 30 (`spec/generator_spec.rb`), `CyclomaticComplexity` 9 (`ScopeBuilder#collection_scopes`), `PerceivedComplexity` 9 (`ScopeBuilder#collection_scopes`).
5. [x] If `Metrics/AbcSize` `Max: 38.72` still flags `Generator#generate`, raise that one `Max` to the smallest value RuboCop accepts that keeps the suite green, and say so in the comment.
6. [x] Run `bundle exec rubocop` and confirm zero offenses.

### 2. Delete the stray CHANGELOG heading — prose/policy

- Files: `CHANGELOG.md`
- No tests: prose/policy artifact

1. [x] Delete the stray `## Changelog` line at the bottom of `CHANGELOG.md`. Leave the release-please entries above it unchanged.

### 3. Move Generator YARD tags — prose/policy

- Files: `lib/jekyll-llm-sidecars/generator.rb`
- No tests: prose/policy artifact

1. [x] Move the `# @param site [Jekyll::Site]` and `# @return [void]` comments from above `priority :lowest` to immediately above `def generate(site)`, matching the placement used on `Hooks.inject`.
2. [x] Leave `priority :lowest` and the method body unchanged.

### 4. Verify lint and suite — executable verification, no new tests

- Files: none

1. [x] Run `bundle exec rubocop` and confirm zero offenses.
2. [x] Run `bundle exec rspec` and confirm the existing suite stays green.
3. [x] Do not add change-detector specs for the YAML, changelog, or comment edits.

## Technology Validation

No new technology - validation not required. RuboCop 1.93.0 is already the project linter. Default `Max` values were read from that gem's `config/default.yml`.

## Dependencies

- Issues #23 and #26 are closed and merged; current `main` already includes those reshapes.
- RuboCop 1.93.0 defaults: AbcSize 17, BlockLength 25, ClassLength 100, ModuleLength 100, MethodLength 10, CyclomaticComplexity 7, PerceivedComplexity 8, ParameterLists 5.

## Challenges & Mitigations

- Worst-case `MethodLength` is a spec helper at 30 lines, not a lib method. Mitigation: follow the issue and set `Max` to the current worst case across inspected files; do not add a new spec exclude the issue did not request.
- `Metrics/AbcSize` reports a float (`38.72`). Mitigation: set `Max` to that measured worst case; if RuboCop still flags equality, raise to the smallest passing value and comment why.
- Issue text still says `hooks.rb` is 82 lines and that defaults flag 12 places. Mitigation: treat those as stale measurements; apply the acceptance criteria to the current tree.
- Tightening limits without comments would hide later raises. Mitigation: every `Max` left above the RuboCop default gets a comment naming the default and the current worst-case location.

## Pre-Mortem

- The plan refactors plugin methods to meet RuboCop defaults. Response: already covered by the issue; raise `Max` to the current worst case instead of changing runtime code.
- The plan adds specs that freeze `.rubocop.yml` or `CHANGELOG.md`. Response: already covered by the TDD plan; verification is `bundle exec rubocop` and `bundle exec rspec`.
- Build uses the planning-time worst cases after the tree has changed. Response: step 1 re-measures before editing `.rubocop.yml`.
- `CHANGELOG.md` is regenerated later and the stray heading returns. Response: this task only deletes the current leftover; release-please remains the changelog writer.

## Build notes

- Re-measure at default Metrics with `hooks.rb` excludes removed still reported 20 offenses. Worst cases matched the plan.
- `Metrics/AbcSize` `Max: 38.72` passed; the raise-higher fallback was not needed.
- Preflight advisory: complexity comments name both tied locations (`ScopeBuilder#collection_scopes` and `verify_demo_block`).
- Preflight advisory: Metrics header now says limits are RuboCop defaults, raised only to the current worst case.
- Did not add `spec/.rubocop.yml`; that optional split was advisory and outside the issue.
- After QA FAIL (fixable): re-measured Metrics on the post-YARD-move tree. `Generator` ClassLength is 113. Set `Metrics/ClassLength` `Max` and comment to 113. Left the blank-line advisory unchanged.

## Status

- [x] Initialization complete
- [x] Test planning complete (TDD)
- [x] Implementation plan complete
- [x] Technology validation complete
- [x] Pre-Mortem complete
- [x] Preflight
- [x] Build
- [x] QA

## QA Findings

Result: PASS.

- [x] Blocking: `Metrics/ClassLength` has `Max: 114` and a comment saying `Generator` is at 114, but it now measures 113. Set both to 113 and run `bundle exec rubocop`. The YARD move lowered the count after the limits were measured.
- Advisory: add a blank line between `priority :lowest` and the `@param` tag in `generator.rb`. Left unchanged.

### QA re-run (after Build fix)

Result: PASS. `.qa-validation-status` first line: `PASS`.

- Resolved: `Metrics/ClassLength` `Max` and comment are now 113; independently re-measured at 113/100 under RuboCop defaults. Limit and comment are both true.
- Verified: `bundle exec rubocop` 30 files no offenses; `bundle exec rspec` 281 examples 0 failures 100% line coverage.
- Verified: every worst-case comment re-measured accurate (AbcSize 38.72, MethodLength 30, CyclomaticComplexity 9, PerceivedComplexity 9); BlockLength, ModuleLength, ParameterLists at defaults; all five `hooks.rb` excludes removed; CHANGELOG heading deleted; YARD tags on `def generate`; no change-detector specs; no docs owed.
- Advisory carried: blank line between `priority :lowest` and the `@param` tag left unchanged; matches `Hooks.inject` placement. Does not block.
