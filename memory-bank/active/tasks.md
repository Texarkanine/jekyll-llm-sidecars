# Task: Issue 19 Rework — Resolve Post-Rebase Mutant Survivors

* Task ID: issue-19-rework
* Complexity: Level 2
* Type: simple enhancement (rework)

Resolve all 19 surviving Mutant mutations across 5 subjects introduced or surfaced by merged PR #36 (`04694d1`) after rebasing `ci/issue-19` onto `origin/main`: 17 survivors via Bucket B observing examples in `spec/census_spec.rb` and `spec/configuration_spec.rb`, and 2 survivors via a Bucket A simplification removing a redundant `.uniq` in `JekyllLlmSidecars::Census#warn_unwritable_collections`. Zero new Mutant ignores are needed.

## Survivor Triage

| Subject | Alive | Bucket | Root Cause & Resolution |
| --- | --- | --- | --- |
| `JekyllLlmSidecars::Census#warn_unknown_labels` | 4 (`8bb50`, `ee53b`, `19e9b`, `5dbb2`) | B (observing spec) | `warnings_for` joins args with `" "` and the spec only asserts `include('"post"')`; `self.inspect` also contains `"post"` via `@configuration`, and the `"Jekyll LLM Sidecars:"` topic arg was unchecked. Capture raw `args` in `warnings_for` and assert the exact `[topic, message]` pair. |
| `JekyllLlmSidecars::Census#warn_unwritable_collections` | 2 (`cdf45`, `7cb58`) | A (simplify) | Leftover `.uniq` from PR #31 before PR #36 added `.uniq` to `Configuration#include`. `Census#documents` and `Census#warn_unknown_labels` already iterate `@configuration.include` directly. Remove `.uniq` so `warn_unwritable_collections` uses `@configuration.include.each`. |
| `JekyllLlmSidecars::Configuration#initialize` | 1 (`39f67`) | B (observing spec) | PR #36 added `describe "#initialize"`, narrowing Mutant's test selection for `#initialize` to those 5 examples, none of which pass a `Hash` subclass. Add a `Hash` subclass example inside `describe "#initialize"` asserting the flag value is read (`configuration.markdown == false`). |
| `JekyllLlmSidecars::Configuration#warn_non_mapping` | 7 (`59970`, `26dee`, `c718e`, `a19cd`, `c2876`, `d0118`, `482be`) | B (observing spec) | Spec did not assert no warning for a `Hash` subclass (`59970`), did not check the `"Jekyll LLM Sidecars:"` topic arg (`26dee`, `c718e`, `a19cd`), and only matched `"should be a mapping"` without `got TrueClass` (`c2876`, `d0118`, `482be`). Capture raw `args` in `warnings_for`, assert the exact `[topic, message]` pair for non-mapping input, and assert `warnings == []` in the `Hash` subclass example. |
| `JekyllLlmSidecars::Configuration#warn_unknown_keys` | 5 (`aac64`, `ed729`, `a496b`, `2867b`, `7c84e`) | B (observing spec) | No example placed a known key before an unknown key (`next` -> `break`, `aac64`); topic arg was unchecked (`ed729`, `a496b`, `2867b`); and `self.inspect` contained `'"include_path"'` via `@block` (`7c84e`). Assert exact `[topic, message]` pair and add an example with a known key before an unknown key. |

## Test Plan (TDD)

### Behaviors to Verify

- **Census unknown label warning contract**: `Census.call` with `include_paths: %w[pages post post]` logs exactly one warning to `Jekyll.logger.warn` with topic `"Jekyll LLM Sidecars:"` and message `'Unknown include_paths label "post"; no such collection, it will be ignored'` (not `self.inspect`, not missing/nil/empty topic).
- **Census unwritable collection deduplication preservation**: `Census.call` with `include_paths: %w[pages posts notes notes]` where `notes` has `output: false` still logs exactly one warning naming `"notes"` via `Configuration#include` deduplication after removing the redundant `.uniq` in `warn_unwritable_collections`.
- **Configuration unknown option warning contract**: `Configuration.new` with `{ "include_path" => %w[pages] }` logs exactly one warning to `Jekyll.logger.warn` with topic `"Jekyll LLM Sidecars:"` and message `'Unknown llm_sidecars option "include_path"; it will be ignored'`.
- **Configuration known key before unknown key (edge case)**: `Configuration.new` with `{ "create_markdown" => true, "include_path" => %w[pages] }` does not stop scanning at the known key and still logs the warning for `"include_path"` with topic `"Jekyll LLM Sidecars:"`.
- **Configuration non-mapping warning contract**: `Configuration.new` with `llm_sidecars: true` logs exactly one warning to `Jekyll.logger.warn` with topic `"Jekyll LLM Sidecars:"` and message `"llm_sidecars should be a mapping of options, got TrueClass; ignoring it"`.
- **Configuration Hash subclass initialization and no-warning contract (edge case)**: `Configuration.new` with a `Class.new(Hash)` containing `"create_markdown" => false` emits no warnings (`[]`) and reads `configuration.markdown` as `false` (tested inside `describe "#initialize"` so Mutant selects it for `#initialize` as well as `#warn_non_mapping`).

### Test Infrastructure

- Framework: RSpec (`bundle exec rspec`, CI gate `ENFORCE_COVERAGE=1 bundle exec rspec`), RuboCop (`bundle exec rubocop`), Mutant 0.17 (`bundle exec mutant run`)
- Test location: `spec/census_spec.rb`, `spec/configuration_spec.rb`
- Conventions: Nested under `.call` / `#initialize` describes for Mutant expression selection; double-quoted string literals unless string contains double quotes; stub `Jekyll.logger` (collaborator) via `warnings_for` helper, never stub SUT or call private methods with `send`
- New test files: none

## Implementation Plan

### 1. Kill 13 Configuration survivors via observing examples — executable

- Files: `spec/configuration_spec.rb`

1. Stub tests: In `spec/configuration_spec.rb` under `describe "#initialize"`, add empty `it` stubs for `"warns about an unknown option that follows a known option"` and `"accepts a hash subclass without a non-mapping warning"`.
2. Stub interface: No production interface changes required (`lib/jekyll-llm-sidecars/configuration.rb` is already correct; all 13 survivors are Bucket B missing test assertions).
3. Write tests and run red: Update `warnings_for` in `spec/configuration_spec.rb` to capture raw `args` arrays (`warnings << args`), tighten `"warns once about one unknown option"` and `"warns once when llm_sidecars is not a mapping"` to assert exact `[topic, message]` arrays, and fill in both new examples inside `describe "#initialize"`. Verify the mutation baseline was red (13 alive across `Configuration#initialize`, `#warn_non_mapping`, `#warn_unknown_keys`) before these specs.
4. Write code and run green: No production code edits required for `Configuration`; run `bundle exec rspec spec/configuration_spec.rb` and targeted `bundle exec mutant run 'JekyllLlmSidecars::Configuration*'` to confirm all 13 Configuration survivors are killed (0 alive).

### 2. Kill 6 Census survivors via observing spec and redundant `.uniq` removal — executable

- Files: `spec/census_spec.rb`, `lib/jekyll-llm-sidecars/census.rb`

1. Stub tests: No new `it` block needed (`spec/census_spec.rb` already has `"warns once about a repeated unknown include label"` and `"warns once and names a listed collection that Jekyll does not write"` under `describe ".call"`).
2. Stub interface: No signature changes (`Census#warn_unwritable_collections` remains a private zero-arg method).
3. Write tests and run red: In `spec/census_spec.rb`, update `warnings_for` to capture raw `args` arrays (`warnings << args`) and tighten `"warns once about a repeated unknown include label"` to assert the exact `[topic, message]` pair `[["Jekyll LLM Sidecars:", 'Unknown include_paths label "post"; no such collection, it will be ignored']]`. Run `bundle exec rspec spec/census_spec.rb` and targeted `bundle exec mutant run 'JekyllLlmSidecars::Census*'` to confirm `warn_unknown_labels` drops to 0 alive while `warn_unwritable_collections` remains red with 2 alive mutations on `.uniq`.
4. Write code and run green: In `lib/jekyll-llm-sidecars/census.rb`, change `@configuration.include.uniq.each` to `@configuration.include.each` in `warn_unwritable_collections`. Run `bundle exec rspec spec/census_spec.rb` and targeted `bundle exec mutant run 'JekyllLlmSidecars::Census*'` to confirm 0 alive mutations.

### 3. Full verification gates and push — executable

- Files: none (verification of repository state)

1. Run `ENFORCE_COVERAGE=1 bundle exec rspec` (must pass with 100% line coverage).
2. Run `bundle exec rubocop` (must pass with 0 offenses).
3. Run full `bundle exec mutant run` (must exit 0 with 0 alive, 0 timeouts, 100.00% coverage).
4. After QA and Reflect complete, push `ci/issue-19` to `origin`.

## Technology Validation

No new technology - validation not required.

## Dependencies

- Existing Ruby 3.4.7 + Bundler environment in `/home/mobaxterm/worktrees/Texarkanine/jekyll-llm-sidecars/issue-19`
- No new gems or configuration changes

## Challenges & Mitigations

- **Mutant expression selection excludes examples outside `#initialize`**: Putting the `Hash` subclass example inside `describe "#initialize"` (not only `#markdown`) ensures Mutant selects it for `Configuration#initialize` as well as `Configuration#warn_non_mapping`.
- **Single vs double quotes under RuboCop `Style/StringLiterals`**: Using single-quoted literals only when strings contain double quotes (e.g. `'Unknown include_paths label "post"; ...'`) matches existing lines in `spec/census_spec.rb` and `spec/configuration_spec.rb`; verify with `bundle exec rubocop`.
- **Removing `.uniq` in `Census#warn_unwritable_collections` relies on `Configuration#include` deduplication**: Verified every caller of `Census.call` (`Generator#generate`, `census_spec`, `manifest_spec`, `scope_spec`) passes a `Configuration` instance, and `Census#documents` and `Census#warn_unknown_labels` already rely on `Configuration#include` returning unique labels.
- **No accidental mutation regressions from tightening `warnings_for`**: All other callers of `warnings_for` in `spec/census_spec.rb` and `spec/configuration_spec.rb` only assert `.to eq([])` or `.size == 2`, which remain valid when `warnings` holds argument arrays.

## Pre-Mortem

- **Removing `.uniq` from `warn_unwritable_collections` introduces a new survivor on `@configuration.include.each` (e.g. `reverse_each`)**: Checked `warn_unknown_labels`, which already uses `@configuration.include.each` with zero survivors on `.each`; targeted Mutant run on `JekyllLlmSidecars::Census*` will verify immediately.
- **Exact warning string assertions break if RuboCop line length (>120 chars) forces awkward wrapping**: Both exact warning strings fit comfortably under 120 characters when indented on their own line inside `expect(warnings).to eq([...])`; `bundle exec rubocop` will verify.
- **Pushing branch before QA/Reflect leaves `memory-bank/active` unpushed or skips QA**: Plan sequences Build -> QA -> Reflect -> push so the pushed branch contains verified code, green checks, and complete Niko artifacts.

## Status

- [x] Initialization complete
- [x] Test planning complete (TDD)
- [x] Implementation plan complete
- [x] Technology validation complete
- [x] Pre-Mortem complete
- [x] Preflight
- [x] Build
- [x] QA

## QA Results

**Result:** PASS (see `memory-bank/active/.qa-validation-status`)

- All 19 survivors were resolved to plan with no Mutant ignores. 17 were killed by observing specs and 2 by removing the redundant `.uniq` in `Census#warn_unwritable_collections`.
- An independent rerun passed all three gates. RSpec ran 213 examples with 0 failures and 430/430 lines covered. RuboCop reported 0 offenses. Mutant killed 3175/3175 mutations with 0 alive and 0 timeouts.
- Advisory: `#markdown` "reads flags from a hash subclass" is now redundant with the new `#initialize` Hash subclass example. This is non-blocking.
