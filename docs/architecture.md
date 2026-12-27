# How MemeLab handles a call

A wallet calls the [MemeLab proxy](../mainnet/proxy/sources/contracts/MemeLab.sol).
The proxy answers `implementation()` itself. Its fallback delegates to the
[ERC-1155 implementation](../mainnet/core/sources/contracts/ERC1155CreatorImplementation.sol).
This keeps token balances, admin grants, the extension registry and collection settings
in the proxy's storage. Use the proxy address when querying them.

```mermaid
flowchart LR
    Wallet -->|transfer or read| Proxy[MemeLab proxy]
    Wallet -->|mint| Claim[Claim extension]
    Wallet -->|redeem| Burn[Burn extension]
    Claim -->|new or existing ID| Proxy
    Burn -->|burn and mint| Proxy
    Burn -->|linked versions| Library[BurnRedeemLib]
    Proxy -->|delegatecall| Core[ERC1155CreatorImplementation]
```

## Where state lives

[ERC1155Creator](../mainnet/proxy/sources/contracts/manifold/ERC1155Creator.sol)
sets the EIP-1967 implementation slot in its constructor and calls the initializer
by delegation. The archived proxy exposes no upgrade function. The
[compiler layout](../mainnet/core/storage.json) describes the delegated state.
The proxy constructor uses a separate fixed slot for the implementation address.

[CreatorCore](../mainnet/core/sources/contracts/core/CreatorCore.sol) tracks each
ID's origin, URI settings and royalties. [ERC1155CreatorCore](../mainnet/core/sources/contracts/core/ERC1155CreatorCore.sol)
checks mint permissions and calls transfer and burn hooks. The implementation
adds per-ID supply accounting to OpenZeppelin's balance updates.

## From a claim to an edition

[Claim-26bb](../test/Claim.t.sol) reserves the ID before a collector pays.

1. A creator admin initializes an instance on a registered extension.
2. The extension asks the collection to mint a new ID with zero units. It records
   the link between the instance and the returned token ID.
3. A collector pays the extension. It checks the instance terms and calls
   `mintExtensionExisting` on the collection. The proxy emits the transfer log.
4. Later transfers go through the collection. A burn reduces outstanding supply.
   The claim's cumulative issued count and the collection's current supply answer
   different questions.

The [earlier claims](../test/LegacyClaims.t.sol) differ. Claim-44e9 allocates
its ID on the first mint. It requires the timestamp to be **after** the start
and forwards the full price. Claim-e7d3 and claim-db8d allocate the ID
during initialization and retain a mint fee.

The [redemption test](../test/Burn.t.sol) exchanges two units of one ID for three of
another. Those ratios come from the test's chosen parameters.

## Authority and metadata

The owner can appoint admins. The registry gives extensions a separate right to
issue their own IDs. An admin can register a new extension, so a registry read
must name the block it describes. [Registration](reference.md#collection-calls)
does not give an extension the right to issue base tokens.

For a token URI the core checks the ID and blacklist, then tries a stored per-ID
string with its optional prefix. Otherwise it asks a compatible extension for
the URI or uses the applicable base URI. Removing registration leaves the token's
origin in storage. Blacklisting changes what callers can read.

Royalty lookups try the token setting, a compatible extension's nonempty reply,
the extension setting and finally the collection default. A quote moves no funds.
For a [split royalty](spec/README.md), use `getRoyalties`. The single-recipient
call reverts when the quote has more than one payee.
