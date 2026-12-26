# Accounting invariants

The [stateful tests](../../test/Invariant.t.sol) check these relationships after
each generated action. The [specification](../spec/README.md) maps each ID to
its test.

## INV-1 · Edition ledger

Three holders start with zero units of an allocated base ID. A handler issues
units, moves up to a holder's balance or burns up to that balance. It maintains
a second ledger from action inputs. After every call the test checks that each
balance equals the modeled balance and their sum equals `totalSupply(1)`.
Supply plus burns must equal issuance. The proxy must still point to the
archived implementation.

Self transfers and zero quantities are valid inputs. The handler uses at most
96 bits for each issuance. No other account receives this ID in the campaign.

## INV-2 · Transfer logs

[ReplayTest](../../test/Replay.t.sol) processes logs in emission order. It
derives both balances and supply from the zero address convention, then checks
the result against the proxy. The history contains a batch mint, an additional
single mint, single and batch transfers and a batch burn.

## INV-3 · Claim settlement

One funded buyer pays a fixed price plus the extension fee and a variable
excess. An admin can send additional units to the same buyer. Membership
discounts, withdrawals, transfers and burns are outside this model.

| Read | Expected value |
| --- | --- |
| Buyer units, claim total and outstanding supply | Paid units plus gifts |
| Receiver's ETH | Paid units times price |
| Extension's ETH | Paid units times fee plus cumulative excess |
| Buyer, receiver and extension ETH combined | Initial buyer funding |

The redemption example checks a different settlement rule.
[BurnTest](../../test/Burn.t.sol) checks that the extension refunds the payment
for units it cannot fill.
