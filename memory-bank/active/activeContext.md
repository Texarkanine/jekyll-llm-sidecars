# Active Context

* **Current Task:** Clean `llms.txt` notes (issue #24)
* **Phase:** PREFLIGHT - COMPLETE (PASS WITH ADVISORY)
* **Complexity:** Level 2

## What Was Done

Wrote the Level 2 plan in `tasks.md`. Excerpt notes will render through a shared `Body.render` path, then collapse newlines and strip. Description notes will strip and stay unrendered. Specs will cover a post with `{{ site.title }}`, `render_with_liquid: false`, and the current trailing-space expectations.

## Next Step

Preflight passed with advisory. Natural breakpoint: run `/niko-build`. Do not start build in this window.
