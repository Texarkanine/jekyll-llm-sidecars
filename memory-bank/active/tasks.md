# Current Task: issue-21

**Complexity:** Level 1

## Build

* What broke
    - `Generator#absolute` concatenated `url`, `baseurl`, and the path as plain strings. `baseurl: blog` produced `https://example.comblog/about.md`. `baseurl: /blog/` produced a double slash.
* Why
    - Jekyll's `absolute_url` and `relative_url` filters add a missing leading slash to `baseurl` and drop a trailing one. The plugin did not.
* What changed
    - `Generator#absolute` now runs `href_path`, then asks `UrlFilterHost` for Jekyll's `absolute_url` result.
    - `UrlFilterHost` includes `Jekyll::Filters` and supplies a Liquid context whose `site` register is the current site.
    - Specs cover `baseurl` values `blog`, `/blog/`, `/blog`, an empty string, and missing; root-relative links when `url` is unset; escaped spaces; Jekyll's double slash when `url` ends in `/`; and a raw `?` that `href_path` must still encode.
* Files affected
    - `lib/jekyll-llm-sidecars/generator.rb`
    - `spec/generator_spec.rb`
