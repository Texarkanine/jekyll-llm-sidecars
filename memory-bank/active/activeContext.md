# Active Context

* Task ID: various-issues

## Current Task: various-issues
**Phase:** POST-PR REWORK - IN-PROGRESS

## What Was Done
- Director approved the wave: #28, #24, #23, #20, then #19. Non-draft PRs. Landing none.
- Issue #22 left for Vuap12 and removed from the pool.
- Playbill resolved to basic workflow with default slots.
- Wave 1 worktrees:
  - #28: `/home/mobaxterm/worktrees/Texarkanine/jekyll-llm-sidecars/issue-28` (`fix/issue-28`)
  - #24: `/home/mobaxterm/worktrees/Texarkanine/jekyll-llm-sidecars/issue-24` (`fix/issue-24`)
  - #23: `/home/mobaxterm/worktrees/Texarkanine/jekyll-llm-sidecars/issue-23` (`fix/issue-23`)
  - #20: `/home/mobaxterm/worktrees/Texarkanine/jekyll-llm-sidecars/issue-20` (`fix/issue-20`)
- Initial `/niko` workers launched for wave 1:
  - #28: rework complete; PR https://github.com/Texarkanine/jekyll-llm-sidecars/pull/33 open, CI green, landing none
  - #24: complete; PR https://github.com/Texarkanine/jekyll-llm-sidecars/pull/32 merged
  - #23: complete; PR https://github.com/Texarkanine/jekyll-llm-sidecars/pull/34 open, landing none
  - #20: complete; PR https://github.com/Texarkanine/jekyll-llm-sidecars/pull/31 merged

## Next Step
- PR #33 rework complete; CI green; mergeable. Landing none. Waiting on the Director to merge.
- PR #34 rework `/niko` complete; harvested `reflection-issue-23-rework.md`; archive worker `3ce57c25-d8c2-45dd-9305-2118ef153ea3`.
- PR #31 and PR #32 are merged. #19 stays paused until PR #33 and PR #34 merge into `main`.
- After those merges, provision the #19 worktree from `origin/main` and launch its worker on Gemini Neon.
