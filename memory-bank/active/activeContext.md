# Active Context

* **Current Task:** Clean `llms.txt` notes (issue #24)
* **Phase:** PLAN - COMPLETE
* **Complexity:** Level 2

## What Was Done

Wrote the Level 2 plan in `tasks.md`. Excerpt notes will render through a shared `Body.render` path, then collapse newlines and strip. Description notes will strip and stay unrendered. Specs will cover a post with `{{ site.title }}`, `render_with_liquid: false`, and the current trailing-space expectations.

## Next Step

Spawn preflight. Do not start build until preflight passes.
