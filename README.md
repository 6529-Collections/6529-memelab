# MemeLab on Ethereum

MemeLab is an ERC-1155 collection on Ethereum at
[`0x4dB52a61Dc491E15A2F78F5aC001c14fFe3568Cb`](https://etherscan.io/address/0x4dB52a61Dc491E15A2F78F5aC001c14fFe3568Cb#code).

Minting is inactive. From 31 December 2022 to 29 April 2025, the collection
issued **29,061 units across 71 works**. At the [25 December 2026 snapshot](https://etherscan.io/block/26710761),
7,306 units had been burned and 21,755 remained outstanding.

[Browse the 71 works](docs/editions.md) or [download the mint record](docs/editions.csv).
The collection began with [Spread the Memes](https://6529.io/meme-lab/1) by 6529er.
Its last work was [The Outsiders Companion](https://6529.io/meme-lab/71) by Articulate.

## Contract archive

The [MemeLab constructor](mainnet/proxy/sources/contracts/MemeLab.sol) sets
the name and symbol. The [Manifold core](mainnet/core/sources/contracts/ERC1155CreatorImplementation.sol)
handles editions, transfers and permissions through the proxy. At
block 26,710,761 the collection had
four paid claim extensions and three burn redemption extensions.

| To do this | Start here |
| --- | --- |
| Check the 71 supplies, origins and metadata URIs | [Compare the CSV with Ethereum](docs/testing/README.md#ethereum-fork) |
| Read an edition or rebuild balances | [Integration guide](docs/integrators.md) and [ABIs](abi) |
| Follow a mint from payment to transfer log | [Architecture](docs/architecture.md) |
| Look up a deployment, selector, role or event topic | [Ethereum reference](docs/reference.md) |
| Check a rule against a test | [Behavior specification](docs/spec/README.md) |
| Recompile the deployed contracts | [Source archive](mainnet/README.md) |
| Run the deep tests or check coverage | [Testing guide](docs/testing/README.md) |
| Check the measured results and their limits | [Validation record](docs/testing/validation.md) |
| Review assumptions and gaps | [Invariants](docs/audit/invariants.md) and [limitations](docs/audit/known-limitations.md) |

## Run the tests

Install [Foundry v1.7.1](https://github.com/foundry-rs/foundry/releases/tag/v1.7.1)
and run these commands from the repository root.

```sh
git submodule update --init
forge test
```

Foundry downloads Solidity 0.8.37 for the test harness on first use. Tests execute
the archived bytecode locally. No wallet or RPC endpoint is required.
[Fixture.sol](test/Fixture.sol) installs the core at its Ethereum address and
runs the proxy constructor against fresh storage.

## What the archive establishes

Solidity 0.8.17 reproduces the creation and runtime bytes of the proxy, core,
three claims and one library exactly. For five other contracts the executable
bytes match and the IPFS metadata digest differs. The archive records both
the match class and the full Ethereum bytecode for each contract.

Follow the [contribution guide](CONTRIBUTING.md) and [security policy](SECURITY.md)
when proposing changes. Archived sources retain their [original licenses](NOTICE).
