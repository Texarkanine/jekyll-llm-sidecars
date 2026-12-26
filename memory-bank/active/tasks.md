# Tasks

issue-20: skip documents Jekyll does not write

## Build

- [x] Reproduce the leak: an `output: false` collection listed in `include_paths` wrote a sidecar, an `llms.txt` line, and `llms-full.txt` text
- [x] Add failing census and generator specs for `write?` false documents, the one warning, and scoped outputs
- [x] Skip documents whose `write?` is false in `Census`
- [x] Warn once per listed unwritable collection under `Jekyll LLM Sidecars:`
- [x] Keep ScopeBuilder's `collection.write?` check observed when a caller supplies entries
- [x] Full RSpec suite, RuboCop, and Census mutation coverage

## What broke

`Census` selected every document from each `include_paths` collection and never asked whether Jekyll writes it. Collection documents with `output: false` stay readable after `site.read`, so they leaked into sidecars, indexes, corpora, category scopes, and custom scopes.

## What changed

- `lib/jekyll-llm-sidecars/census.rb`: skip `item.write?` false; warn once for each listed collection whose `write?` is false
- `spec/census_spec.rb`: skip and warning coverage
- `spec/generator_spec.rb`: issue repro across sidecar, `llms.txt`, `llms-full.txt`, category, collection, and custom scopes
- `spec/scope_spec.rb`: ScopeBuilder still skips an unwritable collection when entries are supplied directly
