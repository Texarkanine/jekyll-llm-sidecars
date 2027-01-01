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

## 2026-12-30 - WAVE 1 - IN-PROGRESS

* Work completed
    - Provisioned #37 worktree `/home/mobaxterm/worktrees/Texarkanine/jekyll-llm-sidecars/jekyll-llm-sidecars-docs/issue-37` on branch `docs/issue-37` from `origin/main`
    - Provisioned #21 worktree `/home/mobaxterm/worktrees/Texarkanine/jekyll-llm-sidecars/jekyll-llm-sidecars-fix/issue-21` on branch `fix/issue-21` from `origin/main`
    - Ran `bundle install` in both worktrees
    - Launched initial `/niko` workers for #37 (`2716698f-3c10-4f7f-bdc5-1f1b594520bb`) and #21 (`bdd82cb7-6e9e-496b-a0cd-c926ffacc1cf`)
* Decisions made
    - #37 worker model: Gemini 4 Neon, high effort
    - #21 worker model: Grok 4.7, high effort
* Insights
    - Worktrees were created from `origin/main` so workers do not inherit the coordinator L4 `memory-bank/active/` files

## 2026-12-30 - MILESTONE #37 - DOD IN-PROGRESS

* Work completed
    - Worker `/niko` completed as Level 1 with QA `PASS`
    - LocalReview skipped (`none`)
    - Harvested `memory-bank/active/reflection/reflection-issue-37.md`
    - Cleaned worker `memory-bank/active/` with `chore: clean up memory-bank/active after issue-37`
* Decisions made
    - Opened non-draft PR https://github.com/Texarkanine/jekyll-llm-sidecars/pull/41
    - Started background `ci-check` wait on PR #41; milestone stays `- [ ]` until checks finish
* Insights
    - #21 worker is still in flight, so the CI wait runs in the background

## 2026-12-30 - MILESTONE #37 - COMPLETE

* Work completed
    - `ci-check` passed on PR #41: Test, Test Ruby 3.3, Test Jekyll 4.4.0, ruby-version, and Cursor Automation review all succeeded; CodeRabbit skipped
    - Recorded landing status: PR https://github.com/Texarkanine/jekyll-llm-sidecars/pull/41 is ready for Director review and merge
    - Confirmed harvested reflection `memory-bank/active/reflection/reflection-issue-37.md`
    - Marked milestone #37 `- [x]`
* Decisions made
    - Leave PR #41 open and non-draft for the Director to merge
    - Downstream milestones that depend on #37 stay paused until PR #41 merges into `main`
* Insights
    - #21 is still in flight, so Wave 1 is not finished

## 2026-12-30 - MILESTONE #21 - DOD IN-PROGRESS

* Work completed
    - Worker `/niko` completed as Level 1 with QA `PASS`
    - LocalReview skipped (`none`)
    - Harvested `memory-bank/active/reflection/reflection-issue-21.md`
    - Cleaned worker `memory-bank/active/` with `chore: clean up memory-bank/active after issue-21`
* Decisions made
    - Opened non-draft PR https://github.com/Texarkanine/jekyll-llm-sidecars/pull/42
    - Waiting in the foreground for `ci-check` on PR #42
* Insights
    - No other milestone is in flight, so the CI wait is foreground

## 2026-12-30 - MILESTONE #21 - COMPLETE

* Work completed
    - `ci-check` passed on PR #42: Test, Test Ruby 3.3, Test Jekyll 4.4.0, ruby-version, and Cursor Automation review all succeeded; CodeRabbit skipped
    - Recorded landing status: PR https://github.com/Texarkanine/jekyll-llm-sidecars/pull/42 is ready for Director review and merge
    - Confirmed harvested reflection `memory-bank/active/reflection/reflection-issue-21.md`
    - Marked milestone #21 `- [x]`
* Decisions made
    - Leave PR #42 open and non-draft for the Director to merge
    - #25 stays paused until PR #42 merges into `main`
* Insights
    - PR #41 for #37 is already merged into `main`
    - No remaining milestone is unblocked until PR #42 merges

## 2026-12-30 - MILESTONE #25 - IN-PROGRESS

* Work completed
    - Director merged PR #42 into `main` (`88d27de`)
    - Provisioned #25 worktree `/home/mobaxterm/worktrees/Texarkanine/jekyll-llm-sidecars/jekyll-llm-sidecars-feat/issue-25` on branch `feat/issue-25` from `origin/main`
    - Ran `bundle install` in the #25 worktree
    - Launched initial `/niko` worker for #25 (`05f023e9-5dd9-4b67-9f0f-7865d0569c66`)
* Decisions made
    - #25 worker model: Gemini 4 Neon, high effort
* Insights
    - #27 remains paused until #25 merges; #26 and #29 remain further downstream

## 2026-12-30 - MILESTONE #25 - DOD IN-PROGRESS

* Work completed
    - Worker `/niko` completed as Level 2 with `REFLECT COMPLETE` and QA `PASS`
    - LocalReview skipped (`none`)
    - Harvested `memory-bank/active/reflection/reflection-issue-25-llms-full-format.md`
* Decisions made
    - Archive worker `ce6a2918-e22a-41bd-a0cf-dcbafbcae470` committed `chore: archive issue-25-llms-full-format and clear memory bank`
    - Opened non-draft PR https://github.com/Texarkanine/jekyll-llm-sidecars/pull/44
    - Waiting in the foreground for `ci-check` on PR #44
* Insights
    - QA needed three runs to catch YAML block-scalar trailing newlines on `Scope#description` and `Scope#title`

## 2026-12-30 - MILESTONE #25 - COMPLETE

* Work completed
    - `ci-check` passed on PR #44: Test, Test Ruby 3.3, Test Jekyll 4.4.0, ruby-version, and Cursor Automation review all succeeded; CodeRabbit skipped
    - Recorded landing status: PR https://github.com/Texarkanine/jekyll-llm-sidecars/pull/44 is ready for Director review and merge
    - Confirmed harvested reflection `memory-bank/active/reflection/reflection-issue-25-llms-full-format.md`
    - Marked milestone #25 `- [x]`
* Decisions made
    - Leave PR #44 open and non-draft for the Director to merge
    - #27 stays paused until PR #44 merges into `main`
* Insights
    - No remaining milestone is unblocked until PR #44 merges

## 2026-12-31 - MILESTONE #27 - IN-PROGRESS

* Work completed
    - Director merged PR #44 into `main` (`53f8f38`)
    - Provisioned #27 worktree `/home/mobaxterm/worktrees/Texarkanine/jekyll-llm-sidecars/jekyll-llm-sidecars-feat/issue-27` on branch `feat/issue-27` from `origin/main`
    - Ran `bundle install` in the #27 worktree
    - Launched initial `/niko` worker for #27 (`a4640612-eb8a-41c0-920a-bd965e5aa00b`)
* Decisions made
    - #27 worker model: Gemini 4 Hydrogen, high effort
* Insights
    - #26 remains paused until #27 merges; #29 remains further downstream

## 2026-12-31 - MILESTONE #27 - DOD IN-PROGRESS

* Work completed
    - Worker `/niko` completed as Level 2 with `REFLECT COMPLETE` and QA `PASS`
    - LocalReview skipped (`none`)
    - Harvested `memory-bank/active/reflection/reflection-issue-27-readme-demo.md`
* Decisions made
    - Archive worker `d50ea65c-9fe0-4655-8d05-18a4d754ec25` committed `chore: archive issue-27-readme-demo and clear memory bank`
    - Opened non-draft PR https://github.com/Texarkanine/jekyll-llm-sidecars/pull/45
    - Waiting in the foreground for `ci-check` on PR #45
* Insights
    - QA required one rework cycle for README marker adjacency

## 2026-12-31 - MILESTONE #27 - COMPLETE

* Work completed
    - `ci-check` passed on PR #45: Test, Test Ruby 3.3, Test Jekyll 4.4.0, ruby-version, and Cursor Automation review all succeeded; CodeRabbit skipped
    - Recorded landing status: PR https://github.com/Texarkanine/jekyll-llm-sidecars/pull/45 is ready for Director review and merge
    - Confirmed harvested reflection `memory-bank/active/reflection/reflection-issue-27-readme-demo.md`
    - Marked milestone #27 `- [x]`
* Decisions made
    - Leave PR #45 open and non-draft for the Director to merge
    - #26 stays paused until PR #45 merges into `main`
* Insights
    - LlamaPReview left a P2 note that `demo-output-contains` uses substring inclusion, so a truncated `<link>` line could still pass. LocalReview is `none`, CI is green, and the current README block is the complete tag.
    - No remaining milestone is unblocked until PR #45 merges

## 2026-12-31 - MILESTONE #27 - DIRECTOR REVIEW

* Work completed
    - Director asked for `/pr-feedback-judge` on PR #45, then `/niko` rework for findings the operator judges worth fixing
* Decisions made
    - Launched judge worker `fc489f3b-1b06-4bae-8c80-a901266c7476` for `/pr-feedback-judge` on PR #45
* Insights
    - Milestone #27 stays `- [x]` until rework, if any, finishes and DoD is re-run

## 2026-12-31 - MILESTONE #27 - REWORK

* Work completed
    - Judge worker `fc489f3b-1b06-4bae-8c80-a901266c7476` evaluated PR #45: 2 items, both `fix in this PR`
    - Operator verified both findings at PR head `65969b9`
* Decisions made
    - Keep both findings. LocalReview round 1/2 for this Director-guided pass
    - Finding 1: `demo-output-contains` must match a complete line, not an arbitrary substring. Add a regression that a truncated `<link>` tag fails
    - Finding 2: replace `defined?(Jekyll::Sitemap)` with parent-process checks that `Jekyll::JekyllSitemap`, `JekyllFeed::Generator`, and `JekyllRedirectFrom::Generator` stay undefined after the child build
    - Launched rework worker `eb6f222a-57c6-476c-8966-059baa9a9907`
    - Worker paused: complete-line matching is incompatible with the built HTML, where the `<link>` tag shares a line with `<head>`
    - Operator resolution: keep README and `lib/` unchanged; match the contains needle as a complete tag, so a missing `>` fails
    - Resumed the same rework worker with that resolution

## 2026-12-31 - MILESTONE #27 - REWORK DOD IN-PROGRESS

* Work completed
    - Rework worker completed Level 1 with QA `PASS`
    - Verified `demo-output-contains` now requires a complete tag and a truncated-tag regression exists
    - Verified isolation asserts `Jekyll::JekyllSitemap`, `JekyllFeed::Generator`, and `JekyllRedirectFrom::Generator` stay undefined
    - LocalReview skipped (`none`)
    - Left existing harvested reflection `reflection-issue-27-readme-demo.md` as-is
* Decisions made
    - Cleaned worker `memory-bank/active/` with `chore: clean up memory-bank/active after issue-27-readme-demo-rework`
    - Updated non-draft PR https://github.com/Texarkanine/jekyll-llm-sidecars/pull/45 at head `2275349`
    - Waiting in the foreground for `ci-check` on the new head
* Insights
    - README and `lib/` stayed unchanged
* Insights
    - `require "jekyll-sitemap"` defines `Jekyll::JekyllSitemap`; `Jekyll::Sitemap` stays nil even after a leak

## 2026-12-31 - MILESTONE #27 - REWORK COMPLETE

* Work completed
    - `ci-check` passed on PR #45 head `2275349`: Test, Test Ruby 3.3, Test Jekyll 4.4.0, and ruby-version succeeded; CodeRabbit skipped
    - Recorded landing status: PR https://github.com/Texarkanine/jekyll-llm-sidecars/pull/45 is ready for Director review and merge
    - Confirmed harvested reflection `memory-bank/active/reflection/reflection-issue-27-readme-demo.md`
* Decisions made
    - Leave PR #45 open and non-draft for the Director to merge
    - #26 stays paused until PR #45 merges into `main`
* Insights
    - Cursor Automation review did not re-register on the rework head; no pending or failing checks remained
    - The earlier LlamaPReview truncated-tag finding is addressed on the current head

## 2026-12-31 - MILESTONE #26 - IN-PROGRESS

* Work completed
    - Director merged PR #45 into `main` (`a116f09`); `origin/main` is now `9a9b67f` after Dependabot #40
    - Provisioned #26 worktree `/home/mobaxterm/worktrees/Texarkanine/jekyll-llm-sidecars/jekyll-llm-sidecars-feat/issue-26` on branch `feat/issue-26` from `origin/main`
    - Ran `bundle install` in the #26 worktree
    - Launched initial `/niko` worker for #26 (`78dcaf1d-8ee2-4cc6-94f8-9103f4bd0005`)
* Decisions made
    - #26 worker model: Gemini 4 Neon, high effort
    - Pass Director decisions that are not on the GitHub issue: keep `llm_sidecars:`; front matter `create_llm_sidecars: false`; hard-break old keys; `include_paths` split is creative then Director decides; rename Census/Manifest only if clearer
* Insights
    - #29 remains paused until #26 merges

## 2026-12-31 - MILESTONE #26 - BLOCKED (mid-niko)

* Work completed
    - Worker `78dcaf1d-8ee2-4cc6-94f8-9103f4bd0005` classified #26 as Level 3 and completed creative exploration
    - Q1 naming rule resolved at high confidence
    - Q2 `include_paths` split rendered a verdict and stopped at `CREATIVE - COMPLETE (Low Confidence)`
* Decisions made
    - Log `BLOCKED (mid-niko)` and escalate Q2 to the Director, as previously gated
* Insights
    - Worker recommends splitting into `include_pages` plus `included_collections`, with `collection_labels` as a typo-proof list-key variant
    - Operator recommendation: split, and name the list `collection_labels`

## 2026-12-31 - MILESTONE #26 - RESUMED

* Work completed
    - Director resolved Q2: split `include_paths` into `include_pages` (boolean) and `included_collections` (list of collection-label strings)
* Decisions made
    - Resumed `/niko` worker `78dcaf1d-8ee2-4cc6-94f8-9103f4bd0005` with that Q2 decision
    - `included_collections` holds collection labels such as `posts` and `garden`, which are strings

## 2026-12-31 - MILESTONE #26 - DOD IN-PROGRESS

* Work completed
    - Worker `/niko` completed as Level 3, including Reflect and a worker-run archive
    - Harvested `memory-bank/active/reflection/reflection-issue-26-standardize-names.md` from commit `b020bcb`
    - Confirmed archive `memory-bank/archive/enhancements/20261231-issue-26-standardize-names.md` and a clean worktree
    - LocalReview skipped (`none`)
* Decisions made
    - Skip a second `/niko-archive` because the worker already archived
    - Opened non-draft PR https://github.com/Texarkanine/jekyll-llm-sidecars/pull/46 with title `feat!: standardize config keys, front matter, and Ruby API names`
    - Waiting in the foreground for `ci-check` on PR #46

## 2026-12-31 - MILESTONE #26 - COMPLETE

* Work completed
    - `ci-check` passed on PR #46: Test, Test Ruby 3.3, Test Jekyll 4.4.0, ruby-version, and Cursor Automation review all succeeded; CodeRabbit skipped
    - Recorded landing status: PR https://github.com/Texarkanine/jekyll-llm-sidecars/pull/46 is ready for Director review and merge
    - Confirmed harvested reflection `memory-bank/active/reflection/reflection-issue-26-standardize-names.md`
    - Marked milestone #26 `- [x]`
* Decisions made
    - Leave PR #46 open and non-draft for the Director to merge
    - #29 stays paused until PR #46 merges into `main`
* Insights
    - No remaining milestone is unblocked until PR #46 merges
* Insights
    - Config now uses `include_pages`, `included_collections`, `create_sidecars`, `create_llms_full_txt`, `create_category_scopes`, `create_collection_scopes`, and `excluded_globs`

## 2026-12-31 - MILESTONE #29 - IN-PROGRESS

* Work completed
    - Director merged PR #46 into `main` (`764016b`)
    - Provisioned #29 worktree `/home/mobaxterm/worktrees/Texarkanine/jekyll-llm-sidecars/jekyll-llm-sidecars-chore/issue-29` on branch `chore/issue-29` from `origin/main`
    - Ran `bundle install` in the #29 worktree
    - Launched initial `/niko` worker for #29 (`430f43d5-7c7b-48e3-bfab-fd591cf343ab`)
* Decisions made
    - #29 worker model: Grok 4.7, high effort
* Insights
    - #29 is the last milestone in the wave

## 2026-12-31 - MILESTONE #29 - DOD IN-PROGRESS

* Work completed
    - Worker `/niko` completed as Level 2 with `REFLECT COMPLETE` and QA `PASS`
    - LocalReview skipped (`none`)
    - Harvested `memory-bank/active/reflection/reflection-issue-29.md`
* Decisions made
    - Archive worker `b8a15496-e914-4d9a-8be9-0bf07c8e9b07` committed `chore: archive issue-29 and clear memory bank`
    - Opened non-draft PR https://github.com/Texarkanine/jekyll-llm-sidecars/pull/47
    - Waiting in the foreground for `ci-check` on PR #47

## 2026-12-31 - MILESTONE #29 - COMPLETE

* Work completed
    - `ci-check` passed on PR #47: Test, Test Ruby 3.3, Test Jekyll 4.4.0, ruby-version, and Cursor Automation review all succeeded; CodeRabbit skipped
    - Recorded landing status: PR https://github.com/Texarkanine/jekyll-llm-sidecars/pull/47 is ready for Director review and merge
    - Confirmed harvested reflection `memory-bank/active/reflection/reflection-issue-29.md`
    - Marked milestone #29 `- [x]`
* Decisions made
    - Leave PR #47 open and non-draft for the Director to merge
* Insights
    - All six milestones are now `- [x]`; capstone archive is next
    - QA first failed because `ClassLength` stayed 114 after the YARD move dropped `Generator` to 113

## 2026-12-31 - CAPSTONE - COMPLETE

* Work completed
    - Removed completed worker worktrees for #37, #21, #25, #27, #26, and #29
    - Left local and remote branches in place
    - Confirmed all six milestones remain `- [x]`
* Decisions made
    - Launched capstone archive worker `74736bb3-b319-4fe9-96b9-d3847bedd720`
    - Enter the Level 4 archive phase
* Insights
    - PRs #41, #42, #44, #45, and #46 are merged into `main`
    - PR #47 remains open for the Director to merge
