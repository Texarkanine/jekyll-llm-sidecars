---
task_id: issue-23
date: 2026-12-25
complexity_level: 2
---

# Reflection: Sidecar paths for escaped URLs (issue #23)

## Summary

The plugin now writes each sidecar at Jekyll's decoded destination, keeps public hrefs escaped, decides occupation once at generate time, and holds hrefs plus decoded files on one module-level `BuildState`. All eight acceptance criteria are met. QA passed with advisories and no rework.

## Requirements vs Outcome

Every requirement in `projectbrief.md` shipped. Sidecars for `my page.md`, `café.md`, and permalink `/my café/` land at decoded dest paths; `llms.txt` and the alternate tag use escaped URLs, including the HTML fallback `permalink: /a b.html`. Occupation of a decoded sidecar path is detected once in `Generator#generate`, the warning moved there, and `Hooks.write` writes stored files without a second scan. Rebuild keep and clean cover decoded sidecars and a planted encoded leftover. `JekyllLlmSidecars.build_state` is the one object inject, keep, and write read; `:site, :after_reset` clears it. The `BuildState` comment names hrefs and destination files. README states the decoded-file / escaped-URL contract.

Nothing was dropped. The out-of-scope note stands: `escape_path(unescape_path("/a%3Fb.md"))` becomes `/a?b.md`. Build added generator occupation observers, an `llms.txt` overwrite observer, and a Mutant ignore for `send{selector=destination}` that the plan had marked unchanged.

## Plan Accuracy

The first plan needed four preflight rounds. The failures were tests that could not fail: keep observed through a full `process` (write would recreate the file), occupation of a page whose own permalink was already the sidecar path, a removed-source rebuild that skipped `reset` and `read`, and missing fallback-URL escaping. After the fourth revision, preflight was PASS WITH ADVISORY and the seven-step sequence held through build.

The file list was slightly off. Step 5 named `lib/jekyll-llm-sidecars.rb`; `BuildState` and the module accessor live in `generator.rb`. Step 7 said `config/mutant.yml` would stay unchanged. The identified challenges did materialize: URL-form row paths versus decoded dest keys, generate-time occupation, module state because the clean hook has no site, keep observed with `generate` plus `cleanup`, and Mutant survivors in the rewritten subjects. The Jekyll 4 `destination(nil) == destination(site.dest)` equivalence showed up in mutation, not in the original challenge list.

## Build & QA Observations

Build was clean once the plan could fail: 169 examples, 0 failures, 100% line coverage, RuboCop clean, rewritten Mutant subjects at 100%. Occupation observers also live under `Generator#generate` in `spec/generator_spec.rb`, because Mutant selects that subject from those examples only.

QA was PASS WITH ADVISORY. The findings were unused `_site` and a stale YARD tag on `Hooks.write`, an inline `<head>` regex beside the existing `head` helper, the broad destination Mutant ignore, and a comment that does not mention that ignore. None blocked the requirements.

## Insights

### Technical

- Jekyll URL space and destination space are different layers. Manifest row paths and `item.url` can be escaped, or left raw by a permalink literal. `Page#destination` always unescapes. Using a row path as a file name writes the encoded leftover; comparing that path to `item.destination` misses occupation of the decoded file.
- `Jekyll::URL.escape_path(Jekyll::URL.unescape_path(path))` is the href round-trip that covers already-escaped source URLs and permalink literals Jekyll left unescaped. Escaping only sidecar hrefs would leave HTML fallbacks such as `/a b.html` as invalid Markdown links.
- Keep cannot be observed through `site.process`, because `:post_write` recreates the file even with an empty keep list. `generate` then `cleanup` is the observer. A later write would hide a broken keep list.
- Jekyll 4 `Site#in_dest_dir` ignores `destination`'s dest argument, so `destination(nil)` equals `destination(site.dest)`. That is why the Mutant ignore exists.
- Mutant selects `Generator#generate` from `spec/generator_spec.rb` `#generate` examples only. Hooks examples that observe the same occupation behavior do not kill that subject.

### Process

- Preflight earned the four plan loops. Each FAIL named a test that current or intermediate code would already pass. Build then followed the plan without a QA fail-and-rework cycle.
- A plan line that says a config file stays unchanged is a prediction. When mutation exposes a structural equivalence, record the deviation and the reason, as this task did.

### Million-Dollar Question

If URL space and destination space had been distinct from the first commit, each manifest row would carry both: `url` for public hrefs, and `dest` built once from `site.dest` and `URL.unescape_path`. Occupation, `BuildState.files`, the keep list, and write would read `dest`. Hrefs would read `url`. `Manifest#add` would raise on a duplicate dest. That is the preflight advisory shape, and it is more elegant than decoding and escaping at generate time. What shipped is the contained fix: generate is the only plugin code that translates layers, and the rest of the plugin reads the stored result.
