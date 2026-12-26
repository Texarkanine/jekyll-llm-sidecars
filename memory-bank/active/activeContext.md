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
  - #28: complete; PR https://github.com/Texarkanine/jekyll-llm-sidecars/pull/33 open, landing none
  - #24: complete; PR https://github.com/Texarkanine/jekyll-llm-sidecars/pull/32 open, landing none
  - #23: complete; PR https://github.com/Texarkanine/jekyll-llm-sidecars/pull/34 open, landing none
  - #20: complete; PR https://github.com/Texarkanine/jekyll-llm-sidecars/pull/31 open, landing none

## Next Step
- Drive PR #33 judge worker `b9300932-4941-46b8-9371-4634ed3b3bdb`, then `/niko` rework for surviving findings and the CI failure.
- Drive PR #34 rework worker `583e22cf-5b07-4f85-894d-3d208caedb41`.
- PR #31 and PR #32 are merged. #19 stays paused until PR #33 and PR #34 merge into `main`.
- After those merges, provision the #19 worktree from `origin/main` and launch its worker on Gemini Neon.
