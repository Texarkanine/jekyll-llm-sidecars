---
task_id: various-issues
complexity_level: 4
date: 2026-12-26
status: completed
---

# TASK ARCHIVE: various-issues

## SUMMARY

This Level 4 wave implemented GitHub issues #28, #24, #23, #20, and #19 as independent non-draft pull requests against `main`. Wave 1 (#28, #24, #23, #20) merged. Wave 2 (#19) is open as PR #38 with hosted CI green, including the new Mutant gate. Issue #22 stayed out of the wave after Vuap12 claimed it; that work later merged as PR #36. Landing was `none`: the Director merged wave 1 and still owns the merge of PR #38.

## REQUIREMENTS

- Each milestone uses its GitHub issue as approved intent, including acceptance criteria.
- Each completed milestone opens a non-draft pull request against `main`.
- #19 starts only after #28, #24, and #23 merge into `main`.
- #22 is not implemented by this wave.
- Playbill: basic DoD, LocalReview `none`, OpenPR `/gh-open-pr` (`non-draft`), Landing `none`.
- README remains the output contract. Generated destination files stay off `site.static_files`.

## IMPLEMENTATION

Workers ran in isolated worktrees. The coordinator checkout stayed on `chore/wave-various-issues` and never received product edits.

### Milestone list

Original DAG: wave 1 roots #28, #24, #23, #20 in parallel; wave 2 #19 after #28, #24, and #23 merge. #22 was removed from the pool after the Director handed it to Vuap12. #19 was added after the first wave preview. No other milestones were added or reordered.

### Sub-run summaries

**#20** (Level 1, PR #31, merged). Census skips every document whose `write?` is false, so an `output: false` collection no longer publishes sidecars, `llms.txt` lines, `llms-full.txt` text, or scoped entries. Listing such a collection in `include_paths` logs one `Jekyll LLM Sidecars:` warning. Pages, posts, and written collections stay unchanged.

**#24** (Level 2, PR #32, merged). Excerpt notes Liquid-render through `Body.render` with the sidecar body rules, then strip leading and trailing whitespace. Source order stays description, then excerpt, then no note. `description` is stripped and is not Liquid-rendered.

**#28** (Level 2, PR #33, merged). Gemspec Jekyll floor rose to 4.4.0. CI gained Ruby 3.3 and Jekyll 4.4.0 jobs. The main `Test` job still uses `.ruby-version` and `Gemfile.lock`. Rework: the `Assert Jekyll version` step needed a YAML `|` block so `#{expected}` survived parsing.

**#23** (Level 2, PR #34, merged). Sidecars write at Jekyll's decoded destination. Public hrefs stay escaped. Occupation is decided once at generate time. `BuildState` holds hrefs and decoded files. Rework: `Generator#href_path` keeps reserved encodings such as `%3F` instead of turning them into query URLs. A Mutant ignore for `send{selector=destination}` records that Jekyll 4 `destination(nil)` equals `destination(site.dest)`.

**#19** (Level 2, PR #38, open). The main `Test` job sets `timeout-minutes: 30`, runs RSpec with `ENFORCE_COVERAGE=1`, and runs `bundle exec mutant run`. Compatibility jobs stay unchanged. Sixteen pre-#36 survivors were killed with observing specs and two simplifications. After rebase onto merged #36, 19 Census/Configuration survivors appeared. Rework killed all 19 with observing specs and by dropping a redundant `.uniq`; no new ignores. Director guidance: an ignore is exceptional and needs scrutiny-grade proof that the mutant is unkillable or impractical to kill, and that the producing code is the right code. That bar likely belongs in every Ruby gem repo; CONTRIBUTING was not rewritten in this wave.

### System state

On `main` after wave 1: unpublished documents stay unpublished; excerpt notes render Liquid and have no surrounding whitespace; escaped URLs write decoded sidecar files and keep escaped public links; CI tests Ruby 3.3 and Jekyll 4.4.0 against a matching gemspec floor. PR #36 added `include_paths` dedupe and config-typo warnings. PR #38, once merged, makes the pull-request `Test` job fail under 100% line coverage or a Mutant survivor.

## TESTING

Each milestone ran its own RSpec, RuboCop, and where required Mutant and QA gates. Wave 1 PRs #31–#34 merged after CI. PR #33 needed a CI YAML rework. PR #34 needed the `%3F` href rework. PR #38 hosted CI is green: `Test` (including Mutant, 5m8s), `Test Ruby 3.3`, and `Test Jekyll 4.4.0`. Local rework QA: 213 examples, 100% line coverage, RuboCop clean, Mutant 3175/3175.

## LESSONS LEARNED

- A gemspec floor is the intersection of every supported Ruby and Jekyll, not the oldest version each tool independently advertises.
- YAML ` #` starts a comment; unquoted `run:` scalars can truncate Ruby interpolation.
- Jekyll URL space and destination space are different layers. `%3F` must stay encoded in public hrefs.
- `Jekyll::Page#[]`, `item.data["key"]`, and `item.data.fetch` are distinct on real pages. Probe `Jekyll::PageWithoutAFile` before treating a Mutant survivor as redundant.
- Adding `describe "#initialize"` narrows Mutant selection for that method to that group.
- Capture raw `Jekyll.logger.warn` `[topic, message]` pairs. Joined strings hide topic mutations and `self.inspect` leaks.
- After a predecessor merge, re-run Mutant before treating a mutation-CI PR as done.

## PROCESS IMPROVEMENTS

- Judge CI failures with the same rubric as review comments before rework.
- Do not mark a Mutant-CI milestone complete until hosted `Test` is green after the latest rebase.
- Shared Ruby-gem CONTRIBUTING text still disagrees: this repo allows a structure-checked ignore; sibling gems still forbid ignores. Lift the Director's high-bar ignore rule to shared gem guidance.

## TECHNICAL IMPROVEMENTS

- A `JekyllLlmSidecars.warn(message)` helper plus a shared `[topic, message]` capture helper would kill topic mutations once instead of at every warning site.
- Derive CI matrix versions from the gemspec to prevent the next floor drift.
- Manifest rows could carry both public `url` and decoded `dest` from the start.

## NEXT STEPS

- Director reviews and merges PR #38.
- Optional follow-ups: warning-helper refactor; shared Mutant-ignore guidance across Ruby gem repos; issues #25, #26, #27, and #29 remain outside this wave.

## MILESTONE LIST

- [x] #28 CI matrix — PR #33 merged
- [x] #24 notes Liquid — PR #32 merged
- [x] #23 sidecar paths — PR #34 merged
- [x] #20 output false — PR #31 merged
- [x] #19 Mutant on PRs — PR #38 open, CI green

Issue #22 was removed from the original Director list and implemented by Vuap12 as PR #36.

## CROSS-RUN INSIGHTS

Wave 1 PRs shared `spec/generator_spec.rb` and README risk, so each worker stayed scoped to its ticket. #19 depended on the post-merge tree, including later #36. Preflight repeatedly caught tests that could not fail and Jekyll compatibility that looked like redundant code. Mutation CI made those later merges visible: #36 landed 19 survivors that #19 then had to kill.
