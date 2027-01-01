# Current Task: slobac-audit-fixes (rework 3)

**Complexity:** Level 1

- [x] Stop the `Errno::EEXIST` crash (`fix:` commit `08c5a4e`)
    - What broke: with jekyll-archives making category pages, `permalinks.category` set to `/x/:name.html` or `/x/:name` stopped the build.
    - Why: the plugin made a directory for the scope files at a path where Jekyll had already written the archive page as a file.
    - `lib/jekyll-llm-sidecars/manifest.rb`: `#output_path` drops `.html` from the prefix, so `/x/foo.html` gives `/x/foo/llms.txt`. This also covers custom scopes.
    - `lib/jekyll-llm-sidecars/generator.rb`: `#writable_rows` warns about and drops rows that have no room. It now holds the existing occupied-sidecar check and the new check for a directory that is a Jekyll file.
    - `spec/manifest_spec.rb`, `spec/generator_spec.rb`: three new examples. All failed before the fix, two of them with `Errno::EEXIST`.
    - Checked with the real jekyll-archives 2.3.0: `/x/:name/`, `/x/:name.html`, and `/x/:name`, with category pages on and off, each built twice without error.
- [x] README: removed the "must end in `/`" sentences and described where the files go
- [x] `.rubocop.yml`: set two limits to the measured worst case (AbcSize 38.72 to 26.89, ClassLength 113 to 118)
- [x] QA: PASS (details in `.qa-validation-status`)
    - Re-ran the suite with enforced coverage, RuboCop, and the full Mutant run: all pass (278 examples, 3561/3561 killed).
    - Built all three permalink styles with the real jekyll-archives 2.3.0 on the old and new library: the old one stops with `Errno::EEXIST`, and the new one finishes.
    - Advisory: a leftover directory in `_site` can still stop a build with `Errno::EISDIR`, for example after changing `/x/:name/` to `/x/:name`. Jekyll does this without the plugin too; `jekyll clean` fixes it.
    - Advisory: a custom scope nested below a Jekyll file (`/x/news/sub/`) still stops with `Errno::EEXIST`, as before. Fixed after QA in `32ecc56`, with a fourth new example.
    - Advisory: scopes at `/x/news.html` and `/x/news/` now raise `Manifest::Collision`, because they share a directory.
