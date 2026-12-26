# Current Task: Rework issue-28 CI YAML assert

**Complexity:** Level 1

## Root cause

`.github/workflows/ci.yaml` wrote `Assert Jekyll version` as an unquoted `run:` scalar. YAML treats a space-then-hash as a comment, so the parsed command ended at `abort("expected`. GitHub Actions then failed with `Syntax error: Unterminated quoted string` and skipped `bundle exec rspec`.

## Test

A spec that loads the workflow YAML and asserts the parsed `run` text would go red only when someone edits that file. That is a change-detector, so this cycle does not add one. Reproduction is a local YAML parse of the `Assert Jekyll version` step.

## Fix

- [x] Rebase `fix/issue-28` onto `origin/main`
- [x] Keep the full assert command in a `|` block so `#{expected}` and `#{Jekyll::VERSION}` stay in the parsed `run` value
- [x] Confirm the parsed command is complete
- [x] Run `bundle exec rspec` and `bundle exec rubocop`
- [ ] Push and wait for green PR checks

## Verification

- Before the fix, `YAML.load_file` returned `bundle exec ruby -e 'require "jekyll"; expected = ENV.fetch("JEKYLL_VERSION"); abort("expected`
- After the fix, the parsed `run` value is the full command, including `#{expected}` and `#{Jekyll::VERSION}`
- `bundle exec rspec`: 179 examples, 0 failures on Jekyll 4.4.1
- `bundle exec rubocop`: 29 files, no offenses
- The same assert command aborts on mismatch and prints the interpolated versions
