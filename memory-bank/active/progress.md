# Progress

Operate GitHub issues #28, #24, #23, #20, and #19 as a Level 4 wave with non-draft pull requests.

**Complexity:** Level 4

* Task ID: various-issues

## 2026-12-25 - PLAN - COMPLETE

* Work completed
    - Recorded wave scope, Playbill, and milestone DAG
* Decisions made
    - Base branch is `main`
    - Workflow path is `.cursor/skills/shared/nk-operator/references/dod/basic-workflow.md`
    - Slots: LocalReview `none`, LocalReviewJudge `operator`, OpenPR `/gh-open-pr` (`non-draft`), Landing `none`
    - Wave 1: #28, #24, #23, #20 in parallel
    - Wave 2: #19 after #28, #24, and #23 merge into `main`
    - Issue #22 is out of this wave
* Advisory estimates
    - #28 L2: CI and gemspec agreement
    - #24 L2: note Liquid and whitespace
    - #23 L3: sidecar paths and build state
    - #20 L2: unpublished collection filter
    - #19 L3: Mutant CI after predecessor merges
