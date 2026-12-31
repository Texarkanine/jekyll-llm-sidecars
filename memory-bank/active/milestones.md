# Milestones: vi-two

## Cross-milestone invariants & constraints

- README remains the output contract. Generated destination files stay off `site.static_files`.
- Each milestone opens its own non-draft pull request against `main`. A dependent milestone starts only after its predecessors have merged into `main`.
- `CONTRIBUTING.md`: #37 lands first, then #27, then #26.
- `generator.rb` and URL helpers: #21 lands before #25 and #26. #29 lands after #26.
- #26 follows the Director decisions in `memory-bank/active/projectbrief.md`, including the `include_paths` creative leaf that blocks for the Director.
- Workers do not edit the coordinator checkout.

## Execution Order

```mermaid
flowchart TD
    I37["#37 CONTRIBUTING PR titles"]
    I21["#21 baseurl links"]
    I25["#25 llms-full.txt format"]
    I27["#27 README demo site"]
    I26["#26 naming"]
    I29["#29 housekeeping"]
    I37 --> I27
    I21 --> I25
    I25 --> I27
    I37 --> I26
    I21 --> I26
    I27 --> I26
    I26 --> I29
```

- [ ] Operate worker on issue #37 through Playbill DoD
- [ ] Operate worker on issue #21 through Playbill DoD
- [ ] Operate worker on issue #25 through Playbill DoD
- [ ] Operate worker on issue #27 through Playbill DoD
- [ ] Operate worker on issue #26 through Playbill DoD
- [ ] Operate worker on issue #29 through Playbill DoD

## Per-milestone done and risks

### Operate worker on issue #37 through Playbill DoD
- Done: local `CONTRIBUTING.md` states the conventional-commit pull request title rule that the org file currently hides.
- Risks: later milestones also edit `CONTRIBUTING.md`; see invariants.

### Operate worker on issue #21 through Playbill DoD
- Done: every plugin URL matches Jekyll `absolute_url` for the same path, including irregular `baseurl` values.
- Risks: #25 reuses this URL construction; see invariants.

### Operate worker on issue #25 through Playbill DoD
- Done: each `llms-full.txt` page starts with the sidecar header and a citeable URL, and the README describes that format.
- Risks: start only after #21 has merged. #27 later captures this output in the demo-site README check.

### Operate worker on issue #27 through Playbill DoD
- Done: the README leads with a demo-site example, and the suite fails when a marked README block drifts from that build.
- Risks: start only after #25 and #37 have merged. Worker model is Gemini 4 Hydrogen, high effort.

### Operate worker on issue #26 through Playbill DoD
- Done: config keys, front matter, and Ruby names follow the naming rule, old keys hard-break with a warning, and README plus CHANGELOG use the new names.
- Risks: start only after #37, #21, and #27 have merged. The `include_paths` split verdict blocks for the Director. Front matter opt-out is `create_llm_sidecars: false`. Worker model is Gemini 4 Neon.

### Operate worker on issue #29 through Playbill DoD
- Done: RuboCop metrics catch growth, the CHANGELOG leftover is gone, and the generator doc comment sits on `generate`.
- Risks: start only after #26 has merged, because #26 reshapes the code these limits measure.
