# Testing MemeLab

The [fixture](../../test/Fixture.sol) runs the archived deployment input in
Foundry's EVM. The implementation address is fixed inside the proxy constructor.
Installing the implementation there exercises the original initialization path
with a fresh owner and empty ledger.

Use Foundry v1.7.1 and Python 3.12. Initialize the pinned forge-std submodule
with `git submodule update --init`. Run commands from the repository root.

See the [validation record](validation.md) for dated results, including
the independent Python ledger, symbolic checks and mutation campaign.

## Everyday checks

```sh
forge fmt --check src test fork
forge test
python tools/coverage.py
python tools/reference.py
python tools/campaign.py --inventory
python -m unittest discover -s tools -p "test_*.py"
python tools/check_markdown_links.py
```

| Layer | Evidence |
| --- | --- |
| Construction, roles and balances | [Collection](../../test/Collection.t.sol) and [caller restrictions](../../test/Roles.t.sol) check state, logs, edge values and specific errors. |
| Hooks | [Extensions](../../test/Extensions.t.sol) covers refusal, rollback, permissions and originating contracts. |
| Integration | [Paid claim](../../test/Claim.t.sol), [earlier claims](../../test/LegacyClaims.t.sol) and [redemption](../../test/Burn.t.sol) run all seven archived versions and check fees, limits and balances. |
| Property tests | [Log replay](../../test/Replay.t.sol) and the collection tests use 256 inputs per fuzz test. |
| Stateful tests | [Two handlers](../../test/Invariant.t.sol) check the [accounting invariants](../audit/invariants.md) over 256 sequences of 128 calls each. An unexpected revert fails the run. |
| ABI and coverage | [Coverage](../../tools/coverage.py) checks the combined collection ABI and the claim interface subset. It requires a successful trace for each of 53 collection selectors, including initialization. The seven extensions must reach all 21 required call outcomes. |
| Mint history | [Edition checks](../../tools/test_editions.py) compare each table row with the CSV, add the yearly subtotals and verify the headline counts. |
| Documentation | [Reference checks](../../tools/reference.py) regenerate address, role and event tables in memory and check the rule links in both directions. |

Run `forge test --match-test testBurnRedeemLimitedFillAndRefund -vvvv` to
see the library call, input burn, output mint and refund. To reproduce a fuzz
failure, pass its seed to `forge test --fuzz-seed` and specify the failing test
with `--match-test`.

## Deep runs

```sh
FOUNDRY_PROFILE=deep forge test
python tools/verify.py --solc /path/to/solc-0.8.17
python tools/mutation.py --solc /path/to/solc-0.8.17
```

The [deep profile](../../foundry.toml) uses 10,000 inputs per fuzz test
and 2,000 sequences of 256 calls per invariant. The last two commands use
the [original compiler](../../mainnet/README.md#recompile-offline).

[Mutation testing](../../tools/mutation.py) runs a passing baseline in a
temporary project. It changes one rule at a time in memory, recompiles the
core and reruns the corresponding test. The five changes cover burn accounting,
batch quantities, URI construction, the royalty limit and royalty division.
Each test must fail on its assigned change. A missing test or compiler error
fails the campaign.

## Ethereum fork

Set `ETH_RPC_URL` to an archive endpoint that serves the pinned block.
Keep credentials out of logs and version control.

```sh
FOUNDRY_PROFILE=fork forge test --fork-url "$ETH_RPC_URL" --fork-block-number 26710761
```

The [fork tests](../../fork/Mainnet.t.sol) read the deployed proxy, core,
owner, extension set, transfer policy and all eleven code hashes. They check the
ID counter and compare each [CSV entry](../editions.csv) with the supply, URI
and mint origin at the pinned block. One Multicall3 read groups the 213 edition
lookups with a block number check. The archive endpoint must support a canonical
block hash for `eth_call`.
Gross issuance and burns come from the
[transfer history](../editions.md#sources-and-reconciliation).

No test sends a transaction to Ethereum. The default tests and [CI](../../.github/workflows/ci.yml)
run without an Ethereum endpoint. To run the extended checks on GitHub, open Actions,
select [Extended verification](../../.github/workflows/extended.yml) and choose
**Run workflow**. All three jobs run only on request. The evidence job runs
the [mutation campaign, symbolic checks and second EVM](validation.md).
