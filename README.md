# Meme Lab on Ethereum

[6529 created Meme Lab](https://6529.io/about/meme-lab) for artists who had
already minted a card in [The Memes](https://6529.io/the-memes). Meme Lab gave
those artists room to experiment with the art itself, how many editions to mint,
what to charge and how to reach collectors.

On 31 December 2022, 6529er opened the collection with 39 editions of
[Spread the Memes](https://6529.io/meme-lab/1). Deconstruct went on to mint
9,001 editions of [Hopium](https://6529.io/meme-lab/5). The final mint was
on 29 April 2025 for [The Outsiders Companion](https://6529.io/meme-lab/71)
by Articulate.

<!-- writing: allow hedge: “Should” states how to treat the contract without claiming that the bytecode disables minting. -->
Meme Lab is not part of the 6529 chain core protocol. Minting is now complete
and the NFT art contract should be considered final.

The collection issued **29,061 editions across 71 works**.
At the [25 December 2026 snapshot](https://etherscan.io/block/26710761),
holders had burned 7,306 editions and 21,755 remained outstanding.

[Browse all 71 works](docs/editions.md) or [download the mint record](docs/editions.csv).

## Contract archive

Meme Lab is an ERC-1155 collection on Ethereum at
[`0x4dB52a61Dc491E15A2F78F5aC001c14fFe3568Cb`](https://etherscan.io/address/0x4dB52a61Dc491E15A2F78F5aC001c14fFe3568Cb#code).

The [constructor](mainnet/proxy/sources/contracts/MemeLab.sol) sets
the name `Meme Lab` and symbol `MemeLab`. The [Manifold core](mainnet/core/sources/contracts/ERC1155CreatorImplementation.sol)
handles editions, transfers and permissions through the proxy. At block
26,710,761 the collection had four paid claim extensions and three
burn redemption extensions.

The decision to end minting left the [contract permissions](docs/spec/README.md#collection-and-authority)
in place. The archived code lets the owner and admins mint directly.
Registered extensions use [separate mint functions](docs/spec/README.md#extensions).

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
when proposing changes.

## Licenses and credits

The [Apache License 2.0](LICENSE) covers the tooling and test harness.
The [source notices](NOTICE) identify the MIT and CC0 files in the archive.
The [edition record](docs/editions.md) credits the artists. See
[6529’s description of Meme Lab](https://6529.io/about/meme-lab) for the
collection’s CC0 dedication. The software licenses cover code only.
