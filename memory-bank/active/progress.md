# Progress

Write sidecars to decoded destination paths so escaped URLs resolve, keep public links escaped, detect occupation of those decoded paths, and keep per-build sidecar state in one object.

**Complexity:** Level 2

## 2026-12-25 - COMPLEXITY-ANALYSIS - COMPLETE

* Work completed
    - Confirmed issue #23 is still open and reproduces on the current branch
    - Recorded the approved issue as the project brief
    - Classified the task as Level 2
* Decisions made
    - Level 2: bug fix plus contained consolidation across the plugin's generate/write/clean path; the issue already specifies the destination, link, occupation, and state contracts
* Insights
    - `Manifest#sidecar_path` currently uses `item.url` as-is, so escaped URLs become escaped destination files
    - Occupation is computed twice (`Generator#site_destinations` and `Hooks.site_destinations`), and per-build state is split between `JekyllLlmSidecars.current_destinations` and `site.instance_variable_set(:@llm_sidecars, ...)`
