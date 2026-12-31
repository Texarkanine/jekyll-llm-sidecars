# Active Context

## Current Task: issue-21
**Phase:** BUILD - COMPLETE

## What Was Done
- Reproduced the irregular `baseurl` bug with failing specs, including `baseurl: blog`.
- Routed public URLs through Jekyll's `absolute_url` filter after `href_path`.
- Full suite, RuboCop, and Mutant are green: 221 examples, 435/435 lines, 3186/3186 mutations.

## Next Step
- Run Level 1 QA in a subagent.
