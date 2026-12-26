# Milestones: various-issues

## Cross-milestone invariants & constraints

- `README.md` remains the output contract. A milestone that changes documented behavior updates the matching README text in the same pull request.
- Generated destination files stay off `site.static_files`.
- Each worker branches from `origin/main` only. No worker branch is based on another unmerged milestone branch.
- Issue #22 is out of this wave.
- Issue #19 starts only after #28, #24, and #23 are merged into `main`. Mutant runs once, on the main Ruby/Jekyll combination. Survivors are resolved; they are not ignored to make CI green.
- Wave 1 pull requests may all touch `spec/generator_spec.rb` and `README.md`. Each worker keeps its change scoped to its ticket so later merges stay reviewable.

## Execution Order

```mermaid
flowchart TD
    I28["#28 CI matrix"]
    I24["#24 notes Liquid"]
    I23["#23 sidecar paths"]
    I20["#20 output false"]
    I19["#19 Mutant on PRs"]

    I28 --> I19
    I23 --> I19
    I24 --> I19
```

- [x] Operate worker on issue #28 through Playbill DoD
- [x] Operate worker on issue #24 through Playbill DoD
- [x] Operate worker on issue #23 through Playbill DoD
- [x] Operate worker on issue #20 through Playbill DoD
- [x] Operate worker on issue #19 through Playbill DoD

## Per-milestone done and risks

### Operate worker on issue #28 through Playbill DoD
- Done: Gemspec minimums and CI agree, README Requirements and CONTRIBUTING prerequisites match the gemspec, and a non-draft pull request is open.
- Risks: If a Jekyll matrix is added, the main job still uses Gemfile.lock. Mutant, when #19 lands later, runs once on the main combination.

### Operate worker on issue #24 through Playbill DoD
- Done: Excerpt notes render Liquid with the sidecar body rules, notes have no leading or trailing whitespace, and a non-draft pull request is open.
- Risks: Keep description-then-excerpt-then-omit. Do not invent notes. `render_with_liquid: false` leaves the note as written.

### Operate worker on issue #23 through Playbill DoD
- Done: Sidecars for escaped URLs land at decoded destination paths, links stay escaped, occupied decoded paths are detected once, per-build state lives in one object, and a non-draft pull request is open.
- Risks: Clean-hook keep list must still preserve current sidecars and drop obsolete ones. Do not put generated files on `site.static_files`.

### Operate worker on issue #20 through Playbill DoD
- Done: Documents Jekyll does not write appear in no plugin output, an `output: false` collection in `include_paths` logs one warning, and a non-draft pull request is open.
- Risks: Pages, posts, and written collections stay unchanged. Custom scopes must also omit unpublished documents.

### Operate worker on issue #19 through Playbill DoD
- Done: The Test job fails under 100% line coverage, runs Mutant once on the main combination, remaining survivors are resolved, and a non-draft pull request is open.
- Risks: Follow the updated issue #19 body. Re-run Mutant after the predecessor merges. Do not ignore survivors. Do not run Mutant in every matrix cell. #25 is out of this wave; remaining Preamble survivors still have to be resolved here. Launch this worker on Gemini Neon.
