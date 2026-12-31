# Reflection: issue-21

## What Was Built

Plugin public URLs now go through Jekyll's `absolute_url` filter after `href_path`, so irregular `baseurl` values such as `blog` and `/blog/` produce the same links as site templates. Specs cover `blog`, `/blog/`, `/blog`, empty, and missing `baseurl`; root-relative links when `url` is unset; escaped spaces; Jekyll's double slash when `url` ends in `/`; and a raw `?` that stays a path character.

## Key Decisions

- Reuse `Jekyll::Filters` through a small `UrlFilterHost` rather than reimplementing baseurl slash rules.
- Keep `href_path` in front of the filter so reserved encodings such as `%3F` stay path characters.
- Match Jekyll even when `url` ends in `/` and the filter keeps a double slash.

## Friction

- After the filter started encoding spaces, Mutant needed a raw-`?` observer so `href_path` would not look redundant.
- Level 1 has no worker archive phase, so the operator cleaned `memory-bank/active/` in the worktree.
