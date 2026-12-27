// SPDX-License-Identifier: Apache-2.0
pragma solidity 0.8.37;

import { Fixture } from "./Fixture.sol";

contract Hooks {
    bool public allowed = true;
    uint256 public burned;

    function deny() external {
        allowed = false;
    }

    function supportsInterface(bytes4 id) external pure returns (bool) {
        return id == 0x01ffc9a7 || id == this.approveMint.selector || id == this.onBurn.selector
            || id
                == (this.approveTransfer.selector
                        ^ bytes4(keccak256("setApproveTransfer(address,bool)")));
    }

    function approveMint(address, address[] calldata, uint256[] calldata, uint256[] calldata)
        external
        view
    {
        require(allowed, "Permission denied");
    }

    function approveTransfer(address, address, address, uint256[] calldata, uint256[] calldata)
        external
        view
        returns (bool)
    {
        return allowed;
    }

    function onBurn(address, uint256[] calldata, uint256[] calldata amounts) external {
        burned += amounts[0];
    }
}

contract EmptyRoyalties {
    function supportsInterface(bytes4 id) external pure returns (bool) {
        return id == 0x01ffc9a7 || id == this.getRoyalties.selector;
    }

    function getRoyalties(address, uint256)
        external
        pure
        returns (address[] memory, uint256[] memory)
    {
        return (new address[](0), new uint256[](0));
    }
}

contract RejectingReceiver {
    function onERC1155Received(address, address, uint256, uint256, bytes calldata)
        external
        pure
        returns (bytes4)
    {
        return bytes4(0);
    }

    function onERC1155BatchReceived(
        address,
        address,
        uint256[] calldata,
        uint256[] calldata,
        bytes calldata
    ) external pure returns (bytes4) {
        revert("Rejected batch");
    }
}

contract ExtensionTest is Fixture {
    Hooks internal hook;
    address internal extension;

    function setUp() public override {
        super.setUp();
        hook = new Hooks();
        extension = address(hook);
        lab.registerExtension(extension, "ext/");
    }

    function issue() internal returns (uint256) {
        vm.prank(extension);
        return lab.mintExtensionNew(wallets(ALICE), one(4), new string[](0))[0];
    }

    function testSeparateOrigins() public {
        mint(1);
        assertEq(issue(), 2);
        assertEq(lab.tokenExtension(2), extension);
        vm.expectRevert("Token created by extension");
        lab.mintBaseExisting(wallets(BOB), one(2), one(1));
        vm.prank(extension);
        vm.expectRevert("Token not created by this extension");
        lab.mintExtensionExisting(wallets(BOB), one(1), one(1));
        vm.startPrank(ALICE);
        vm.expectRevert("Mismatched token originators");
        lab.safeBatchTransferFrom(ALICE, BOB, pair(1, 2), pair(1, 1), "");
        vm.expectRevert("Mismatched token originators");
        lab.burn(ALICE, pair(1, 2), pair(1, 1));
        vm.stopPrank();
        assertEq(lab.balanceOf(ALICE, 2), 4);
    }

    function testRemovalAndBlacklist() public {
        issue();
        lab.unregisterExtension(extension);
        assertEq(lab.getExtensions().length, 0);
        assertEq(lab.uri(1), "ext/1");
        vm.prank(extension);
        vm.expectRevert("Must be registered extension");
        lab.mintExtensionExisting(wallets(BOB), one(1), one(1));
        lab.registerExtension(extension, "fixed", true);
        assertEq(lab.uri(1), "fixed");
        lab.blacklistExtension(extension);
        assertEq(lab.getExtensions().length, 0);
        vm.expectRevert("Extension blacklisted");
        lab.registerExtension(extension, "");
        vm.expectRevert("Extension blacklisted");
        lab.uri(1);
        vm.expectRevert("Extension blacklisted");
        lab.tokenExtension(1);
        assertEq(lab.totalSupply(1), 4);
    }

    function testExtensionMetadata() public {
        mint(1);
        issue();
        vm.startPrank(extension);
        lab.setBaseTokenURIExtension("fixed", true);
        assertEq(lab.uri(2), "fixed");
        lab.setBaseTokenURIExtension("base/");
        assertEq(lab.uri(2), "base/2");
        lab.setTokenURIPrefixExtension("prefix/");
        lab.setTokenURIExtension(2, "item");
        assertEq(lab.uri(2), "prefix/item");
        lab.setTokenURIExtension(one(2), new string[](1));
        assertEq(lab.uri(2), "base/2");
        vm.expectRevert("Invalid token");
        lab.setTokenURIExtension(1, "new");
        vm.stopPrank();
        vm.expectRevert("Invalid token");
        lab.setTokenURI(2, "admin");
    }

    function testRoyaltyPrecedence() public {
        issue();
        lab.setRoyalties(wallets(ALICE), one(100));
        lab.setRoyaltiesExtension(extension, wallets(BOB), one(200));
        (address[] memory p, uint256[] memory r) = lab.getRoyalties(1);
        assertEq(p, wallets(BOB));
        assertEq(r, one(200));
        lab.setRoyalties(1, wallets(CAROL), one(300));
        (address receiver, uint256 value) = lab.royaltyInfo(1, 10000);
        assertEq(receiver, CAROL);
        assertEq(value, 300);
        lab.setRoyalties(1, new address[](0), new uint256[](0));
        assertEq(lab.getFeeRecipients(1), wallets(BOB));
    }

    function testEmptyRoyaltyResponseUsesConfiguredRate() public {
        address empty = address(new EmptyRoyalties());
        lab.registerExtension(empty, "");
        lab.setRoyaltiesExtension(empty, wallets(BOB), one(200));
        vm.prank(empty);
        lab.mintExtensionNew(wallets(ALICE), one(1), new string[](0));
        (address receiver, uint256 amount) = lab.royaltyInfo(1, 10000);
        assertEq(receiver, BOB);
        assertEq(amount, 200);
    }

    function testPermissionDenialRollsBackAllocation() public {
        vm.expectRevert("Invalid address");
        lab.setMintPermissions(extension, ALICE);
        Hooks permissions = new Hooks();
        permissions.deny();
        lab.setMintPermissions(extension, address(permissions));
        vm.prank(extension);
        vm.expectRevert("Permission denied");
        lab.mintExtensionNew(wallets(ALICE), one(4), new string[](0));
        lab.setMintPermissions(extension, address(0));
        assertEq(issue(), 1);
        lab.setMintPermissions(extension, address(permissions));
        vm.prank(extension);
        vm.expectRevert("Permission denied");
        lab.mintExtensionExisting(wallets(ALICE), one(1), one(2));
        assertEq(lab.totalSupply(1), 4);
    }

    function testTransferApprovalAndPostBurn() public {
        issue();
        hook.deny();
        vm.prank(ALICE);
        vm.expectRevert("Extension approval failure");
        lab.safeTransferFrom(ALICE, BOB, 1, 1, "");
        assertEq(lab.balanceOf(ALICE, 1), 4);
        vm.prank(extension);
        lab.setApproveTransferExtension(false);
        vm.prank(ALICE);
        lab.burn(ALICE, one(1), one(3));
        assertEq(hook.burned(), 3);
        assertEq(lab.totalSupply(1), 1);
        lab.setApproveTransfer(extension);
        assertEq(lab.getApproveTransfer(), extension);
        vm.prank(ALICE);
        vm.expectRevert("Extension approval failure");
        lab.burn(ALICE, one(1), one(1));
        assertEq(hook.burned(), 3);
    }

    function testReceiverRefusalsAreAtomic() public {
        address reject = address(new RejectingReceiver());
        vm.expectRevert("ERC1155: ERC1155Receiver rejected tokens");
        lab.mintBaseNew(wallets(reject), one(2), new string[](0));
        assertEq(mint(2), 1);
        vm.prank(ALICE);
        vm.expectRevert("Rejected batch");
        lab.safeBatchTransferFrom(ALICE, reject, one(1), one(2), "");
        assertEq(lab.balanceOf(ALICE, 1), 2);
        assertEq(lab.balanceOf(reject, 1), 0);
    }
}
