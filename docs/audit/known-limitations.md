# Scope and limitations

The [snapshot](../../mainnet/README.md) describes Ethereum at one block.
Admins, approved operators, extension settings, royalties and metadata can
change. Read state again for decisions about a different block.

- **Source fidelity.** Five compiler metadata digests differ. An executable
  match does not establish the exact comments or source text originally used.
- **Storage.** The archive contains code and a layout. The local tests start
  with fresh storage. They do not reconstruct historical balances, sales or
  admin actions.
- **Extensions.** The behavior tests exercise a paid claim and one burn
  redemption version. Other registered versions receive compile and bytecode
  checks. Their individual payment paths, membership systems, delegated mints,
  signed claims, external tokens and third-party registries need separate tests.
- **Coverage.** Selector reach counts successful calls. It does not measure
  every branch or state combination. The mutation sample covers five edits.
  The accounting models use bounded inputs. This repository makes no claim of
  a formal proof or independent audit.
- **Metadata.** A URI read returns a string. Availability, integrity and
  licensing of content behind that URI are separate questions.

[Report concerns](../../SECURITY.md) about deployed behavior directly to a maintainer.
