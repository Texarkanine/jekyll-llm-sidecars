# Active Context

## Current Task: readme-demo-site-check
**Phase:** QA - COMPLETE (PASS)

## What Was Done
- Enforced immediate adjacency (`\r?\n`) between each `<!-- demo-* -->` marker and its fenced code block in `spec/readme_spec.rb`.
- Added focused examples in `spec/readme_spec.rb` covering zero demo markers, unknown markers, blank-line-separated markers, missing-fence markers, and mismatch failure naming both the block marker and file path (with TDD red-then-green run on the blank-line adjacency check).
- QA confirmed the implementation satisfies the approved plan with no blocking semantic findings.
- Verified `bundle exec rubocop` (30 files, 0 offenses), `ENFORCE_COVERAGE=1 bundle exec rspec` (245 examples, 0 failures, 437/437 lines, 100.00% coverage), and `bundle exec mutant run` (3202/3202 kills, 100.00% coverage).

## Next Step
- Run `/niko-reflect`.
