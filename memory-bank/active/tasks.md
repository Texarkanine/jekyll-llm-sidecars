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
- [x] `.rubocop.yml`: set two limits to the measured worst case (AbcSize 38.72 to 26.89, ClassLength 113 to 117)
- [ ] QA
