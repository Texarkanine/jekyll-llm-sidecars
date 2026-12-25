# Project Brief: Clean `llms.txt` notes

* Task ID: issue-24
* Source: https://github.com/Texarkanine/jekyll-llm-sidecars/issues/24
* Intent: approved by operator dispatch (`Treat the task definition as approved intent`)

## User Story

As a reader of `llms.txt`, whether a person or a language model, I want each entry's note to be clean text, so that it shows neither template code nor stray whitespace.

## Current Behavior

When a page has no `description`, its note is Jekyll's excerpt. The plugin reads the excerpt at generate time, before Jekyll renders anything, so the excerpt's Liquid is still source. The plugin also keeps the excerpt's final newline, which becomes a trailing space.

Post body:

```markdown
Second post on {{ site.title }}, with *emphasis*.
```

Resulting `llms.txt` line, where `␠` marks the trailing space:

```
- [Second](https://example.com/2024/06/01/second.md): Second post on {{ site.title }}, with *emphasis*.␠
```

Liquid that is common in a first paragraph, such as `{% post_url %}`, `{% link %}`, and `{{ site.* }}`, leaks the same way. The first release's QA recorded the trailing space as an advisory and left it. `spec/generator_spec.rb` currently expects it (`"Alpha excerpt. "`, `"Garden body.#{" "}"`).

## Acceptance Criteria

- A note built from the excerpt has its Liquid rendered with the same context and rules as the sidecar body. That includes `render_with_liquid: false`, which leaves the note as written.
- No note starts or ends with whitespace, whether it comes from `description` or from the excerpt.
- The existing rules stay: `description` first, then the excerpt, then no note. Line breaks become spaces. Nothing is invented.
- Specs that expect the trailing space are updated.

## How a Pull Request Shows It Works

A spec with `{{ site.title }}` in a post that has no `description` fails before the fix and passes after it.

## What Changes for a User

Notes read as plain text instead of template source.

## Notes

Markdown in the excerpt, such as `*emphasis*`, stays as it is, because a note is Markdown like the rest of the file. If a Liquid include in the first paragraph produces HTML, the note now shows that HTML. The sidecar body already behaves this way.

## Investigation on `main`

Issue #24 is open and still reproduces on this branch (same commit as `main`):

- `lib/jekyll-llm-sidecars/summary.rb` reads `excerpt.content` and only turns newlines into spaces. It does not render Liquid and does not strip leading or trailing whitespace.
- `spec/generator_spec.rb` still expects trailing spaces on excerpt notes.
- `spec/summary_spec.rb` has no example that a post excerpt with `{{ site.title }}` becomes rendered text.

This is not a `CLOSE_CANDIDATE` or `DEFERRED` case.
