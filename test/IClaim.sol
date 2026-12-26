// SPDX-License-Identifier: Apache-2.0
pragma solidity 0.8.37;

/// @notice Native payment and distribution calls used by the claim-26bb tests.
interface IClaim {
    function MINT_FEE() external view returns (uint256);
    function airdrop(
        address creatorContractAddress,
        uint256 instanceId,
        address[] calldata recipients,
        uint256[] calldata amounts
    ) external;

    struct Claim {
        uint32 total;
        uint32 totalMax;
        uint32 walletMax;
        uint48 startDate;
        uint48 endDate;
        uint8 storageProtocol;
        bytes32 merkleRoot;
        string location;
        uint256 tokenId;
        uint256 cost;
        address paymentReceiver;
        address erc20;
        address signingAddress;
    }
    function getClaim(address creatorContractAddress, uint256 instanceId)
        external
        view
        returns (Claim memory claim);
    function getTotalMints(address minter, address creatorContractAddress, uint256 instanceId)
        external
        view
        returns (uint32);

    struct ClaimParameters {
        uint32 totalMax;
        uint32 walletMax;
        uint48 startDate;
        uint48 endDate;
        uint8 storageProtocol;
        bytes32 merkleRoot;
        string location;
        uint256 cost;
        address paymentReceiver;
        address erc20;
        address signingAddress;
    }
    function initializeClaim(
        address creatorContractAddress,
        uint256 instanceId,
        ClaimParameters calldata claimParameters
    ) external;
    function mint(
        address creatorContractAddress,
        uint256 instanceId,
        uint32 mintIndex,
        bytes32[] calldata merkleProof,
        address mintFor
    ) external payable;
    function mintBatch(
        address creatorContractAddress,
        uint256 instanceId,
        uint16 mintCount,
        uint32[] calldata mintIndices,
        bytes32[][] calldata merkleProofs,
        address mintFor
    ) external payable;
    function updateTokenURIParams(
        address creatorContractAddress,
        uint256 instanceId,
        uint8 storageProtocol,
        string calldata location
    ) external;
}
