# Tech Context

Jekyll 4 plugin. The `jekyll` dependency is `>= 4.4.0`, `< 5.0` in `jekyll-llm-sidecars.gemspec`. Ruby is pinned in `.ruby-version`.

## Environment Setup

Install gems with Bundler, then run Ruby tools through `bundle exec`.

## Build Tools

Bundler, configured by `Gemfile` and `jekyll-llm-sidecars.gemspec`.

## Testing Process

- RSpec: `bundle exec rspec` (`ENFORCE_COVERAGE=1 bundle exec rspec` enforces SimpleCov's 100% line coverage threshold in `spec/spec_helper.rb`). `spec/readme_spec.rb` verifies marked `README.md` blocks against `spec/fixtures/demo-site/`, executes marked `<!-- readme-plugin: ... -->` Ruby examples (such as the custom-scopes snippet) in a child Ruby process, and runs `jekyll-sitemap`, `jekyll-feed`, and `jekyll-redirect-from` in an isolated child process so their global `Jekyll::Generator` subclasses do not affect other specs.
- RuboCop: `bundle exec rubocop`, configured in `.rubocop.yml`
- Mutant 0.17: `bundle exec mutant run`, configured in `config/mutant.yml`. Mutant runs the examples that executed the mutated subject. An assertion in another example group does not kill that subject.
- CI (`Test` job in `.github/workflows/ci.yaml`): runs `ENFORCE_COVERAGE=1 bundle exec rspec`, `bundle exec rubocop`, and `bundle exec mutant run` on `.ruby-version` and `Gemfile.lock`.
