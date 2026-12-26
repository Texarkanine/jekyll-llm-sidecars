# Reflection: issue-20

## What Was Built

Census now skips every page or document whose `write?` is false, so an `output: false` collection listed in `include_paths` no longer publishes a sidecar, an `llms.txt` line, `llms-full.txt` text, or a scoped entry. When `include_paths` names a collection Jekyll does not write, census logs one `Jekyll LLM Sidecars:` warning that names that collection. Pages, posts, and written collections stay unchanged. Level 1 QA passed.

## Key Decisions

- Filter on `item.write?` so unpublished-write documents stay out of every output.
- Warn from census, keyed by unique include names, because that is where `include_paths` is read.
- Keep ScopeBuilder's `collection.write?` check observed with a direct-entry spec after census stopped selecting those documents.

## Friction

- Full-suite Mutant still reports the pre-existing `ScopeBuilder#category_names` survivor. Census itself is fully killed.
- QA left two non-blocking advisories: an optional README troubleshooting bullet, and overlapping unwritable-collection specs in `spec/scope_spec.rb`.
