# Progress

Plan and drive a Level 4 operator wave for issues #37, #21, #25, #27, #26, and #29.

**Complexity:** Level 4

## 2026-12-30 - PLAN - COMPLETE

* Work completed
    - Detected a fresh coordinator state on branch `vi-two`
    - Resolved Playbill: basic workflow, LocalReview `none`, LocalReviewJudge `operator`, OpenPR `/gh-open-pr` non-draft, Landing `ci-check`, base `main`
    - Wrote `projectbrief.md`, `milestones.md`, `tasks.md`, and `activeContext.md`
* Decisions made
    - Wave 1 roots are #37 and #21
    - #25 waits for #21; #27 waits for #25 and #37; #26 waits for #37, #21, and #27; #29 waits for #26
    - #27 worker model: Gemini 4 Hydrogen, high effort
    - #25 and #26 worker model: Gemini 4 Neon
    - #26 keeps `llm_sidecars:`, hard-breaks old keys, uses front matter `create_llm_sidecars: false`, and blocks the `include_paths` creative leaf for the Director
* Advisory estimates
    - #37 Level 1: CONTRIBUTING text
    - #21 Level 2: URL joining and specs
    - #25 Level 2: corpus format
    - #27 Level 3: demo site, README rewrite, contract spec
    - #26 Level 3: breaking rename with a creative leaf
    - #29 Level 1: lint and leftover cleanup
* Insights
    - #27 and #29 originally depended on #25 and #26, so those prerequisites joined the wave
    - Front matter does not mirror the config block, so the opt-out uses `create_llm_sidecars: false` rather than the `llm_sidecars:` name
