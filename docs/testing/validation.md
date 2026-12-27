# MemeLab validation on 27 December 2026

These results use [the archive at d511cf7](https://github.com/6529-Collections/6529-memelab-contracts/tree/d511cf72816d50699b9c0cc0c2b18e3aa4af57eb/mainnet).
The [deployment record](../../mainnet/README.md) fixes the Ethereum state at
block 26,710,761. The behavior tests start with empty balances and fresh roles.
Only the fork tests read historical state.

## Results

| Check | Local result | When it runs |
| --- | --- | --- |
| Rebuild with Solidity 0.8.17 | Six exact matches. Five differ only in the IPFS metadata digest. | PRs and main |
| Foundry 1.7.1, harness compiler 0.8.37 | 41 cases passed, including two accounting invariants | PRs and main |
| Python 3.12 | 39 checks on the record and verification tools passed | PRs and main |
| [Call coverage](../../tools/coverage.py) | 53 of 53 collection selectors and 21 of 21 required extension outcomes | PRs and main |
| [Five focused edits](../../tools/mutation.py) | All five detected | PRs and main |
| [Systematic edits](#mutation-results) | 56 of 58 detected | Inventory on PRs and main, execution on request |
| [Deep profile](README.md#deep-runs) | 41 cases passed. Each invariant completed 512,000 calls with zero reverts. | On request |
| [Ethereum fork](README.md#ethereum-fork) | Both tests passed, including URI, supply and origin for all 71 works | On request |
| [Symbolic checks](#symbolic-inputs) | Both passed. Each had two successful paths and no blocked paths. | On request |
| [Second EVM](#independent-ledger) | 512 actions checked, including 131 refused calls | On request |

## What the coverage counts

The [four claims](../reference.md#deployments) and three burn contracts each
have three required outcomes. Initialization must succeed. A mint or redemption
must succeed once and fail once. The checker matches each local creation input
and returned runtime to the archived bytes before counting calls. The tests
check the reason for each expected refusal and the resulting balances.
These counts measure call outcomes. Instrumenting the original Solidity for
line coverage would change the bytecode under test.

The [earliest claim](../../test/LegacyClaims.t.sol) allocates its ID on
the first mint and forwards the full price. The later three allocate the ID
at setup and retain a fee. The [redemption cases](../../test/Burn.t.sol)
check payment, burn approval, limited fills, refunds and sold-out behavior
on all three versions. See the [remaining limits](../audit/known-limitations.md).

## Mutation results

The [campaign](../../tools/campaign.py) changes one operator at a time in the
core's mint, burn, URI and royalty code. It selects comparisons, conditions,
supply updates and royalty arithmetic in the source ranges listed in
`SCOPES`. It skips loop headers. Each trial recompiles a temporary variant,
then runs the same 22 collection, extension and replay cases as the passing
baseline. Each fuzz test uses 16 examples with seed `0x6529`. Compiler errors,
missing tests and runner failures stop the campaign.

All 58 edits produced distinct executable bytes after removing compiler
metadata. The first run with 20 cases detected 49. New checks for shared quantities and
URIs, reissue events, existing extension mints, ID zero and empty royalty
responses brought the score to 56. A repeat must detect every previously
detected edit. The [record](mutations.json) includes the source locations,
executable digests and failing cases.

Two changes survived. Both replaced `> 0` with `>= 0`.

- [Minting, line 244](../../mainnet/core/sources/contracts/ERC1155CreatorImplementation.sol#L244)
  stored an empty URI on a fresh ID. The subsequent read returned the same value.
- [Royalties, line 294](../../mainnet/core/sources/contracts/core/CreatorCore.sol#L294)
  allocated two empty arrays when there were no recipients. The read returned
  the same empty lists.

Both count in the denominator. The tests do not establish equivalence for
all inputs or gas costs.

## Symbolic inputs

[Halmos](../../tools/symbolic.py) installs the original core and runs
the proxy constructor. The [two checks](../../tools/LedgerSymbolic.sol)
issue a symbolic 96-bit quantity to one account, then try to transfer or
burn a second symbolic 96-bit quantity. Each check asserts that the call
succeeds exactly when the balance suffices. It reads both balances and the
supply on success and refusal. A missing check, fewer than two successful
paths, a blocked path or a loop cutoff fails the run.

This covers one ID, two accounts and one operation after issuance. It
does not prove behavior for arbitrary starting states or longer sequences.

## Independent ledger

The [Python model](../../tools/second_model.py) runs the archived proxy
and core in Py-EVM. It tracks four holders and four IDs. After each issuance,
transfer, batch transfer or burn, it compares all 16 balances and four
supplies with its own ledger. A refused call must preserve the ledger.
Seed 6529 produced 137 issues, 83 transfers, 80 batch transfers, 81 burns
and 131 refusals. The model excludes extensions and receiver contracts.

## Reproduce the results

Follow the [test guide](README.md) for ordinary checks, the deep profile
and the fork. The local Foundry runs used `--fuzz-seed 0x6529`.
For the remaining checks, run the commands below from the repository root.
Use separate Python 3.12 environments for Halmos and Py-EVM.

```sh
python tools/campaign.py --solc /path/to/solc-0.8.17
python -m pip install "halmos==0.3.3"
python tools/symbolic.py
```

In the second environment, run these commands. To replay a failure,
use the seed and number of steps reported by the runner.

```sh
python -m pip install "eth-tester[py-evm]==0.13.0b1" "py-evm==0.12.1b1"
python tools/second_model.py --seed 6529 --steps 512
```

The [extended workflow](../../.github/workflows/extended.yml) also runs
these checks on request. It has no schedule.
