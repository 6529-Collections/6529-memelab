# Scope and limitations

The [snapshot](../../mainnet/README.md) describes Ethereum at one block.
Admins, approved operators, extension settings, royalties and metadata can
change. Read state again for decisions about a different block.

- **Source fidelity.** Five compiler metadata digests differ. An executable
  match does not establish the exact comments or source text originally used.
- **Storage.** The archive contains code and a layout. The local tests start
  with fresh storage. They do not reconstruct historical balances, sales or
  admin actions.
- **Extensions.** Native payments run against the four claim and three burn
  deployments. Membership, delegated or signed claims, external currencies
  and third-party registry behavior need separate tests.
- **Coverage.** The trace checks count selectors and selected call outcomes.
  They cannot measure every branch. The [validation record](../testing/validation.md)
  gives the scope of the mutation, ledger and symbolic checks. None establishes
  all possible interactions or constitutes an independent audit.
- **Metadata.** A URI read returns a string. Availability, integrity and
  licensing of content behind that URI are separate questions.

[Report concerns](../../SECURITY.md) about deployed behavior directly to a maintainer.
