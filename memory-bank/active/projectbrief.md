# Project Brief

## User Story

As the maintainer, I want GitHub issues #37, #21, #25, #27, #26, and #29 implemented as separate pull requests against `main`, so that CONTRIBUTING, URL generation, `llms-full.txt`, the README contract, naming, and housekeeping land in dependency order.

## Wave Scope

Each milestone uses its GitHub issue as approved intent, including acceptance criteria and later Director decisions recorded here.

1. [#37](https://github.com/Texarkanine/jekyll-llm-sidecars/issues/37) — restore conventional-commit pull request title guidance in local `CONTRIBUTING.md`.
2. [#21](https://github.com/Texarkanine/jekyll-llm-sidecars/issues/21) — make plugin links follow Jekyll `baseurl` rules.
3. [#25](https://github.com/Texarkanine/jekyll-llm-sidecars/issues/25) — start each `llms-full.txt` page with the sidecar header and a URL.
4. [#27](https://github.com/Texarkanine/jekyll-llm-sidecars/issues/27) — README example checked against a demo site.
5. [#26](https://github.com/Texarkanine/jekyll-llm-sidecars/issues/26) — standardize config keys and code names.
6. [#29](https://github.com/Texarkanine/jekyll-llm-sidecars/issues/29) — tighten RuboCop metrics and remove leftovers.

## Playbill

- Workflow: `.cursor/skills/shared/nk-operator/references/dod/basic-workflow.md`
- Base branch: `main`
- Coordinator branch: `vi-two`

### Slot Mappings

| Slot | Mapping |
|---|---|
| LocalReview | `none` |
| LocalReviewJudge | `operator` |
| OpenPR | `/gh-open-pr` (`non-draft`) |
| Landing | `ci-check` |

## Director Decisions

### Worker models

- #27: Gemini 4 Hydrogen, high effort
- #25 and #26: Gemini 4 Neon
- #37, #21, and #29: operator selects a capable model at launch

### Issue #26

- Keep `llm_sidecars:` as the config block name.
- Do not reuse the `llm_sidecars:` name in front matter, because front matter does not mirror the config block.
- Replace `llms: false` with `create_llm_sidecars: false`. The `create_` prefix marks an action, matching `create_markdown`, `create_llms_txt`, and `create_llms_full`.
- Hard break: old config keys stop working. A warning names the new key. The old `llms:` front-matter key follows the same hard-break rule and names `create_llm_sidecars`.
- Whether `include_paths` splits into a pages on/off setting plus a collection list is a `/niko-creative` investigation. The worker renders a verdict, then that leaf blocks for the Director's final decision.
- Rename mechanism classes such as `Census` and `Manifest` only when the new names are clearer. Less-clear names mean the naming rule is wrong.

## Constraints

1. Each completed milestone opens a non-draft pull request against `main`.
2. A downstream milestone starts only after its DAG predecessors have merged into `main`.
3. `ci-check` leaves each pull request open for the Director to review and merge.
4. README remains the output contract. Generated destination files stay off `site.static_files`.
5. Workers run in isolated worktrees. The coordinator checkout does not receive product edits.

## Acceptance Criteria

1. Each issue's acceptance criteria are met on its pull request.
2. #26 also follows the Director decisions above.
3. Hosted CI is green on each pull request before that milestone is marked ready.
4. After all milestones complete, the coordinator runs the capstone archive.
