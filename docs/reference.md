# Ethereum reference

MemeLab delegates calls to the core. Read the [collection rules](spec/README.md)
for token ownership and other conditions on a caller.

## Deployments

| Contract | Address | Deployment block | Runtime bytes | Source match |
| --- | --- | ---: | ---: | --- |
| [proxy](../mainnet/proxy/sources/contracts/MemeLab.sol) | [`0x4dB52a61Dc491E15A2F78F5aC001c14fFe3568Cb`](https://etherscan.io/address/0x4dB52a61Dc491E15A2F78F5aC001c14fFe3568Cb#code) | [16,303,531](https://etherscan.io/tx/0x0fc7c4e74a6f094310e75c8789e5081858a5db816a1e24415c2d9972222ff0ed) | 808 | Exact |
| [core](../mainnet/core/sources/contracts/ERC1155CreatorImplementation.sol) | [`0x6bf5ed59dE0E19999d264746843FF931c0133090`](https://etherscan.io/address/0x6bf5ed59dE0E19999d264746843FF931c0133090#code) | [16,084,508](https://etherscan.io/tx/0x65e941d3be218c3483d52c62f1eaed87f0fa37ed97e8eb1c8e933b878c5cf9f1) | 24,575 | Exact |
| [claim-44e9](../mainnet/claim-44e9/sources/contracts/manifold/lazyclaim/ERC1155LazyPayableClaim.sol) | [`0x44e94034AFcE2Dd3CD5Eb62528f239686Fc8f162`](https://etherscan.io/address/0x44e94034AFcE2Dd3CD5Eb62528f239686Fc8f162#code) | [15,935,058](https://etherscan.io/tx/0xc05a74ede648fe74f4c5bd1d9c38fce5e89698b8f3daecdb1825cea825080f05) | 15,759 | IPFS digest differs |
| [burn-fa1b](../mainnet/burn-fa1b/sources/contracts/manifold/burnredeem/ERC1155BurnRedeem.sol) | [`0xfa1B15dF09c2944a91A2F9F10A6133090d4119BD`](https://etherscan.io/address/0xfa1B15dF09c2944a91A2F9F10A6133090d4119BD#code) | [16,643,752](https://etherscan.io/tx/0xfdc9950d5902e4d19587c79df3bd985f263cbc226bc3b3b6da8876a7caa1492f) | 23,616 | IPFS digest differs |
| [claim-e7d3](../mainnet/claim-e7d3/sources/contracts/manifold/lazyclaim/ERC1155LazyPayableClaim.sol) | [`0xE7d3982E214F9DFD53d23a7f72851a7044072250`](https://etherscan.io/address/0xE7d3982E214F9DFD53d23a7f72851a7044072250#code) | [16,689,268](https://etherscan.io/tx/0x9bf8e3137a9c162744486953261a607dc5d23ad7e5df5bd21cafea8b98b10941) | 20,229 | Exact |
| [burn-de65](../mainnet/burn-de65/sources/contracts/manifold/burnredeem/ERC1155BurnRedeem.sol) | [`0xde659726CfD166aCa4867994d396EFeF386EAD68`](https://etherscan.io/address/0xde659726CfD166aCa4867994d396EFeF386EAD68#code) | [17,023,675](https://etherscan.io/tx/0x0c43341fece50bb3e5faf3064660b56bb1093e0ed93192dc4082bbe85fcbe5bc) | 21,668 | IPFS digest differs |
| [claim-db8d](../mainnet/claim-db8d/sources/contracts/manifold/lazyclaim/ERC1155LazyPayableClaim.sol) | [`0xDb8d79C775452a3929b86ac5DEaB3e9d38e1c006`](https://etherscan.io/address/0xDb8d79C775452a3929b86ac5DEaB3e9d38e1c006#code) | [16,985,239](https://etherscan.io/tx/0x30354daca034fa529ac5a96374b9e6f224fff4a2c509ae19121bbd57c515416e) | 20,640 | Exact |
| [burn-fc29](../mainnet/burn-fc29/sources/contracts/burnredeem/ERC1155BurnRedeem.sol) | [`0xFc29813Beeb3c7395C7A5f8dfC3352491D5ea0E2`](https://etherscan.io/address/0xFc29813Beeb3c7395C7A5f8dfC3352491D5ea0E2#code) | [17,801,181](https://etherscan.io/tx/0xce59cdc9b055e1b5664cec8fa0e14e1a9a35c549ce0853aa15a2b62c8344d3a9) | 20,853 | IPFS digest differs |
| [claim-26bb](../mainnet/claim-26bb/sources/contracts/lazyclaim/ERC1155LazyPayableClaim.sol) | [`0x26BBEA7803DcAc346D5F5f135b57Cf2c752A02bE`](https://etherscan.io/address/0x26BBEA7803DcAc346D5F5f135b57Cf2c752A02bE#code) | [19,159,652](https://etherscan.io/tx/0x68f9c419448ce4f5d1bf67f30d95b89b41c800cdbb8f8349ebee967d881bde5f) | 22,248 | Exact |
| [library-f56d](../mainnet/library-f56d/sources/contracts/manifold/burnredeem/BurnRedeemLib.sol) | [`0xF56dfC2F506f3fBE85d33FD70653d7bAC0907d56`](https://etherscan.io/address/0xF56dfC2F506f3fBE85d33FD70653d7bAC0907d56#code) | [17,023,662](https://etherscan.io/tx/0x535d5eba68890d9df340aab9d8857c2209d770efa2807b22c01f8089c42b004d) | 5,501 | Exact |
| [library-70b4](../mainnet/library-70b4/sources/contracts/burnredeem/BurnRedeemLib.sol) | [`0x70b4070953cDf0cf33D69322495df78A83B734E9`](https://etherscan.io/address/0x70b4070953cDf0cf33D69322495df78A83B734E9#code) | [17,794,282](https://etherscan.io/tx/0x12ebb5cb38b8d0e1d0a768c82bb9d40ca27a6bd2f0a015404a6f90e34eb5d071) | 5,015 | IPFS digest differs |

## Collection calls

| Signature | Selector | Caller |
| --- | --- | --- |
| `implementation()` | `0x5c60da1b` | Read |
| `VERSION()` | `0xffa1ad74` | Read |
| `approveAdmin(address)` | `0x6d73e669` | Owner |
| `balanceOf(address,uint256)` | `0x00fdd58e` | Read |
| `balanceOfBatch(address[],uint256[])` | `0x4e1273f4` | Read |
| `blacklistExtension(address)` | `0x02e7afb7` | Owner or admin |
| `burn(address,uint256[],uint256[])` | `0x3db0f8ab` | Holder or operator |
| `getAdmins()` | `0x31ae450b` | Read |
| `getApproveTransfer()` | `0x22f374d0` | Read |
| `getExtensions()` | `0x83b7db63` | Read |
| `getFeeBps(uint256)` | `0x0ebd4c7f` | Read |
| `getFeeRecipients(uint256)` | `0xb9c4d9fb` | Read |
| `getFees(uint256)` | `0xd5a06d4c` | Read |
| `getRoyalties(uint256)` | `0xbb3bafd6` | Read |
| `initialize(string,string)` | `0x4cd88b76` | Once at construction |
| `isAdmin(address)` | `0x24d7806c` | Read |
| `isApprovedForAll(address,address)` | `0xe985e9c5` | Read |
| `mintBaseExisting(address[],uint256[],uint256[])` | `0x695c96e6` | Owner or admin |
| `mintBaseNew(address[],uint256[],string[])` | `0xfeeb5a9a` | Owner or admin |
| `mintExtensionExisting(address[],uint256[],uint256[])` | `0xe6c884dc` | Registered extension |
| `mintExtensionNew(address[],uint256[],string[])` | `0x8c6e8472` | Registered extension |
| `name()` | `0x06fdde03` | Read |
| `owner()` | `0x8da5cb5b` | Read |
| `registerExtension(address,string)` | `0x3071a0f9` | Owner or admin |
| `registerExtension(address,string,bool)` | `0x3f0f37f6` | Owner or admin |
| `renounceOwnership()` | `0x715018a6` | Owner |
| `revokeAdmin(address)` | `0x2d345670` | Owner |
| `royaltyInfo(uint256,uint256)` | `0x2a55205a` | Read |
| `safeBatchTransferFrom(address,address,uint256[],uint256[],bytes)` | `0x2eb2c2d6` | Holder or operator |
| `safeTransferFrom(address,address,uint256,uint256,bytes)` | `0xf242432a` | Holder or operator |
| `setApprovalForAll(address,bool)` | `0xa22cb465` | Caller for own account |
| `setApproveTransfer(address)` | `0x596798ad` | Owner or admin |
| `setApproveTransferExtension(bool)` | `0xac0c8cfa` | Registered extension |
| `setBaseTokenURI(string)` | `0x30176e13` | Owner or admin |
| `setBaseTokenURIExtension(string)` | `0x3e6134b8` | Registered extension |
| `setBaseTokenURIExtension(string,bool)` | `0x82dcc0c8` | Registered extension |
| `setMintPermissions(address,address)` | `0xf0cdc499` | Owner or admin |
| `setRoyalties(uint256,address[],uint256[])` | `0x20e4afe2` | Owner or admin |
| `setRoyalties(address[],uint256[])` | `0x332dd1ae` | Owner or admin |
| `setRoyaltiesExtension(address,address[],uint256[])` | `0xb0fe87c9` | Owner or admin |
| `setTokenURI(uint256,string)` | `0x162094c4` | Owner or admin |
| `setTokenURI(uint256[],string[])` | `0xaafb2d44` | Owner or admin |
| `setTokenURIExtension(uint256[],string[])` | `0x61e5bc6b` | Registered extension |
| `setTokenURIExtension(uint256,string)` | `0xe92a89f6` | Registered extension |
| `setTokenURIPrefix(string)` | `0x99e0dd7c` | Owner or admin |
| `setTokenURIPrefixExtension(string)` | `0x66d1e9d0` | Registered extension |
| `supportsInterface(bytes4)` | `0x01ffc9a7` | Read |
| `symbol()` | `0x95d89b41` | Read |
| `tokenExtension(uint256)` | `0x239be317` | Read |
| `totalSupply(uint256)` | `0xbd85b039` | Read |
| `transferOwnership(address)` | `0xf2fde38b` | Owner |
| `unregisterExtension(address)` | `0xce8aee9d` | Owner or admin |
| `uri(uint256)` | `0x0e89341c` | Read |

## Collection events

| Signature | Topic 0 | Indexed fields |
| --- | --- | --- |
| `AdminApproved(address,address)` | `0x7e1a1a08d52e4ba0e21554733d66165fd5151f99460116223d9e3a608eec5cb1` | account, sender |
| `AdminRevoked(address,address)` | `0x7c0c3c84c67c85fcac635147348bfe374c24a1a93d0366d1cfe9d8853cbf89d5` | account, sender |
| `ApprovalForAll(address,address,bool)` | `0x17307eab39ab6107e8899845ad3d59bd9653f200f220920489ca2b5937696c31` | account, operator |
| `ApproveTransferUpdated(address)` | `0x959c0e47a2fe3cf01e237ba4892e2cc3194d77cbfb33e434e40873225d6b595f` | None |
| `DefaultRoyaltiesUpdated(address[],uint256[])` | `0x2b6849d5976d799a5b0ca4dfd6b40a3d7afe9ea72c091fa01a958594f9a2659b` | None |
| `ExtensionApproveTransferUpdated(address,bool)` | `0x072a7592283e2c2d1d56d21517ff6013325e0f55483f4828373ff4d98b0a1a36` | extension |
| `ExtensionBlacklisted(address,address)` | `0x05ac7bc5a606cd92a63365f9fda244499b9add0526b22d99937b6bd88181059c` | extension, sender |
| `ExtensionRegistered(address,address)` | `0xd8cb8ba4086944eabf43c5535b7712015e4d4c714b24bf812c040ea5b7a3e42a` | extension, sender |
| `ExtensionRoyaltiesUpdated(address,address[],uint256[])` | `0x535a93d2cb000582c0ebeaa9be4890ec6a287f98eb2df00c54c300612fd78d8f` | extension |
| `ExtensionUnregistered(address,address)` | `0xd19cf84cf0fec6bec9ddfa29c63adf83a55707c712f32c8285d6180a78901479` | extension, sender |
| `Initialized(uint8)` | `0x7f26b83ff96e1f2b6a682f133852f6798a09c465da95921460cefb3847402498` | None |
| `MintPermissionsUpdated(address,address,address)` | `0x6a835c4fcf7e0d398db3762332fdaa1471814ad39f1e2d6d0b3fdabf8efee3e0` | extension, permissions, sender |
| `OwnershipTransferred(address,address)` | `0x8be0079c531659141344cd1fd0a4f28419497f9722a3daafe3b4186f6b6457e0` | previousOwner, newOwner |
| `RoyaltiesUpdated(uint256,address[],uint256[])` | `0xabb46fe0761d77584bde75697647804ffd8113abd4d8d06bc664150395eccdee` | tokenId |
| `TransferBatch(address,address,address,uint256[],uint256[])` | `0x4a39dc06d4c0dbc64b70af90fd698a233a518aa5d07e595d983b8c0526c8f7fb` | operator, from, to |
| `TransferSingle(address,address,address,uint256,uint256)` | `0xc3d58168c5ae7397731d063d5bbf3d657854427343f4c083240f7aacaa2d0f62` | operator, from, to |
| `URI(string,uint256)` | `0x6bb7ff708619ba0610cba295a58592e0451dee2622938c8755667688daf3529b` | id |

[Rebuild these tables](../tools/reference.py) with `python tools/reference.py --write`.
