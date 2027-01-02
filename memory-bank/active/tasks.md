# Current Task: slobac-audit-fixes (rework 4)

**Complexity:** Level 1

- [x] Check the real destination for Jekyll files (`fix:` commit `fbba527`)
    - What broke: a scope whose path holds a percent-encoded `/` still stopped the build with `Errno::EEXIST` when Jekyll had a file where one of its directories must go.
    - Why: `Generator#skip_message` walked up the URL path, and `%2F` is one path segment in a URL but two on disk.
    - `lib/jekyll-llm-sidecars/generator.rb`: `#skip_message` walks up from the real destination and compares those paths with Jekyll's files. The warning still shows the site-relative path.
    - `spec/generator_spec.rb`: one new example, which failed with `Errno::EEXIST` before the fix.
    - The reviewers' `/blocked/../news/` case now writes its files too. It has no example of its own, on purpose.
- [x] QA: PASS (details in `.qa-validation-status`)
    - Re-ran the suite with enforced coverage, RuboCop, and the full Mutant run: all pass (280 examples, 3581/3581 killed).
    - The new example fails with `Errno::EEXIST` on the library before `fbba527`. Real jekyll-archives builds give the same files and warnings before and after.
    - Advisory: for a scope path that is percent-encoded or has no leading `/`, the warning now names the blocking file as it is on disk (`/tag/café`, not `/tag/caf%C3%A9`). The brief says other warnings stay the same. QA recommends leaving this.
- [ ] Push, then update the PR description
