# Current Task: slobac-audit-fixes (rework 2)

**Complexity:** Level 1

- [x] Correct the second path in the README's "Excluding Pages" list for sites that set `collections_dir` (`fix(docs)` commit `6dba46d`)
    - What was wrong: `Census#candidate_paths` uses `relative_path`, which Jekyll makes relative to `collections_dir` for posts and collection documents. With `collections_dir: stuff`, `/_posts/<file>` matches and `/stuff/_posts/<file>` does not. Pages keep the full path from the site root.
    - Checked by running the census with both forms, with and without `collections_dir`. No test: this is README prose.
- [x] Correct the custom-scopes example (`fix(docs)` commit `21a13fa`, with `spec/readme_spec.rb`)
    - What was wrong: it fell back to `/tags/:name/`, but the jekyll-archives default is `/tag/:name/`. It also ignored `slug_mode`.
    - `spec/readme_spec.rb`: the existing example now expects `tag/foo/llms.txt`, and a new one sets `permalinks.tag` and `slug_mode`. Both failed before the README changed.
    - Checked beside the real jekyll-archives 2.3.0: the scope files and the tag pages share directories with default settings, with `slug_mode: pretty`, and with a custom permalink.
- [x] Correct the `create_collection_scopes` row and the `jekyll serve` sentence (`fix(docs)` commit `242ed0b`)
    - A collection with no included pages gets no scope (`ScopeBuilder#collection_scopes`; confirmed in a build).
    - Jekyll's serve command sets `url` only when `Jekyll.env` is `development`.
- [x] QA: PASS (details in `.qa-validation-status`)
    - Re-ran the suite with enforced coverage, RuboCop, and the full Mutant run: all pass (275 examples, 3493/3493 killed).
    - Confirmed each corrected statement with real builds, including the real jekyll-archives 2.3.0.
    - Planted three faults in the README example: the two custom-scopes examples caught all of them.
    - Advisory: if the archive permalink does not end in `/` and jekyll-archives is enabled, the build stops with `Errno::EEXIST`, for category scopes and for the README example. The README does not mention this. `main` does the same. README corrected after QA (`ca4e600`); the crash itself is unchanged.
