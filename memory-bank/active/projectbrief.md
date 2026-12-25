# Project Brief

**Task:** issue-20
**Issue:** https://github.com/Texarkanine/jekyll-llm-sidecars/issues/20
**Title:** Documents in an `output: false` collection are published as sidecars

The operator approved this issue as the task definition.

## User Story

As a site author, I want content that Jekyll does not publish to stay unpublished, so that turning on this plugin never exposes text I chose to keep off the site.

## Current Behavior

`Census` reads every document in each `include_paths` collection and never asks whether Jekyll writes it. A collection with `output: false` that is listed in `include_paths` gets a public sidecar, a line in `/llms.txt`, and its full text in `/llms-full.txt`. Jekyll writes no HTML for those documents. The README says `include_paths` takes "labels of collections with `output: true`", but nothing enforces that. `ScopeBuilder#collection_scopes` already checks `collection.write?`. The census does not.

Reproduced on this branch (`fix/issue-20` at `60cb482`, same as `main`) with Jekyll 4.4.1:

```yaml
collections:
  notes:
    output: false
llm_sidecars:
  create_llms_full: true
  include_paths: [pages, posts, notes]
```

`_notes/secret.md` with title `Private note` and body `Not meant to be published.` After `jekyll build`:

- `_site/notes/secret.md` exists
- `llms.txt` has `- [Private note](https://example.com/notes/secret.md): Not meant to be published.`
- `llms-full.txt` contains `Not meant to be published.`
- The notes collection `write?` is false and the document `write?` is false

Unpublished pages, unpublished posts, unpublished collection documents, and future posts are already absent from Jekyll's page and collection lists on a default site, so they do not currently leak. With `unpublished: true`, Jekyll writes those documents (`write?` is true) and the plugin including them matches Jekyll.

## Acceptance Criteria

- A page or document that Jekyll does not write (its `write?` is false) appears in no output: no sidecar, no `llms.txt` line, no `llms-full.txt` text, and no entry in any category, collection, or custom scope.
- A build whose `include_paths` names a collection with `output: false` logs one warning that names the collection, under the existing `Jekyll LLM Sidecars:` topic.
- Pages, posts, and documents in written collections are unaffected.

## How a Pull Request Shows It Works

A spec that builds the repro above fails before the fix and passes after it.

## What Changes for a User

Content in `output: false` collections is no longer published. Anyone who relied on this to publish text only for language models loses that output. The README never promised it.
