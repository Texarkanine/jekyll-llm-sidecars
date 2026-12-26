# Task: Sidecar paths for escaped URLs (issue #23)

* Task ID: issue-23
* Complexity: Level 2
* Type: bug fix

Write each sidecar at Jekyll's decoded destination path, emit escaped public sidecar links, detect occupation of that decoded path once before links are built, and keep per-build hrefs plus decoded destination files in one module-level `BuildState`.

## Test Plan (TDD)

### Behaviors to Verify

- Escaped space URL: process `my page.md` → file exists at `_site/my page.md`, `_site/my%20page.md` does not exist, `llms.txt` links `https://example.com/my%20page.md`, and the HTML alternate tag uses that same escaped href
- Escaped non-ASCII URL: process `café.md` → file exists at `_site/café.md`, `_site/caf%C3%A9.md` does not exist, `llms.txt` links `https://example.com/caf%C3%A9.md`, and the HTML alternate tag uses that same escaped href
- Permalink literal with spaces and non-ASCII: process `a.md` with `permalink: /my café/` → sidecar file at `_site/my café/index.md`, and `llms.txt` plus the alternate tag use `https://example.com/my%20caf%C3%A9/index.md`
- Fallback HTML page URL: process `two.html` with `permalink: /a b.html` → `llms.txt` links `https://example.com/a%20b.html`
- Occupied decoded sidecar path: source `café.md` with no permalink, plus a separate `occ.html` with `permalink: /café.md` → plugin warns once, leaves `_site/café.md` as the HTML occupant, writes no `_site/caf%C3%A9.md` sidecar, adds no alternate tag on the café HTML page, and the café source page's index entry is `[café.md](https://example.com/caf%C3%A9.html)` rather than a sidecar link. Do not assert `llms.txt` lacks `/caf%C3%A9.md` as a whole file, because the occupant's own entry uses that escaped path
- Existing occupied plain path: `permalink: /about.md` → current occupied-path example stays green
- Rebuild keep: after `site.process` for `my page.md`, run `site.generate` then `site.cleanup` with no write → `_site/my page.md` still exists. Observe keep this way, because a later write would recreate the file even with an empty keep list. Use a root-level file, because the cleaner removes whole directories that hold no Jekyll file
- Rebuild obsolete encoded leftover: plant `_site/my%20page.md`, then `generate` plus `cleanup` → that encoded file is gone
- Rebuild obsolete decoded sidecar: remove `my page.md` from source, then `site.reset`, `site.read`, `site.generate`, and `site.cleanup` → `_site/my page.md` is gone. `generate` alone does not re-read source, so the deleted page would otherwise stay in memory
- Write uses the generate-time decision: occupied sidecar rows are omitted from stored files; `Hooks.write` writes those files and does not rebuild a site-destination set
- Unified state: `Hooks.inject`, `Hooks.keep_destinations`, and `Hooks.write` read one module-level `BuildState`; generate does not call `site.instance_variable_set`; clean still keeps current plugin destinations when the hook receives only the obsolete-path list
- State reset: after a successful build, delete leftover dest files, then a later `build_site` that never generates still makes `Hooks.write` write nothing. `Hooks.inject` is not an observer here, because stored hrefs are keyed by the previous site's page objects
- Nil stored build: cleanup with nil state still deletes leftovers
- Plain sidecar regression: existing generator and hooks examples for `/about.md`, post sidecars, and occupied `/about.md` stay green

### Test Infrastructure

- Framework: RSpec (`bundle exec rspec`)
- Test location: `spec/`
- Conventions: examples nested under `#method` or `.method` describes; site builds through `SiteFixtures#process_site` / `#build_site` / `#read_dest`; Mutant subjects are `JekyllLlmSidecars*`
- New test files: none. Add escaped-URL, permalink-href, occupied-decoded-path, keep/clean, and state-reset examples to `spec/hooks_spec.rb` and/or `spec/generator_spec.rb`. Retarget `spec/hooks_spec.rb` examples that assign `JekyllLlmSidecars.current_destinations`.

## Implementation Plan

Decode and join destination paths only in generate. Keep `Manifest` row paths as Jekyll URL paths. Escape the path part of every public href in `Generator#absolute` with `Jekyll::URL.escape_path(Jekyll::URL.unescape_path(path))`, so already-escaped source URLs stay escaped, permalink literals become escaped, and HTML or occupied-page fallbacks such as `/a b.html` are valid Markdown links. Do not escape `url` or `baseurl`. Destination files use `Jekyll::URL.unescape_path`, matching `Jekyll::Page#destination`.

Adopt the preflight advisory shape: `BuildState` holds hrefs plus one hash of absolute decoded destination to content. The keep list is that hash's keys. Generate is the only plugin code that decodes and joins a path. `Hooks` needs no destination helper.

Each executable step writes only the tests that step's production change will make pass. Do not implement occupation or keep-list decode in the write-path step.

### 1. Decoded sidecar files and escaped links — executable (complete)

- Files: `spec/hooks_spec.rb`, `spec/generator_spec.rb`, `lib/jekyll-llm-sidecars/generator.rb`, `lib/jekyll-llm-sidecars/hooks.rb`

1. Stub tests: add empty examples for `my page.md`, `café.md`, `permalink: /my café/`, and HTML `permalink: /a b.html`
2. Stub interface: none
3. Write tests and run red: assert decoded dest files, no encoded leftover files, escaped sidecar hrefs, and the escaped HTML fallback link `https://example.com/a%20b.html`. Current code writes encoded source-name sidecars and leaves permalink hrefs unescaped, so these examples fail
4. Write code and run green: in `Hooks.write`, join dest with `Jekyll::URL.unescape_path`. Escape hrefs in `Generator#absolute`. Decoding the write path also decodes the current write-time occupation check, because both use the same `dest_path`. Do not yet change `Generator#generate`'s occupation comparison or the keep list

### 2. Occupied decoded sidecar path — executable (complete)

- Files: `spec/hooks_spec.rb`, `lib/jekyll-llm-sidecars/generator.rb`, `lib/jekyll-llm-sidecars/hooks.rb`

1. Stub tests: add an empty occupied-path example with source `café.md` and occupant `occ.html` at `permalink: /café.md`
2. Stub interface: none
3. Write tests and run red: after step 1, write-time occupation may already preserve the occupant and skip the encoded sidecar write. The examples still fail on the café HTML alternate tag and the café source page's index entry, which should be `[café.md](https://example.com/caf%C3%A9.html)`. Do not use a whole-file `llms.txt` exclusion of `/caf%C3%A9.md`. Do not use a single `café.md` with `permalink: /café.md`; that case is already detected today
4. Write code and run green: compare generate-time occupation using the decoded sidecar destination. Keep the existing `/about.md` occupied example green

### 3. Rebuild keep and clean for decoded sidecars — executable (complete)

- Files: `spec/hooks_spec.rb`, `lib/jekyll-llm-sidecars/generator.rb`

1. Stub tests: add empty keep and encoded-leftover examples that call `generate` then `cleanup` and do not write; add an empty removed-source example that calls `reset`, `read`, `generate`, then `cleanup`
2. Stub interface: none
3. Write tests and run red: after step 1, process writes `_site/my page.md`, but the keep list still records the encoded path, so cleanup deletes the decoded sidecar and can leave a planted encoded leftover. The removed-source example is not expected to be red after step 1
4. Write code and run green: record decoded absolute destinations in `JekyllLlmSidecars.current_destinations`. Confirm generate plus cleanup keeps the decoded sidecar and deletes a planted encoded leftover. Confirm reset, read, generate, and cleanup delete the decoded sidecar after the source page is removed

### 4. One occupation decision; write does not recheck — executable (complete)

- Files: `lib/jekyll-llm-sidecars/generator.rb`, `lib/jekyll-llm-sidecars/hooks.rb`, `spec/hooks_spec.rb`

1. Stub tests: keep the occupied-path examples as the observers
2. Stub interface: none
3. Write tests and run red: occupied examples are already green after step 2; this step preserves that behavior while moving the decision
4. Write code and run green: decide occupation in `Generator#generate` before hrefs and files are stored; warn there; omit occupied sidecar rows from published hrefs, sidecar link paths, and files to write. `Hooks.write` writes stored files with no second `site_destinations` scan. Delete `Hooks.sidecar?` and `Hooks.site_destinations`. Keep `Generator#site_destinations` as the single occupation source. Dropping the write-time guard accepts the issue's noted `:lowest` race

### 5. One module-reachable BuildState — executable (complete)

- Files: `lib/jekyll-llm-sidecars/generator.rb`, `lib/jekyll-llm-sidecars/hooks.rb`, `lib/jekyll-llm-sidecars.rb`, `spec/hooks_spec.rb`, `memory-bank/systemPatterns.md`

1. Stub tests: retarget the nil-destinations cleanup example; keep the no-stored-build write example; add an empty reset example that deletes leftover dest files after a prior build, then calls `build_site` and `Hooks.write`
2. Stub interface: replace `JekyllLlmSidecars.current_destinations` with one accessor holding `BuildState`; `BuildState` holds hrefs and a hash of absolute decoded destination to content
3. Write tests and run red: cleanup and write examples that assign or clear `current_destinations` fail until they use the unified accessor. The reset example is a guard for the move to module state and may already pass while state still lives on each site
4. Write code and run green: `Generator#generate` assigns the module accessor and stops calling `site.instance_variable_set`. `Hooks.inject` and `Hooks.write` read that object. `Hooks.keep_destinations` keeps obsolete paths that are keys of `state.files`. Register `:site, :after_reset` to clear the module state, because `Jekyll::Site#initialize` and `#process` both reset before generate. Update the `BuildState` doc comment so it names hrefs and destination files. Update `memory-bank/systemPatterns.md` so it no longer names `current_destinations` or the site ivar

### 6. README sidecar destination contract — prose/policy (complete)

- Files: `README.md`
- No tests: prose/policy artifact

1. In the Sidecars section, state that the sidecar file is written at the decoded destination path, matching Jekyll, while `llms.txt` and the alternate tag use the escaped URL
2. Leave the occupied-path paragraph accurate: occupation is about the destination file Jekyll already wrote

### 7. Suite, lint, and mutation — executable (complete)

- Files: touched `lib/` and `spec/` files; `config/mutant.yml` unchanged

1. Stub tests: none
2. Stub interface: none
3. Write tests and run red: not applicable; this step verifies the completed change
4. Write code and run green: `bundle exec rspec`, `bundle exec rubocop`, then `bundle exec mutant run` on the rewritten subjects. Kill survivors by deleting unobserved behavior or adding an observing example, per CONTRIBUTING

## Technology Validation

No new technology - validation not required. Destination decode uses `Jekyll::URL.unescape_path`. Href escape uses `Jekyll::URL.escape_path` after unescape. Confirmed: `"/my%20page.md"` round-trips; `"/my café/index.md"` becomes `"/my%20caf%C3%A9/index.md"`.

## Dependencies

- Jekyll 4 `URL.unescape_path`, `URL.escape_path`, `Page#destination`, and `:site, :after_reset`
- Existing RSpec site fixtures and occupied-path example
- Issue #23 acceptance criteria as recorded in `projectbrief.md`

## Challenges & Mitigations

- Href vs dest split: Manifest row paths stay URL-form; `Generator#absolute` escapes hrefs and generate stores decoded dest keys
- Occupation currently compares escaped sidecar paths to decoded Jekyll destinations: decode before the include? check
- Clean hook has no site: keep `BuildState` on the module, not on `Jekyll::Site`
- Module state would leak across examples: clear it in `:site, :after_reset`
- `read_dest` joins the given path under `site.dest`: escaped-URL examples must read decoded relative paths such as `/my page.md`
- Warning currently fires at write time: move the single warning to generate when the occupation decision is made
- Keep cannot be observed through a full `process`, because write recreates the file: use `generate` then `cleanup`
- Mutant survivors in the rewritten hook/generator methods: resolve them in step 7 rather than leaving dead `sidecar?` / duplicate destination walks

## Pre-Mortem

- Decoding Manifest row paths would make public links decoded or force a second encode step: keep row paths as URL-form and escape hrefs at generate
- A single-file `permalink: /café.md` occupation example would stay green on current code: use a separate occupant page
- A keep example that calls `process` would pass even with a broken keep list: observe with `generate` plus `cleanup`
- A removed-source example that skips `reset` and `read` would keep the deleted page in memory: re-read before generate
- Unifying state without `:after_reset` would make no-build examples order-dependent: clear state on reset
- Specs that only assert `llms.txt` links would pass while files still land at encoded names: step 1 asserts both the decoded file and the escaped link
- Escaping only sidecar hrefs would leave HTML fallback links broken: step 1 includes `permalink: /a b.html`
- Accept that `escape_path(unescape_path("/a%3Fb.md"))` becomes `/a?b.md`; that permalink spelling is out of scope

## QA Results

**Verdict:** PASS WITH ADVISORY

### Findings

- **Advisory (YAGNI / Doc comment) — `lib/jekyll-llm-sidecars/hooks.rb:33-35`**: `Hooks.write(_site)` no longer uses its parameter after moving to `JekyllLlmSidecars.build_state` with absolute destination keys, and its `# @param site [Jekyll::Site]` YARD tag is stale. Non-blocking because `Hooks` is internal plumbing and the signature still matches `Hooks.inject(site)` and the `:post_write` callback.
- **Advisory (Test DRY) — `spec/hooks_spec.rb:214`**: The new decoded-occupation example extracts `<head>` with an inline regex instead of calling the file's existing `head(html)` helper defined at line 8. Non-blocking.
- **Advisory (Plan deviation / Mutant ignore breadth) — `config/mutant.yml:20-22`**: Step 7 planned `config/mutant.yml` unchanged, while Build added `- send{selector=destination}`. The structural equivalence in Jekyll 4 (`destination(nil) == destination(site.dest)`) is verified and allowed by `CONTRIBUTING.md`, and the deviation is noted in `activeContext.md`. Because Mutant ignores source AST nodes, this pattern skips all 8 mutations of `item.destination(site.dest)` (and any future `.destination` send in `lib/`), though the enclosing `destinations << ...` and `site.each_site_file` mutations remain covered. Non-blocking.
- **Advisory (Comment clarity) — `lib/jekyll-llm-sidecars/generator.rb:139`**: The inline comment explaining that Jekyll 4 `Site#in_dest_dir` ignores `destination`'s argument sits above `item.destination(site.dest)` without referencing the Mutant ignore, which can read confusingly in isolation. Non-blocking.

## Status

- [x] Initialization complete
- [x] Test planning complete (TDD)
- [x] Implementation plan complete
- [x] Technology validation complete
- [x] Pre-Mortem complete
- [x] Preflight
- [x] Build
- [x] QA
- [x] Reflect
