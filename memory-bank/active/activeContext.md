# Active Context

- **Current Task:** Align gemspec support claims with CI for issue #28
- **Phase:** QA - COMPLETE (PASS)
- **What Was Done:** Raised the gemspec Jekyll floor to `>= 4.4.0`, taught `Gemfile` to honor `JEKYLL_VERSION`, added CI jobs `Test Ruby 3.3` and `Test Jekyll 4.4.0`, and updated README, CONTRIBUTING, and tech context. Verified all semantic review criteria (KISS, DRY, YAGNI, Completeness, Regression, Integrity, Documentation). Local suite: 157 examples, 0 failures, 100% line coverage; RuboCop clean.
- **Files Modified:**
  - `/home/mobaxterm/worktrees/Texarkanine/jekyll-llm-sidecars/issue-28/jekyll-llm-sidecars.gemspec`
  - `/home/mobaxterm/worktrees/Texarkanine/jekyll-llm-sidecars/issue-28/Gemfile`
  - `/home/mobaxterm/worktrees/Texarkanine/jekyll-llm-sidecars/issue-28/Gemfile.lock`
  - `/home/mobaxterm/worktrees/Texarkanine/jekyll-llm-sidecars/issue-28/.github/workflows/ci.yaml`
  - `/home/mobaxterm/worktrees/Texarkanine/jekyll-llm-sidecars/issue-28/README.md`
  - `/home/mobaxterm/worktrees/Texarkanine/jekyll-llm-sidecars/issue-28/CONTRIBUTING.md`
  - `/home/mobaxterm/worktrees/Texarkanine/jekyll-llm-sidecars/issue-28/memory-bank/techContext.md`
- **Decisions:** Left CI floor values hardcoded, as planned. Did not add `bigdecimal`.
- **Deviations:** None.
- **Next Step:** Run /niko-reflect.
