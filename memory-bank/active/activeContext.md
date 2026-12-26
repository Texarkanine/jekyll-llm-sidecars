# Active Context

## Current Task: Sidecar paths for escaped URLs (issue #23)
**Phase:** QA - COMPLETE (PASS)

## What Was Done
- Wrote sidecars at decoded destination paths and escaped public hrefs in `Generator#absolute`
- Made occupation a single generate-time decision, moved the warning there, and stopped `Hooks.write` from rechecking
- Put hrefs and decoded destination files on module-level `JekyllLlmSidecars.build_state`, cleared on `:site, :after_reset`
- Updated README sidecar destination contract and `memory-bank/systemPatterns.md`
- Completed QA semantic review: PASS WITH ADVISORY; recorded findings in `tasks.md` and `PASS` in `.qa-validation-status`

## Files Modified
- `/home/mobaxterm/worktrees/Texarkanine/jekyll-llm-sidecars/issue-23/lib/jekyll-llm-sidecars/generator.rb`
- `/home/mobaxterm/worktrees/Texarkanine/jekyll-llm-sidecars/issue-23/lib/jekyll-llm-sidecars/hooks.rb`
- `/home/mobaxterm/worktrees/Texarkanine/jekyll-llm-sidecars/issue-23/spec/generator_spec.rb`
- `/home/mobaxterm/worktrees/Texarkanine/jekyll-llm-sidecars/issue-23/spec/hooks_spec.rb`
- `/home/mobaxterm/worktrees/Texarkanine/jekyll-llm-sidecars/issue-23/README.md`
- `/home/mobaxterm/worktrees/Texarkanine/jekyll-llm-sidecars/issue-23/memory-bank/systemPatterns.md`
- `/home/mobaxterm/worktrees/Texarkanine/jekyll-llm-sidecars/issue-23/config/mutant.yml`

## Decisions
- Manifest row paths stay URL-form; generate is the only plugin code that decodes and joins destination paths
- `BuildState.files` is a hash of absolute decoded destination to content; the keep list is that hash's keys
- Occupation observers also live under `Generator#generate` in `spec/generator_spec.rb`, because Mutant selects that subject from those examples only
- `config/mutant.yml` ignores `send{selector=destination}` after a structure check: Jekyll 4 `destination(nil)` equals `destination(site.dest)`

## Deviations
- Step 7 also added generator occupation examples, an `llms.txt` overwrite observer, and the destination ignore above. Pre-existing Mutant survivors in untouched subjects remain; rewritten subjects are at 100%.

## Next Step
- Run `/niko-reflect`. QA passed; Level 2 next phase is Reflect.
