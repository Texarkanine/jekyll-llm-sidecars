# Project Brief

## User Story

As someone reading `jekyll-llm-sidecars` configuration or Ruby code, I want every name to state what kind of value it holds (on/off, or a list and what that list holds) and every output to have one consistent name everywhere, so that I guess right without reading the implementation.

Canonical issue: [Texarkanine/jekyll-llm-sidecars#26](https://github.com/Texarkanine/jekyll-llm-sidecars/issues/26)

## Use Cases

### Reading and Writing `_config.yml` and Front Matter

A site author configures `llm_sidecars:` in `_config.yml` or opts a page out in front matter (`create_llm_sidecars: false`) and immediately knows from each key name whether it takes a boolean or a list (and of what), and which output it controls.

### Upgrading from Pre-Breaking Config or Front Matter

A site author who upgrades from an older release with old config keys or `llms: false` front matter receives an explicit warning naming the replacement key instead of silent failure or ambiguous unknown-key output.

### Catching Misconfigured Value Kinds

A site author who passes a non-boolean to an on/off key or a non-list to a list key receives a warning naming the problem.

### Writing Custom Scope Builders and Reading Plugin Code

A Ruby contributor or `_plugins` author using `JekyllLlmSidecars.register_scope_builder`, `Configuration`, `Scope`, `Entry`, `Summary::Line`, and `Manifest::Row` sees Ruby predicates (`?`) for booleans, descriptive list readers, and one output name across config, code, specs, and `README.md`.

## Requirements

1. Author a short naming rule in `memory-bank/systemPatterns.md` (and in `CONTRIBUTING.md` where it affects contributors) specifying how on/off values, lists, and outputs are named in config and in Ruby, and giving the single canonical name each output uses everywhere.
2. Rename config keys so every key follows the naming rule and conveys whether it is on/off or a list (and what the list holds).
3. Replace the `llms: false` front-matter opt-out with `create_llm_sidecars: false`.
4. Rename Ruby surface methods, keywords, and symbols (`Configuration` readers, `register_scope_builder` block args, `Scope.new` keywords, `Entry`, `Summary::Line`, `Manifest::Row` kinds, and internal helpers) to follow the naming rule: boolean readers end in `?`, list readers name what they hold, and each output uses one name everywhere.
5. Audit mechanism classes (`Census`, `Manifest`, `Body`, `Preamble`, `Summary`, `BuildState`, and others) and rename a class only when the new name is clearer.
6. Validate configuration value kinds: a non-boolean for an on/off key or a non-list for a list key logs a `Jekyll LLM Sidecars:` warning.
7. Hard-break old config keys and the old `llms:` front-matter key: old keys stop taking effect and log a warning that names the new key.
8. Update `README.md` (configuration table, prose, demo examples, custom-scopes example), `spec/fixtures/demo-site/`, `memory-bank/` persistent docs, and specs to use the new names, and verify that the README's custom-scopes example runs against the new API (ideally checked by `spec/readme_spec.rb`).
9. Ship the breaking change with a conventional breaking-change commit (`feat!:`) so release-please records it in `CHANGELOG.md` and bumps minor pre-1.0.

## Constraints

1. Keep `llm_sidecars:` as the config block name.
2. Do not reuse `llm_sidecars:` in front matter, because front matter does not mirror the config block.
3. Replace `llms: false` with `create_llm_sidecars: false`.
4. Hard break: old config keys stop working and emit a warning naming the new key. The old `llms:` front-matter key follows the same hard-break rule and names `create_llm_sidecars`.
5. Q2 resolved by Director decision (Option A): split `include_paths` into `include_pages` (boolean, default `true`, Ruby `#include_pages?`) and `included_collections` (list of collection-label strings, default `["posts"]`, Ruby `#included_collections`). Do not use `collection_labels` or `included_sources`.
6. Rename mechanism classes such as `Census` and `Manifest` only when the new names are clearer; less-clear names indicate the naming rule is wrong.
7. Preserve 100% SimpleCov line coverage (`ENFORCE_COVERAGE=1 bundle exec rspec`), RuboCop cleanliness (`bundle exec rubocop`), and 100% Mutant coverage (`bundle exec mutant run`).
8. Do not open a pull request during `/niko`.

## Acceptance Criteria

1. A short naming rule is documented in `memory-bank/systemPatterns.md`, and in `CONTRIBUTING.md` if it affects contributors, defining config and Ruby conventions for on/off values, lists, and canonical output names.
2. Every config key follows the naming rule and conveys its kind (on/off vs list and element kind).
3. Ruby names follow the rule: boolean readers end in `?`, and list readers state what they hold.
4. Each output has one name across config, code, specs, and `README.md`.
5. Values are validated against their kind: a non-boolean for an on/off key or a non-list for a list key logs a warning.
6. Old config keys and the old `llms:` front-matter key no longer take effect and log a warning naming the replacement key.
7. `README.md`, `spec/fixtures/demo-site/`, `memory-bank/` persistent files, and specs use the new names, and release-please will reflect the breaking change in `CHANGELOG.md`.
8. The `README.md` custom-scopes example runs against the new API and is verified by `spec/readme_spec.rb`.
