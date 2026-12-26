# Reading MemeLab

Use the [core ABI](../abi/core.json) at the proxy address. The
[proxy ABI](../abi/proxy.json) supplies `implementation()`. Solidity callers
can import the [combined interface](../src/IMemeLab.sol).
For an extension, select its own ABI by address from the [deployment table](reference.md#deployments).

## Read a token

Set `ETH_RPC_URL` to an Ethereum archive endpoint. These Foundry calls use the
same historical block. They require no signing key.

```sh
lab=0x4dB52a61Dc491E15A2F78F5aC001c14fFe3568Cb
block=26710761
cast call "$lab" 'implementation()(address)' --block "$block"
cast call "$lab" 'getExtensions()(address[])' --block "$block"
cast call "$lab" 'totalSupply(uint256)(uint256)' 1 --block "$block"
cast call "$lab" 'uri(uint256)(string)' 1 --block "$block"
cast call "$lab" 'getRoyalties(uint256)(address[],uint256[])' 1 --block "$block"
```

At this block token 1 had 39 outstanding units. Its royalty read returned
one recipient with a rate of 690 basis points.

Query `totalSupply(id)` per ID. A zero result alone cannot distinguish an
unallocated ID, an initialized claim or an edition whose holders burned every unit.
For a base token `tokenExtension(id)` reverts. A blacklist can also make this call
revert. Preserve the reason when reporting the result.

## Rebuild balances

Start at the proxy's deployment block, 16,303,531. Filter logs by the proxy address
and the [transfer topics](reference.md#collection-events). Sort by block number,
transaction index and log index. For each single transfer, or each ID and value in
a batch, apply the following rules in order.

- For a zero sender, increase supply. Otherwise subtract from the sender.
- For a zero recipient, decrease supply. Otherwise add to the recipient.
- Keep repeated IDs and zero values. A zero mint can establish an ID.
- Save the block hash with the checkpoint. On a reorganization, return to the
  last common block before replaying the replacement logs.

[ReplayTest](../test/Replay.t.sol) compares the reconstructed ledger with contract
reads. URI settings and extension terms need separate reads. A transfer log alone
cannot tell you the mint price, file contents or current royalty recipients.

## Interpret a mint

A claim instance ID belongs to an extension and creator pair. Read
`getClaimForToken` on [claim-26bb](../abi/claim-26bb.json) for its mapping.
Other extensions have their own ABIs. Recheck the active contract, payment token,
start and end, quantity limits, fee and recipient at the block you use.
The paid claim and burn examples differ in their handling of excess ETH.
[The specification](spec/README.md#paid-claims-and-redemption) links both tests.
