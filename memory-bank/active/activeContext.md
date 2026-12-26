# Active Context

* Task ID: various-issues

## Current Task: various-issues
**Phase:** WAVE 1 - COMPLETE; WAVE 2 PAUSED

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
- Wait for the Director to merge PR #33 (#28), PR #32 (#24), and PR #34 (#23) into `main`.
- PR #31 (#20) is also open; #19 does not depend on it.
- After those three merges, provision the #19 worktree from `origin/main` and launch its worker on Gemini Neon.
