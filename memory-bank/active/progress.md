# Progress

Fix the 35 SLOBAC audit findings in `spec/`, with two small library edits (findings 19 and 29), while the test suite, coverage, RuboCop, and Mutant stay green.

**Complexity:** Level 1 (fourth rework; the first cycle was Level 2)

## 2026-12-31 - COMPLEXITY-ANALYSIS - COMPLETE

* Work completed
    - Checked the code behind every finding and ran the baseline checks
    - Tested the proposed deletions with Mutant in scratch copies
* Decisions made
    - Level 2: many spec files, two small library edits, no design questions
    - Finding 19 uses `config.fetch("liquid")`; finding 29 keeps its example and documents the skip
* Insights
    - Deleting the finding 29 example and simplifying `summary.rb` exposes a different survivor in `present_string`

## 2026-12-31 - PLAN - COMPLETE

* Work completed
    - Wrote a nine-unit plan that maps all 35 findings to files and examples
* Decisions made
    - Finding 21's example also moves to `describe ".call"`, because its new title would be wrong under `describe ".render"`
    - Each strengthened assertion must fail against a planted fault in a scratch copy
* Insights
    - Mutant selects examples by the start of their full description, so the full run gates every move and deletion

## 2026-12-31 - PREFLIGHT - COMPLETE

* Work completed
    - Checked the plan against the code, the audit report, and the RuboCop limits
    - Wrote `.preflight-status`; first line: `PASS WITH ADVISORY`
* Decisions made
    - No plan edits: unit 1 already puts its test first, and no step is a change-detector
* Insights
    - `spec/generator_spec.rb:987` (F4) and `spec/scope_spec.rb:329` (F27) are already at 20 of 20 lines, and both gain lines
    - The rewritten F12 example would nearly duplicate `spec/census_spec.rb:124`
* Advisories accepted for Build
    - Merge F12 with the near-duplicate "does not warn about real collections" example
    - Drop the `about.md.md` check when folding F31, because the exact link check covers it
    - Add planted faults for F4 and F13
    - Keep F4 and F27 within `RSpec/ExampleLength` 20
    - Re-running the SLOBAC audit afterwards is left to the operator

## 2026-12-31 - BUILD - COMPLETE

* Work completed
    - Fixed all 35 findings; 281 examples became 273
    - Passed the full suite with enforced coverage, RuboCop, and the full Mutant run (3493/3493)
    - Planted 15 faults: every old example missed its fault and every new example caught it
* Decisions made
    - F4 checks the option names from every warning instead of only a derived count
    - F12 merged with its near-duplicate
* Insights
    - Running the old and new example against the same planted fault shows directly whether a stronger assertion is worth having

## 2026-12-31 - QA - COMPLETE (PASS)

* Work completed
    - Read the full diff against `main` beside all 35 audit findings
    - Re-ran the suite with enforced coverage, RuboCop, and the full Mutant run: all pass (273 examples, 3493/3493 killed)
    - Wrote `.qa-validation-status`; first line: `PASS`
* Decisions made
    - No finding blocks; four advisories recorded in `tasks.md`
* Insights
    - QA did not plant the 15 faults again; it judged the new assertions by reading them

## 2026-12-31 - REFLECT - COMPLETE

* Work completed
    - Wrote `reflection/reflection-slobac-audit-fixes.md`
    - Checked the persistent memory bank files; none needed a change
* Insights
    - Running the old and new example against the same planted fault confirms the finding and proves the fix in one step

## 2026-12-31 - REWORK - INITIATED

* Operator feedback
    - Fix the README error about the path that `excluded_globs` compares, in its own `fix(docs)` commit
    - Add a test for a registered scope builder that returns a bare `nil`
    - The rest of the task stays `chore:`, and the SLOBAC audit will not be run again
* Complexity before rework: Level 2

## 2026-12-31 - COMPLEXITY-ANALYSIS (REWORK) - COMPLETE

* Decisions made
    - Level 1: one README correction and one new example, with no library change

## 2026-12-31 - BUILD (REWORK) - COMPLETE

* Work completed
    - Corrected the README's "Excluding Pages" list
    - Added the bare-`nil` scope builder example; 274 examples now pass
* Insights
    - With `collections_dir` set, post and collection source paths are relative to that directory, not the site root, so the README's second path rule is inexact there. Not changed, because it was not part of the request.

## 2026-12-31 - QA (REWORK) - COMPLETE (PASS)

* Work completed
    - Re-ran the suite with enforced coverage, RuboCop, and the full Mutant run: all pass (274 examples, 3493/3493 killed)
    - Repeated the bare-`nil` fault and the README path check independently; both confirm Build's results
    - Wrote `.qa-validation-status`; first line: `PASS`
* Decisions made
    - No finding blocks; two advisories recorded in `tasks.md`
* Insights
    - With `collections_dir: stuff`, the glob `/stuff/_posts/<file>` excludes nothing and `/_posts/<file>` is the path compared

## 2026-12-31 - REWORK - COMPLETE

* Work completed
    - Renamed one example title after QA, on its advisory, and rechecked the suite, RuboCop, and the `Scope` and `ScopeBuilder` mutants (578/578)
    - Checked the persistent memory bank files; none needed a change

## 2027-01-01 - REWORK 2 - INITIATED

* Operator feedback
    - The README must be accurate before this merges, starting with the `collections_dir` case
* Complexity before rework: Level 1

## 2027-01-01 - COMPLEXITY-ANALYSIS (REWORK 2) - COMPLETE

* Decisions made
    - Level 1: README corrections and the spec that runs the README example, with no library change
* Insights
    - The README example's spec builds without jekyll-archives, so it locked in the wrong fallback directory instead of catching it

## 2027-01-01 - BUILD (REWORK 2) - COMPLETE

* Work completed
    - Corrected four README statements; 275 examples now pass
    - Passed the full suite with enforced coverage, RuboCop, and the full Mutant run (3493/3493)
* Insights
    - Running the README example beside the real jekyll-archives gem found the wrong directories that its own spec had locked in

## 2027-01-01 - QA (REWORK 2) - COMPLETE (PASS)

* Work completed
    - Re-ran the suite with enforced coverage, RuboCop, and the full Mutant run: all pass (275 examples, 3493/3493 killed)
    - Checked each corrected README statement against real builds; all are right
    - Wrote `.qa-validation-status`; first line: `PASS`
* Decisions made
    - No finding blocks; one advisory recorded in `tasks.md`
* Insights
    - An archive permalink without a trailing `/` makes jekyll-archives write a file where the plugin needs a directory, and the build stops. This is older than the branch.

## 2027-01-01 - REWORK 2 - COMPLETE

* Work completed
    - Reproduced QA's trailing-slash advisory and documented the limit in the README; rechecked the suite (275 examples, 100% coverage) and RuboCop
    - Checked the persistent memory bank files; none needed a change

## 2027-01-01 - REWORK 3 - INITIATED

* Operator feedback
    - "No warn, only fix": fix the trailing-slash crash in the plugin, not in the README
* Complexity before rework: Level 1

## 2027-01-01 - COMPLEXITY-ANALYSIS (REWORK 3) - COMPLETE

* Decisions made
    - Level 1: one crash, in the code that turns a scope prefix into a file path
    - `/x/:name.html` gets its files in `/x/:name/`; `/x/:name` cannot, because a file and a directory cannot share a name, so those rows are skipped

## 2027-01-01 - BUILD (REWORK 3) - COMPLETE

* Work completed
    - Fixed the crash; 278 examples pass with 468/468 lines covered
    - Passed RuboCop and the full Mutant run (3561/3561)
* Decisions made
    - Put both "Jekyll already has a file there" checks in one helper instead of raising the AbcSize limit

## 2027-01-01 - QA (REWORK 3) - COMPLETE (PASS)

* Work completed
    - Re-ran the suite with enforced coverage, RuboCop, and the full Mutant run: all pass (278 examples, 3561/3561 killed)
    - Repeated the real jekyll-archives builds on the old and new library, and ran the new examples against the old library; both confirm Build's results
    - Wrote `.qa-validation-status`; first line: `PASS`
* Decisions made
    - No finding blocks; three advisories recorded in `tasks.md`
* Insights
    - Jekyll's cleaner does not replace a directory with a file, so changing `/x/:name/` to `/x/:name` without `jekyll clean` stops with `Errno::EISDIR`, with or without this plugin

## 2027-01-01 - REWORK 3 - COMPLETE

* Work completed
    - Fixed QA's nested-scope advisory (`bb09edd`), test first, and repeated all checks: 279 examples, 470/470 lines, RuboCop clean, Mutant 3581/3581
    - Added the new "never stop the build" rule to `productContext.md`; the other persistent files needed no change
* Decisions made
    - Left the stale `_site` failure alone: Jekyll has it too, and a fix would delete directories that may hold `keep_files`
* Insights
    - `Pathname#find` walks the real disk, so a mutation that dropped `ascend` ran until Mutant's timeout

## 2027-01-01 - REWORK 4 - INITIATED

* Operator feedback
    - Fix the one finding that both PR #49 reviewers (CodeRabbit and Cursor) posted, in the way judged best
    - Then push, archive, and close the session. Keep `.slobac/` out of the commits.
* Complexity before rework: Level 1

## 2027-01-01 - COMPLEXITY-ANALYSIS (REWORK 4) - COMPLETE

* Decisions made
    - Level 1: one bug in one method, `Generator#skip_message`
    - Compare the parents of the real destination with Jekyll's files, which needs no special case for `%2F` or `..`

## 2027-01-01 - BUILD (REWORK 4) - COMPLETE

* Work completed
    - Fixed the check, test first: 280 examples pass with 470/470 lines covered
    - Passed RuboCop and the full Mutant run (3581/3581)
    - Repeated the three real jekyll-archives builds and the reviewers' case
* Insights
    - The reviewers' example was not worth fixing by itself, but its cause also left a way to reach the crash that rework 3 meant to remove

## 2027-01-01 - QA (REWORK 4) - COMPLETE (PASS)

* Work completed
    - Re-ran the suite with enforced coverage, RuboCop, and the full Mutant run: all pass (280 examples, 3581/3581 killed)
    - Compared builds on the library before and after the fix, with and without the real jekyll-archives; they confirm Build's results
    - Wrote `.qa-validation-status`; first line: `PASS`
* Decisions made
    - No finding blocks; one advisory recorded in `tasks.md`
* Insights
    - Comparing paths on disk also changes how the warning names the blocking file when a scope path is percent-encoded

## 2027-01-01 - REWORK 4 - COMPLETE

* Work completed
    - Checked the persistent memory bank files; none needed a change
* Decisions made
    - Left QA's advisory as it is: for a percent-encoded scope path, the warning names the blocking file as it is on disk
