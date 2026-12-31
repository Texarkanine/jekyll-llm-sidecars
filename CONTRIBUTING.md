# Contributing

Want to contribute? We'd love to see it! Thoughtful issues and PRs that make the project better are enthusiastically welcomed here!

## Issues

Open an issue for a bug, an idea, or a question.

## Pull requests

1. Fork the repository. If you already have write access, a branch on the origin is fine.
2. Open a pull request against `main` and fill in the pull request template.
3. Title the PR as a [conventional commit](https://www.conventionalcommits.org/): `feat`, `fix`, or `chore`. This repository uses release-please: `feat` and `fix` cut a release; `chore` does not.

Keep the change focused: one concern per pull request when practical.

## Development Setup

### Prerequisites

- Ruby 3.3 or higher
- Jekyll 4.4.0 or later, below 5.0
- Bundler

### Clone and Setup

```bash
git clone https://github.com/Texarkanine/jekyll-llm-sidecars.git
cd jekyll-llm-sidecars
bundle install
```

### Running Tests

```bash
bundle exec rspec
```

The test suite checks every marked example in `README.md` against a build of `spec/fixtures/demo-site/`. To build the demo site by hand without leaving cache or output files in the fixture directory:

```bash
bundle exec ruby -rjekyll-llm-sidecars -S jekyll build --source spec/fixtures/demo-site --destination /tmp/demo-site --disable-disk-cache
```

### Mutation Testing

This project uses [Mutant](https://github.com/mbj/mutant) with the RSpec integration (`mutant-rspec`). Configuration lives in `config/mutant.yml` (`usage: opensource`). Goal: **100% mutation coverage**.

Confirm the suite passes under Mutant before analyzing mutations:

```bash
bundle exec mutant test
```

Run mutation analysis (prefer `--fail-fast` while iterating):

```bash
bundle exec mutant run --fail-fast
bundle exec mutant run
```

#### Alive Mutations

When a mutant survives, decide which bucket it falls into before changing anything:

- **A) The code does too much** for what the tests require. The surviving mutation reveals redundant behavior. Simplify the implementation.
- **B) A test is missing.** The behavior is intentional but no test observes it. Add an observing example.

If unsure, ask before choosing.

#### Constraints

- Keep the RSpec suite green (`bundle exec rspec`).
- An ignore is allowed only when a structure check has shown the variants cannot be told apart. Do not ignore a whole subject. Do not change `coverage_criteria`.
- Do not use `send` or `__send__` to invoke private methods in tests just to satisfy Mutant.
- Do not stub or mock the system under test (stub collaborators instead).

Done when both are green:

```bash
bundle exec rspec
bundle exec mutant run
```

Examples must be nested under `#method` or `.method` describes so Mutant can select them.

### Code Quality

```bash
bundle exec rubocop
```

### Naming Rule

Every configuration key and Ruby reader states what kind of value it holds, and each output uses one name everywhere:

- **Outputs:** `llms.txt` uses `llms_txt` (`:llms_txt`), `llms-full.txt` uses `llms_full_txt` (`:llms_full_txt`), and Markdown sidecars use `sidecars` (`:sidecar` for one manifest row). Do not introduce alternate names such as `index` or `corpus` in config keys, methods, symbols, or specs.
- **On/off settings:** Use a verb phrase in `_config.yml` and front matter (`create_*`, `include_*`), and the exact same name ending in `?` in Ruby (`#create_sidecars?`, `#include_pages?`).
- **List settings:** Use a plural noun phrase naming what the list holds (`included_collections`, `excluded_globs`), with the exact same name in Ruby (`#included_collections`, `#excluded_globs`).

## License

By opening a pull request, you license your contribution under this repository's license, and you grant Texarkanine a perpetual, worldwide, non-exclusive right to relicense that contribution as part of this project under any [OSI-approved](https://opensource.org/licenses) license. You keep your copyright.
