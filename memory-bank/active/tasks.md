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
- [x] Push and wait for green PR checks

## Verification

- Before the fix, `YAML.load_file` returned `bundle exec ruby -e 'require "jekyll"; expected = ENV.fetch("JEKYLL_VERSION"); abort("expected`
- After the fix, the parsed `run` value is the full command, including `#{expected}` and `#{Jekyll::VERSION}`
- `bundle exec rspec`: 179 examples, 0 failures on Jekyll 4.4.1
- `bundle exec rubocop`: 29 files, no offenses
- The same assert command aborts on mismatch and prints the interpolated versions

## QA Results

**Verdict:** PASS

### Findings

- **Advisory (non-blocking):** The final checklist item (`Push and wait for green PR checks`) remained unchecked in `tasks.md` because the commit preceded pushing `7cbc0d2`; verified independently that `origin/fix/issue-28` is at `7cbc0d2`, rebased onto `origin/main` (`8f8ed48`), and all PR #33 checks (`ruby-version`, `Test`, `Test Ruby 3.3`, `Test Jekyll 4.4.0`) pass.
- **KISS / DRY / YAGNI / Completeness / Regression / Integrity / Documentation:** No blocking issues. Moving `Assert Jekyll version` into a YAML `|` block in `.github/workflows/ci.yaml` is the minimal, idiomatic fix; `YAML.load_file` preserves the complete Ruby command including `#{expected}` and `#{Jekyll::VERSION}`, the `Test Jekyll 4.4.0` CI job installed Jekyll 4.4.0 and ran all 179 specs with 0 failures (100% coverage), local `bundle exec rspec` and `bundle exec rubocop` pass, and omitting a workflow-YAML spec avoids adding a change-detector.

