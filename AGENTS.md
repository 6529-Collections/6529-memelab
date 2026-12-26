# Working on MemeLab

Read [the contribution guide](CONTRIBUTING.md) and [the scope](docs/audit/known-limitations.md).
Identify the applicable [behavior rules](docs/spec/README.md) before editing.
Inspect the current branch and working tree. Preserve unrelated changes.

- Treat `mainnet/` as historical evidence. Never format the archived Solidity,
  install dependencies inside its source trees or replace metadata to force a match.
- Run `forge fmt --check src test fork`, `forge test`, `python tools/coverage.py`,
  `python tools/reference.py` and `python tools/check_markdown_links.py`.
  Follow [the test guide](docs/testing/README.md) for compiler, fork and mutation checks.
- Before editing prose read `6529-writer guide --voice developer`, or substitute
  the voice assigned in [.6529-writer.json](.6529-writer.json).
- Use read-only chain calls and local Foundry state. This archive has no release
  or signing workflow. Never broadcast, change live permissions or publish secrets.
- Report the commit, checks run, remaining gaps and any changed source match class.
  Use signed-off commits and a pull request for changes to main.
