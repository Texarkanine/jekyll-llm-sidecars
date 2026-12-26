# Active Context

## Current Task: issue-19
**Phase:** PLAN - COMPLETE (revised after Preflight FAIL (fixable))

## What Was Done
- Addressed both Must-Fix findings from Preflight (`memory-bank/active/.preflight-status`):
  - Reclassified `Preamble.post?` to keep nil-safe `item.collection&.label == "posts"` and add a `Jekyll::PageWithoutAFile` subclass test returning `nil` from `collection`.
  - Reclassified `Scope#entry_time` to keep `date.respond_to?(:to_time)` and add a `Jekyll::PageWithoutAFile` subclass test returning a truthy string from `date`.
- Adopted the Preflight advisory to scope line-coverage enforcement to the `Test` job via `ENFORCE_COVERAGE=1`, keeping `ENV["CI"]` solely for `CoberturaFormatter`.

## Next Step
- Save revised plan and re-run Preflight validation (`/niko-preflight`).
