# Active Context

- **Current Task:** Align gemspec support claims with CI for issue #28
- **Phase:** BUILD - COMPLETE
- **What Was Done:** Raised the gemspec Jekyll floor to `>= 4.4.0`, taught `Gemfile` to honor `JEKYLL_VERSION`, added CI jobs `Test Ruby 3.3` and `Test Jekyll 4.4.0`, and updated README, CONTRIBUTING, and tech context. Local suite: 157 examples, 0 failures on Ruby 3.4.7 with lockfile Jekyll 4.4.1, Ruby 3.3.11 with lockfile Jekyll 4.4.1, and Ruby 3.3.11 with Jekyll 4.4.0. RuboCop clean.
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
- **Next Step:** Spawn QA.
