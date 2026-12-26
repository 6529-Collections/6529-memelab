# Contributing to MemeLab

Start with [the test commands](docs/testing/README.md). Use a focused branch
from current main. Sign off your own commits with `git commit -s` and submit
a pull request with the checks you ran and their limits.

## What to change together

- **Behavior.** Demonstrate it with a focused test and add the test function
  name to [the specification](docs/spec/README.md). Preserve the old assertion
  unless the source and trace establish a different rule.
- **Deployments.** Follow [the archive procedure](mainnet/README.md). Record the
  exact compiler and block. Preserve the old files and every byte of upstream
  sources. Review changes to the ABI and storage layout separately.
- **Reference.** Change the inputs to [the generator](tools/reference.py),
  run `python tools/reference.py --write` and inspect the table diff.
- **Writing.** Use [6529 Writer v0.10.2](https://github.com/6529-Collections/6529-writer/tree/v0.10.2)
  and the voice in [the configuration](.6529-writer.json).
  Run `6529-writer check` from the repository root and check Markdown links.
  Each pull request checks all Markdown files. Strict findings fail the check.
  Review the other findings in context.

## Artwork titles

Preserve the spelling and punctuation in [the edition record](docs/editions.csv).
If Writer flags a title, name the rule and explain the exception in a
[`writing: allow` comment](https://github.com/6529-Collections/6529-writer/tree/v0.10.2#what-the-checker-enforces)
in the affected row or paragraph. Keep unrelated prose outside that block.
The [edition tests](tools/test_editions.py) compare the table with the CSV.

## Reporting

Report sensitive behavior directly to a maintainer under the [security policy](SECURITY.md).
