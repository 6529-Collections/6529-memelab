# MemeLab behavior

The rules below describe the [archived contracts](../../mainnet/README.md).
The [reference](../reference.md) lists every collection selector and event.
Each row names a test in [test](../../test) or [fork](../../fork).
Run `python tools/reference.py` to check the mapping.

## Collection and authority

| Rule | Behavior | Test |
| --- | --- | --- |
| LAB-1 | Construction initializes the proxy once with name `Meme Lab`, symbol `MemeLab` and the deploying account as owner. The core reports version 2. | `testConstructorAndInterfaces` |
| LAB-2 | At the pinned block, the proxy points to the recorded implementation. The registered extensions and the code hashes match the archive. | `testPinnedMainnet` |
| LAB-3 | The owner can add and remove admins. Adding the same admin twice leaves one entry. Revocation removes the grant. | `testAdminLifecycle` |
| LAB-4 | Transferring or renouncing ownership leaves explicit admin grants in place. | `testOwnershipPreservesExplicitAdmins` |
| LAB-5 | Base minting, metadata, royalty settings, transfer policy and extension management require the owner or an admin. | `testAdminWritesRejectUnprivilegedCaller` |
| LAB-6 | An admin grant alone gives neither ownership powers nor the rights of a registered extension. | `testOwnerAndExtensionWritesRejectAdmin` |
| LAB-7 | The [edition record](../editions.md) covers each allocated ID once. Its outstanding supply, URI and mint origin match the proxy at the same block. | `testEditionRecord` |

## Editions and accounting

| Rule | Behavior | Test |
| --- | --- | --- |
| ED-1 | Burning the last unit leaves the ID allocated. An admin can issue more units of a base ID. | `testMintAndBurnToZeroThenReissue` |
| ED-2 | With multiple recipients a new mint allocates one ID. A single quantity applies to everyone. A vector assigns quantities by position. | `testFuzzMultipleRecipients` |
| ED-3 | One recipient can receive several new IDs. A transfer changes balances while a burn also decreases each affected supply. | `testBatchMintTransferAndBurn` |
| ED-4 | A zero quantity can allocate an ID. Invalid array shapes, a zero mint recipient and unallocated IDs in an existing mint revert. | `testBadMintShapesAndIds` |
| ED-5 | An approved operator can transfer and burn. Revocation removes both rights. | `testFuzzOperatorApprovalAndRevocation` |
| ED-6 | A failed transfer or burn rolls back the whole batch, including earlier entries for the same ID. | `testBatchFailureRollsBackEarlierIds` |
| ED-7 | A receiver that returns the wrong selector or reverts can reject delivery. The failed operation leaves balances unchanged. | `testReceiverRefusalsAreAtomic` |
| ED-8 | A stored URI takes its prefix. Clearing it restores the base URI plus the decimal ID. | `testMetadataPriority` |
| ED-9 | For a single receiver, the royalty equals the sale value times the rate in basis points divided by 10,000, rounded down when the product fits. | `testFuzzRoyaltyRounding` |
| ED-10 | Configured rates must sum to less than 10,000. The split reads return all recipients. The single receiver read reverts on a split. | `testSplitRoyaltiesAndLimit` |
| ED-11 | Two recipients sharing a quantity and URI receive the same new ID. | `testOneQuantityAndOneURIForTwoRecipients` |
| INV-1 | Within the modeled accounts, each balance matches the ledger. Outstanding supply plus burns equals issuance. | `invariant_balancesAndSupply` |
| INV-2 | Replaying single and batch transfers from issuance through burn reproduces balances and supplies. | `testFuzzReplay` |

## Extensions

| Rule | Behavior | Test |
| --- | --- | --- |
| EXT-1 | Base and extension IDs have distinct mint rights. Each transfer or burn batch must share an origin. | `testSeparateOrigins` |
| EXT-2 | Removing an extension stops new mints through it. Blacklisting also blocks registration, URI reads and origin reads for its tokens. | `testRemovalAndBlacklist` |
| EXT-3 | A registered extension controls its own IDs. Its fallback URI can be identical for every ID or include the decimal ID. | `testExtensionMetadata` |
| EXT-4 | Token royalties override extension settings. Removing that override restores the extension rate when configured. | `testRoyaltyPrecedence` |
| EXT-5 | A rejected permission check rolls back ID allocation. | `testPermissionDenialRollsBackAllocation` |
| EXT-6 | A transfer hook can deny movement. A successful burn calls the originating extension when it supports the callback. | `testTransferApprovalAndPostBurn` |
| EXT-7 | An empty royalty response from the extension leaves the configured extension rate in effect. | `testEmptyRoyaltyResponseUsesConfiguredRate` |

## Paid claims and redemption

CL-1 through CL-6 and INV-3 use [claim-26bb](../../abi/claim-26bb.json).
The [three earlier claims](../../test/LegacyClaims.t.sol) use their original
parameter layouts. Both redemption cases run against all three
[burn deployments](../reference.md#deployments). All cases start with fresh state.

| Rule | Behavior | Test |
| --- | --- | --- |
| CL-1 | Claim initialization allocates a zero supply ID. A creator admin can change the location and storage protocol. | `testRegistrationAndMetadata` |
| CL-2 | Native payments send the price to the configured receiver. The claim holds the fee. A wallet cap limits paid mints. | `testPaidMintAndWalletLimit` |
| CL-3 | Underpayment rolls back the claim and wallet counts. | `testUnderpaymentRollsBackCounts` |
| CL-4 | A claim with a finite end accepts mints at both boundary timestamps. | `testWindowIncludesBothEndpoints` |
| CL-5 | An admin airdrop can increase a finite maximum to the new total. The next paid mint still observes the maximum. | `testBatchAndAdminAirdrop` |
| CL-6 | An allowlist leaf binds the address and mint index. An index can be consumed once per claim. | `testAllowlistIndexAndProof` |
| CL-7 | Claim-44e9 allocates the ID at first mint. Sales start after the configured start time and the receiver gets the full price. | `testFirstClaimForwardsFullPrice` |
| CL-8 | Claim-e7d3 and claim-db8d allocate the ID at setup, retain the fee and enforce the wallet cap. | `testE7d3ClaimKeepsFee`, `testDb8dClaimKeepsFee` |
| INV-3 | Paid units plus gifts equal outstanding units without burns. The claim retains fees and excess native payment in the modeled flow. | `invariant_paymentsAndDistribution` |
| BR-1 | The single redemption call limits fills to remaining supply, burns the corresponding inputs, issues the outputs and refunds excess payment. | `testBurnRedeemLimitedFillAndRefund` |
| BR-2 | Underpayment or missing burn approval prevents settlement. | `testRedemptionRequiresPaymentAndApproval` |
