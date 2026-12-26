// SPDX-License-Identifier: Apache-2.0
pragma solidity 0.8.37;

/// @notice Collection calls through the MemeLab proxy, including its implementation getter.
interface IMemeLab {
    function implementation() external view returns (address);
    function VERSION() external view returns (uint256);
    function approveAdmin(address admin) external;
    function balanceOf(address account, uint256 id) external view returns (uint256);
    function balanceOfBatch(address[] calldata accounts, uint256[] calldata ids)
        external
        view
        returns (uint256[] memory);
    function blacklistExtension(address extension) external;
    function burn(address account, uint256[] calldata tokenIds, uint256[] calldata amounts) external;
    function getAdmins() external view returns (address[] memory admins);
    function getApproveTransfer() external view returns (address);
    function getExtensions() external view returns (address[] memory extensions);
    function getFeeBps(uint256 tokenId) external view returns (uint256[] memory);
    function getFeeRecipients(uint256 tokenId) external view returns (address[] memory);
    function getFees(uint256 tokenId) external view returns (address[] memory, uint256[] memory);
    function getRoyalties(uint256 tokenId)
        external
        view
        returns (address[] memory, uint256[] memory);
    function initialize(string calldata _name, string calldata _symbol) external;
    function isAdmin(address admin) external view returns (bool);
    function isApprovedForAll(address account, address operator) external view returns (bool);
    function mintBaseExisting(
        address[] calldata to,
        uint256[] calldata tokenIds,
        uint256[] calldata amounts
    ) external;
    function mintBaseNew(address[] calldata to, uint256[] calldata amounts, string[] calldata uris)
        external
        returns (uint256[] memory);
    function mintExtensionExisting(
        address[] calldata to,
        uint256[] calldata tokenIds,
        uint256[] calldata amounts
    ) external;
    function mintExtensionNew(
        address[] calldata to,
        uint256[] calldata amounts,
        string[] calldata uris
    ) external returns (uint256[] memory tokenIds);
    function name() external view returns (string memory);
    function owner() external view returns (address);
    function registerExtension(address extension, string calldata baseURI) external;
    function registerExtension(address extension, string calldata baseURI, bool baseURIIdentical)
        external;
    function renounceOwnership() external;
    function revokeAdmin(address admin) external;
    function royaltyInfo(uint256 tokenId, uint256 value) external view returns (address, uint256);
    function safeBatchTransferFrom(
        address from,
        address to,
        uint256[] calldata ids,
        uint256[] calldata amounts,
        bytes calldata data
    ) external;
    function safeTransferFrom(
        address from,
        address to,
        uint256 id,
        uint256 amount,
        bytes calldata data
    ) external;
    function setApprovalForAll(address operator, bool approved) external;
    function setApproveTransfer(address extension) external;
    function setApproveTransferExtension(bool enabled) external;
    function setBaseTokenURI(string calldata uri_) external;
    function setBaseTokenURIExtension(string calldata uri_) external;
    function setBaseTokenURIExtension(string calldata uri_, bool identical) external;
    function setMintPermissions(address extension, address permissions) external;
    function setRoyalties(
        uint256 tokenId,
        address[] calldata receivers,
        uint256[] calldata basisPoints
    ) external;
    function setRoyalties(address[] calldata receivers, uint256[] calldata basisPoints) external;
    function setRoyaltiesExtension(
        address extension,
        address[] calldata receivers,
        uint256[] calldata basisPoints
    ) external;
    function setTokenURI(uint256 tokenId, string calldata uri_) external;
    function setTokenURI(uint256[] calldata tokenIds, string[] calldata uris) external;
    function setTokenURIExtension(uint256[] calldata tokenIds, string[] calldata uris) external;
    function setTokenURIExtension(uint256 tokenId, string calldata uri_) external;
    function setTokenURIPrefix(string calldata prefix) external;
    function setTokenURIPrefixExtension(string calldata prefix) external;
    function supportsInterface(bytes4 interfaceId) external view returns (bool);
    function symbol() external view returns (string memory);
    function tokenExtension(uint256 tokenId) external view returns (address);
    function totalSupply(uint256 tokenId) external view returns (uint256);
    function transferOwnership(address newOwner) external;
    function unregisterExtension(address extension) external;
    function uri(uint256 tokenId) external view returns (string memory);
}
