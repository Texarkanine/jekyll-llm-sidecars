# Current Task: Preserve reserved encodings in public sidecar hrefs

**Complexity:** Level 1

## Fix

`Generator#absolute` unescaped each path and then called `Jekyll::URL.escape_path`. That round-trip turns `%3F` into `?`, so a permalink `/a%3Fb/` published `https://example.com/a?b/index.md`.

`href_path` now keeps existing `%HH` sequences and percent-encodes remaining unsafe characters, including raw spaces and non-ASCII. Destination files still use `URL.unescape_path`.

## Files

- `lib/jekyll-llm-sidecars/generator.rb`
- `spec/generator_spec.rb`
- `memory-bank/systemPatterns.md`

## Verification

- Catching example failed before the fix: `llms.txt` linked to `https://example.com/a?b/index.md`.
- After the fix: 192 examples, 0 failures, 100% line coverage; RuboCop clean.
- Mutant on rewritten subjects (`Generator#generate`, `#href_path`, `#absolute`, `#destination_path`, `#site_destinations`, `Hooks*`, `BuildState*`) at 100%.
- Full `mutant run` still reports 16 survivors in files this rework did not change (`body.rb`, `preamble.rb`, `scope.rb`, `scope_builder.rb`, `summary.rb`, and `Generator#corpus_text`). Those files match `origin/main`.

## QA Results

PASS. The rework meets the brief. Suite (192 examples, 0 failures, 100% line coverage) and RuboCop are clean; mutant on `#href_path` and `#absolute` killed 104/104.

- Advisory, non-blocking: two branches in `Generator#href_path` both return `token` and could be one condition.
