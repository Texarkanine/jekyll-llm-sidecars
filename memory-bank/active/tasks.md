# Task: Sidecar paths for escaped URLs (issue #23)

* Task ID: issue-23
* Complexity: Level 2
* Type: bug fix

Write each sidecar at Jekyll's decoded destination path, keep public sidecar links escaped, detect occupation of that decoded path once before links are built, and keep per-build hrefs, files, and clean-keep destinations in one module-reachable `BuildState`.

## Test Plan (TDD)

### Behaviors to Verify

- Escaped space URL: process `my page.md` → file exists at `_site/my page.md`, `_site/my%20page.md` does not exist, `llms.txt` links `https://example.com/my%20page.md`, and the HTML alternate tag uses that same escaped href
- Escaped non-ASCII URL: process `café.md` → file exists at `_site/café.md`, `_site/caf%C3%A9.md` does not exist, `llms.txt` links `https://example.com/caf%C3%A9.md`, and the HTML alternate tag uses that same escaped href
- Occupied decoded sidecar path: a page with `permalink: /café.md` occupies that destination → plugin warns once, leaves the HTML file, writes no sidecar, adds no alternate tag, and `llms.txt` links the page URL rather than a sidecar
- Existing occupied plain path: `permalink: /about.md` → current occupied-path example stays green
- Rebuild keep: second `site.process` after a spaced-URL build → `_site/my page.md` still exists with current sidecar content
- Rebuild obsolete encoded leftover: plant `_site/my%20page.md` from an older build, then rebuild → that encoded file is gone and the decoded sidecar remains
- Rebuild obsolete decoded sidecar: remove `my page.md` from source and rebuild → `_site/my page.md` is gone
- Write uses the generate-time decision: after generate, occupation is already reflected in stored files; `Hooks.write` writes those files and does not rebuild a site-destination set
- Unified state: `Hooks.inject`, `Hooks.keep_destinations`, and `Hooks.write` read one module-level `BuildState`; generate does not call `site.instance_variable_set`; clean still keeps current plugin destinations when the hook receives only the obsolete-path list
- Nil stored build: `Hooks.write` / `Hooks.inject` with no stored state still no-op; cleanup with nil keep-list still deletes leftovers
- Plain sidecar regression: existing generator and hooks examples for `/about.md`, post sidecars, and occupied `/about.md` stay green

### Test Infrastructure

- Framework: RSpec (`bundle exec rspec`)
- Test location: `spec/`
- Conventions: examples nested under `#method` or `.method` describes; site builds through `SiteFixtures#process_site` / `#build_site` / `#read_dest`; Mutant subjects are `JekyllLlmSidecars*`
- New test files: none. Add escaped-URL, occupied-decoded-path, and rebuild examples to `spec/hooks_spec.rb` and/or `spec/generator_spec.rb`. Retarget `spec/hooks_spec.rb` examples that assign `JekyllLlmSidecars.current_destinations`. Add or extend a `BuildState` describe if generate/hooks specs cannot observe the stored hrefs, files, and keep list.

## Implementation Plan

Decode only at the destination boundary. Keep `Manifest` row paths and public hrefs as Jekyll URL paths (`item.url` form). Convert with `Jekyll::URL.unescape_path` when joining `site.dest`, matching `Jekyll::Page#destination`. Apply that decode to every plugin destination write and keep-path, including indexes, so one rule covers all files. `Jekyll::URL.unescape_path("/about.md")` is already a no-op.

### 1. Decoded sidecar files and escaped links — executable

- Files: `spec/hooks_spec.rb`, `spec/generator_spec.rb`, `lib/jekyll-llm-sidecars/generator.rb`, `lib/jekyll-llm-sidecars/hooks.rb`

1. Stub tests: add empty examples for `my page.md` and `café.md` that will assert decoded dest files and escaped links
2. Stub interface: add a private destination helper on `Generator` and `Hooks` only if a shared decode+join signature is required; otherwise keep the existing `Jekyll.sanitized_path(site.dest, path)` call sites
3. Write tests and run red: process the two pages; expect decoded files, no encoded files, escaped `llms.txt` links, escaped alternate tags. Current code writes encoded files, so these examples fail
4. Write code and run green: join dest paths with `Jekyll::URL.unescape_path` before `sanitized_path` in generate keep-list construction, occupation comparison, and `Hooks.write`. Leave `absolute(site, path)` and sidecar hrefs on the escaped row path

### 2. Occupied decoded sidecar path — executable

- Files: `spec/hooks_spec.rb`, `lib/jekyll-llm-sidecars/generator.rb`

1. Stub tests: add an empty occupied-path example for `permalink: /café.md`
2. Stub interface: none beyond the destination helper from step 1
3. Write tests and run red: expect one warning, HTML left in place, no alternate tag, index links the page URL. Current occupation compares encoded sidecar paths to decoded Jekyll destinations, so this fails
4. Write code and run green: compare `occupied` with the decoded sidecar destination. Keep the existing `/about.md` occupied example green

### 3. Rebuild keep and clean for decoded sidecars — executable

- Files: `spec/hooks_spec.rb`, `lib/jekyll-llm-sidecars/generator.rb`, `lib/jekyll-llm-sidecars/hooks.rb`

1. Stub tests: add empty rebuild examples for keep, encoded leftover removal, and source-page removal
2. Stub interface: none
3. Write tests and run red: keep/rebuild currently records encoded keep-paths, so a decoded sidecar is not the path clean preserves; leftover encoded files may also survive incorrectly
4. Write code and run green: store decoded absolute destinations in the keep list used by `Hooks.keep_destinations`. Confirm a second process rewrites the decoded sidecar and that removing the source page lets clean delete it

### 4. One occupation decision; write does not recheck — executable

- Files: `lib/jekyll-llm-sidecars/generator.rb`, `lib/jekyll-llm-sidecars/hooks.rb`, `spec/hooks_spec.rb`

1. Stub tests: keep the occupied-path examples as the observers; add an empty example only if write-time skipping is still separately observable after generate omits occupied sidecars
2. Stub interface: none
3. Write tests and run red: occupied examples already require one warning and no sidecar write. After generate starts omitting occupied sidecars from `files`, a remaining write-time check is redundant
4. Write code and run green: decide occupation in `Generator#generate` before hrefs and files are stored; warn there; omit occupied sidecar rows from published hrefs, sidecar link paths, files to write, and keep destinations. `Hooks.write` writes `state.files` with no second `site_destinations` scan. Delete `Hooks.sidecar?` and `Hooks.site_destinations`. Keep `Generator#site_destinations` as the single occupation source. Dropping the write-time guard accepts the issue's noted `:lowest` race

### 5. One module-reachable BuildState — executable

- Files: `lib/jekyll-llm-sidecars/generator.rb`, `lib/jekyll-llm-sidecars/hooks.rb`, `lib/jekyll-llm-sidecars.rb`, `spec/hooks_spec.rb`

1. Stub tests: retarget the nil-destinations cleanup example; keep the no-stored-build inject/write examples; add an empty example only if inject/write/clean cannot be observed through `process_site` after the ivar is removed
2. Stub interface: replace `JekyllLlmSidecars.current_destinations` with one accessor holding `BuildState`; extend `BuildState` to hold hrefs, files to write, and absolute destinations to keep
3. Write tests and run red: cleanup and write examples that assign or clear `current_destinations` fail until they use the unified accessor; generate still sets `@llm_sidecars` until production code changes
4. Write code and run green: `Generator#generate` assigns the module accessor and stops calling `site.instance_variable_set`. `Hooks.inject`, `Hooks.keep_destinations`, and `Hooks.write` read that object. Clean still has no site. Update the `BuildState` doc comment so it names hrefs, files to write, and destinations to keep

### 6. README sidecar destination contract — prose/policy

- Files: `README.md`
- No tests: prose/policy artifact

1. In the Sidecars section, state that the sidecar file is written at the decoded destination path, matching Jekyll, while `llms.txt` and the alternate tag keep the escaped URL
2. Leave the occupied-path paragraph accurate: occupation is about the destination file Jekyll already wrote

### 7. Suite, lint, and mutation — executable

- Files: touched `lib/` and `spec/` files; `config/mutant.yml` unchanged

1. Stub tests: none
2. Stub interface: none
3. Write tests and run red: not applicable; this step verifies the completed change
4. Write code and run green: `bundle exec rspec`, `bundle exec rubocop`, then `bundle exec mutant run` on the rewritten subjects. Kill survivors by deleting unobserved behavior or adding an observing example, per CONTRIBUTING

## Technology Validation

No new technology - validation not required. Destination decode uses `Jekyll::URL.unescape_path`, already used by Jekyll 4.4.1 `Page#destination`. Confirmed: `"/my%20page.md"` → `"/my page.md"`, `"/caf%C3%A9.md"` → `"/café.md"`.

## Dependencies

- Jekyll 4 `URL.unescape_path` and `Page#destination` decoded paths
- Existing RSpec site fixtures and occupied-path example
- Issue #23 acceptance criteria as recorded in `projectbrief.md`

## Challenges & Mitigations

- Href vs dest split: keep Manifest/link paths escaped and decode only when touching `site.dest`, so links stay in the form a server decodes
- Occupation currently compares escaped sidecar paths to decoded Jekyll destinations: decode before the include? check, and do that check once in generate
- Clean hook has no site: keep `BuildState` on the module, not on `Jekyll::Site`
- `read_dest` joins the given path under `site.dest`: escaped-URL examples must read decoded relative paths such as `/my page.md`
- Warning currently fires at write time: move the single warning to generate when the occupation decision is made, and keep the occupied-path examples asserting one warning
- Mutant survivors in the rewritten hook/generator methods: resolve them in step 7 rather than leaving dead `sidecar?` / duplicate destination walks

## Pre-Mortem

- Decoding Manifest row paths would make public links decoded or force a second encode step: already covered by the href vs dest Challenge; keep row paths escaped
- Unifying state but leaving write-time occupation would miss the "decision made once" criterion: step 4 removes the second scan
- Specs that only assert `llms.txt` links would pass while files still land at encoded names: step 1 asserts both the decoded file and the escaped link
- Rebuild examples that never plant an encoded leftover would miss the upgrade path named in the issue: step 3 plants `_site/my%20page.md`

## Status

- [x] Initialization complete
- [x] Test planning complete (TDD)
- [x] Implementation plan complete
- [x] Technology validation complete
- [x] Pre-Mortem complete
- [ ] Preflight
- [ ] Build
- [ ] QA
