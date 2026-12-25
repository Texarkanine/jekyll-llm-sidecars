# Project Brief

## User Story

As a site author, I want each sidecar written to the file its link points to, so that pages with spaces or non-ASCII characters in their URLs have working sidecars.

As a maintainer, I want the "is this sidecar path already taken?" decision made once, and the per-build state kept in one place, so that a fix like this one is made in one spot.

Canonical task definition: [issue #23](https://github.com/Texarkanine/jekyll-llm-sidecars/issues/23).

## Use-Case(s)

### Use-Case 1

A Markdown page whose source name or permalink contains spaces or non-ASCII characters is published. Jekyll writes the HTML at the decoded destination. The plugin must write the sidecar at the matching decoded `.md` path, while `llms.txt` and the alternate tag keep the escaped URL a server will decode back to that file.

### Use-Case 2

A page, post, or static file already occupies the decoded sidecar path. The plugin must detect that occupation, skip writing the sidecar, omit sidecar links, and log one warning, matching today's behavior for plain paths.

### Use-Case 3

A later rebuild keeps a still-valid decoded sidecar through Jekyll's clean step, and still removes an obsolete sidecar, including a leftover percent-encoded file from an older build.

### Use-Case 4

A maintainer changing sidecar destination handling, occupation, or per-build state finds one decision and one state object, not duplicated checks and split globals.

## Requirements

1. Write each sidecar at the decoded destination path that matches Jekyll's `Page#destination` behavior (`URL.unescape_path`).
2. Keep public links to that sidecar escaped (`llms.txt`, alternate tag), including when a permalink literal left spaces or non-ASCII characters unescaped in the page URL.
3. Detect occupation of the decoded sidecar path: do not write the sidecar, do not link to it, and log one warning.
4. On rebuild, keep a current decoded sidecar through clean, and remove an obsolete one.
5. Make the taken-path decision in one place, before links are built. The write step writes what that decision kept and does not compute a second occupation set.
6. Keep per-build state (link targets, files to write, destinations to keep) in one object that inject, clean, and write all read. Do not set state on the site with `instance_variable_set`. The clean hook receives only the obsolete-path list, so that object must be reachable without the site.
7. Doc comments describe what the state object actually holds.

## Constraints

1. README.md remains the output contract for generated files and HTML alternate links.
2. Sidecars stay destination output, not members of `site.static_files`.
3. Dropping the write-time occupation check accepts the narrow risk that another `:lowest`-priority generator adds a page at a sidecar path after this plugin's generator has run. If a write-time guard is kept, it must reuse the single decision, not compute a second one.
4. Mutant survivors in `Hooks.write`, `Hooks.sidecar?`, `Hooks.site_destinations`, `Generator#site_destinations`, and `Generator#generate` sit in the code this change touches. Resolving them under CONTRIBUTING's "the code does too much" bucket is in scope when the change already rewrites that code.
5. Follow TDD. Existing occupied-path specs stay green.
6. Work only in this worktree on `fix/issue-23`.

## Acceptance Criteria

1. A Markdown page whose URL has escaped characters gets its sidecar at the decoded path, for example `_site/my page.md` and `_site/café.md`.
2. Links to that sidecar (`llms.txt`, alternate tag) stay escaped, for example `/my%20page.md`, including permalink literals that Jekyll left unescaped.
3. When a page occupies the decoded sidecar path, the occupation is detected: no sidecar is written, nothing links to it, and one warning is logged.
4. A rebuild keeps such a sidecar through Jekyll's clean step, and still removes an obsolete one.
5. The taken-path decision is made in one place, before links are built. The write step writes what that decision kept and does not check again.
6. Per-build state lives in one object that all three hooks read. Nothing is set on the site with `instance_variable_set`.
7. Doc comments describe what the state object actually holds.
8. A spec for `my page.md` and `café.md` fails before the fix and passes after it. It asserts the file at the decoded path and the escaped link. The existing occupied-path specs stay green.
