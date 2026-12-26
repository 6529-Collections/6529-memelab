# Ethereum source archive

The [manifest](manifest.json) fixes chain ID 1 at finalized
[block 26,710,761](https://etherscan.io/block/26710761), 25 December 2026
at 23:50:47 UTC. Its block hash is
`0x3812bde5c39a51b315922f914cc4cc074c019760d4ea38b25a76b007b9a8e68b`.

The proxy's `implementation()` identified the core. Its `getExtensions()`
returned the seven extension addresses in the [deployment table](../docs/reference.md#deployments).
Two burn contracts link separate copies of BurnRedeemLib. Directory suffixes
use the first four hexadecimal digits of each extension or library address.

## Source and bytecode

Each contract directory contains the original compiler paths under `sources/`,
compiler metadata, deployment input in `creation.hex` and Ethereum code in
`runtime.hex`. The [ABI files](../abi) use the same directory names.
Paths containing `node_modules` belong to the original compiler input.
Git preserves source bytes including line endings and trailing spaces.

The source and compiler records come from Sourcify's Ethereum contract endpoint.
For example, [MemeLab's record](https://sourcify.dev/server/v2/contract/1/0x4dB52a61Dc491E15A2F78F5aC001c14fFe3568Cb?fields=all)
includes the contract creation, runtime, source files and metadata. Replace the
address to inspect another deployment. Each compiler run uses its own optimizer
settings, library addresses and remappings.

## Recompile offline

Install Python 3.12, Foundry v1.7.1 and native
[Solidity 0.8.17](https://github.com/ethereum/solidity/releases/tag/v0.8.17).
From the repository root, pass the path of that compiler.

```sh
python tools/verify.py --solc /path/to/solc-0.8.17
```

[The verifier](../tools/verify.py) reconstructs standard JSON input,
checks compiler metadata, ABI and the core storage layout, compares the
constructor arguments and verifies the creation and runtime hashes. It fills
registry immutables at compiler-defined offsets with the constructor words.
Each deployed library embeds its own address in the initial PUSH20 instruction.

For `claim-44e9`, `burn-fa1b`, `burn-de65`, `burn-fc29` and `library-70b4`,
only the 32-byte IPFS digest in the final CBOR trailer differs. The verifier
checks the trailer framing, compiler version, full archived hashes and every
other byte. The exact original source text for those five remains unconfirmed.

## Check independently

1. Read the block by number from an Ethereum archive node. Compare its hash
   and timestamp with the manifest. Run the [fork test](../docs/testing/README.md#ethereum-fork).
2. Compare `eth_getCode` at that block with each runtime. Read each creation
   transaction by its manifest hash. For direct deployments compare its input
   with the whole creation file and its receipt address with the recorded address.
3. For CREATE2 transactions check the destination factory and the first 32 bytes
   of input against the salt. Compare the rest with the creation file.
   The verifier derives the address from the factory, salt and init code hash.
4. Record any newly observed implementation or registry separately with a block
   number and hash. Keep the previous snapshot reproducible.
