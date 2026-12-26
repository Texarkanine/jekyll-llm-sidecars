# Current Task: various-issues

* Task ID: various-issues

**Complexity:** Level 4

## Advisory milestone estimates

- Issue #28: L2. CI, gemspec, and docs must agree on supported Ruby and Jekyll.
- Issue #24: L2. Note rendering and whitespace, plus specs that currently expect a trailing space.
- Issue #23: L3. Destination path decoding, occupied-path decision, and per-build state unification.
- Issue #20: L2. Census publication filter and one warning for unpublished collections.
- Issue #19: L3. CI coverage and Mutant gates, plus remaining mutation survivors after wave 1 merges.

## Plan

- [x] Record wave scope, Playbill, and DAG
- [x] Drive wave 1 workers for #28, #24, #23, and #20
  - [x] Provision worktrees and launch `/niko`
  - [x] Drive #28 to Playbill DoD
  - [x] Drive #24 to Playbill DoD
  - [x] Drive #23 to Playbill DoD
  - [x] Drive #20 to Playbill DoD
- [ ] After required merges, drive wave 2 worker for #19
  - [x] Confirm PR #33 and PR #34 merged
  - [x] Provision worktree and launch `/niko` on Gemini Neon
  - [ ] Drive #19 to Playbill DoD
- [ ] Capstone archive
