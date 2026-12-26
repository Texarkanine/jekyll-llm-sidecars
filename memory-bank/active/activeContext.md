# Active Context

* Task ID: various-issues

## Current Task: various-issues
**Phase:** WAVE 1 - IN-PROGRESS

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
  - #23: `7ba27cb7-bd98-48f3-8217-b85cbefed6ec` preflight PASS WITH ADVISORY; build `83b71df0-3468-45b1-b3f8-d94808b09883`
  - #20: complete; PR https://github.com/Texarkanine/jekyll-llm-sidecars/pull/31 open, landing none

## Next Step
- Drive each wave 1 worker through natural `/niko` breakpoints.
- Keep #19 paused until #28, #24, and #23 merge into `main`.
- Issue #19 is updated for that later worker: current `Test` job, wave order, and a historical Mutant snapshot.
- When #19 starts, launch its worker on Gemini Neon.
