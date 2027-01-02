---
task_id: slobac-audit-fixes
complexity_level: 2
date: 2027-01-01
status: completed
---

# TASK ARCHIVE: Fix the SLOBAC audit findings, README errors, and a build crash

## SUMMARY

All 35 findings of the 2026-12-31 SLOBAC audit of `spec/` are fixed. Four Level 1 reworks followed. They corrected README statements that did not match the plugin, and fixed a build crash (`Errno::EEXIST`) that happened when Jekyll wrote a file where a scope needed a directory. The work is in PR #49.

## REQUIREMENTS

- **Audit (Level 2):** fix all 35 findings. Delete duplicate examples and keep their unique checks. Limit library changes to findings 19 and 29. Leave the audit report untracked.
- **Rework 1:** correct the README path that `excluded_globs` compares for pages, and test a registered scope builder that returns a bare `nil`. Do not run the audit again.
- **Rework 2:** make the README accurate before it merges, starting with `collections_dir`.
- **Rework 3:** fix the archive-permalink crash in the plugin instead of warning about it in the README.
- **Rework 4:** fix the finding that both PR reviewers (CodeRabbit and Cursor) posted, without code for very rare corner cases.
- Every cycle: full line coverage, a clean RuboCop run, no surviving mutants, and no new Mutant ignores.

## IMPLEMENTATION

**Audit**

- Most spec files changed. Titles now match what is checked, weak checks are stronger, and duplicates are gone.
- `lib/jekyll-llm-sidecars/body.rb` uses `config.fetch("liquid")`, so a missing `liquid` config raises a clear `KeyError` (finding 19).
- `lib/jekyll-llm-sidecars/summary.rb` has a comment that a blank excerpt is skipped on purpose (finding 29).

**README**

- `excluded_globs`: pages are compared by relative path, and posts and collection documents by full path. With `collections_dir` set, leave that directory out of the path from the site root.
- Custom-scopes example: uses the jekyll-archives default `/tag/:name/` and follows `slug_mode`.
- A collection with no included pages gets no scope. `jekyll serve` sets `url` only in the `development` environment.

**Crash**

- `lib/jekyll-llm-sidecars/manifest.rb`: a scope path that ends in `.html` puts its files in the directory without `.html`.
- `lib/jekyll-llm-sidecars/generator.rb`: `#writable_rows` and `#skip_message` warn about and drop each output that has no room, because Jekyll writes a file at a sidecar's path or at any directory above an output. The check walks up from the real destination, not the URL path. The two differ when a path holds a percent-encoded `/`.
- `.rubocop.yml`: AbcSize limit 38.72 to 26.89, and ClassLength limit 113 to 118, both the measured worst case.
- `memory-bank/productContext.md`: new constraint, never stop the build because a Jekyll file is where a scope's directory must go.

**Behavior changes for existing sites**

- If a scope path ends in `.html` and the build already worked, its files move from `/category/news.html/` to `/category/news/`.
- Scopes at both `/x/news.html` and `/x/news/` now share a directory, so they raise `Manifest::Collision`.

## TESTING

- Final state: 280 examples (281 before the task), 470/470 lines covered, RuboCop clean, and Mutant 3581/3581 killed with no timeouts.
- QA passed in every cycle. Its advisories led to the `collections_dir`, trailing-slash, and nested-scope fixes.
- For the audit, 15 planted faults: every old example missed its fault, and every new example caught it.
- All five new crash examples failed on the old library.
- Real builds with jekyll-archives 2.3.0 finish for `/category/:name/`, `/category/:name.html`, and `/category/:name`. The last two crashed before.

## LESSONS LEARNED

- Mutant shows whether an "over-specified" or "vacuous" example can go. Two examples that the audit suggested deleting were the only ones killing a mutant.
- `Jekyll::Page#path` is relative to the source, but `Jekyll::Document#path` is absolute.
- A spec that runs a README example can lock in a wrong statement. This one built without jekyll-archives, so it never noticed the wrong default directory.
- Compare paths in the space where they are used. The crash check first walked the URL path, and a percent-encoded `/` got past it.
- `Pathname#find` walks the real disk. Map the paths to strings before searching them, or a mutation can run until Mutant's timeout.

## PROCESS IMPROVEMENTS

- Run the old and new example against the same planted fault. This confirms the finding and proves the fix in one step.
- When a README warning would cover for a plugin bug, fix the bug in the same branch.
- A reviewer's example can be too rare to matter while its cause is real. Look for the cause before dismissing the finding.

## TECHNICAL IMPROVEMENTS

None. The suite's structure was sound, and the findings were local.

## NEXT STEPS

None required. One known limit was left alone: a directory from an earlier build in `_site` stops Jekyll with `Errno::EISDIR` when a file now has that name. Jekyll does this without the plugin too, and a fix would delete directories that may hold `keep_files`. Deleting `_site` or running `jekyll clean` clears it.
