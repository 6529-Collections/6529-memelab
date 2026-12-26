// SPDX-License-Identifier: Apache-2.0
pragma solidity 0.8.37;

import { Fixture } from "./Fixture.sol";

contract RolesTest is Fixture {
    function testAdminWritesRejectUnprivilegedCaller() public {
        mint(1);
        vm.startPrank(BOB);
        vm.expectRevert(bytes(ADMIN));
        lab.mintBaseNew(wallets(BOB), one(1), new string[](0));
        vm.expectRevert(bytes(ADMIN));
        lab.mintBaseExisting(wallets(BOB), one(1), one(1));
        vm.expectRevert(bytes(ADMIN));
        lab.setTokenURI(1, "other");
        vm.expectRevert(bytes(ADMIN));
        lab.setTokenURI(one(1), new string[](1));
        vm.expectRevert(bytes(ADMIN));
        lab.setTokenURIPrefix("other");
        vm.expectRevert(bytes(ADMIN));
        lab.setBaseTokenURI("other");
        vm.expectRevert(bytes(ADMIN));
        lab.setRoyalties(wallets(BOB), one(100));
        vm.expectRevert(bytes(ADMIN));
        lab.setRoyalties(1, wallets(BOB), one(100));
        vm.expectRevert(bytes(ADMIN));
        lab.setRoyaltiesExtension(CAROL, wallets(BOB), one(100));
        vm.expectRevert(bytes(ADMIN));
        lab.registerExtension(address(this), "");
        vm.expectRevert(bytes(ADMIN));
        lab.registerExtension(address(this), "", true);
        vm.expectRevert(bytes(ADMIN));
        lab.unregisterExtension(address(this));
        vm.expectRevert(bytes(ADMIN));
        lab.blacklistExtension(address(this));
        vm.expectRevert(bytes(ADMIN));
        lab.setMintPermissions(address(this), CAROL);
        vm.expectRevert(bytes(ADMIN));
        lab.setApproveTransfer(CAROL);
        vm.stopPrank();
        assertEq(lab.totalSupply(1), 1);
        assertEq(lab.getExtensions().length, 0);
        assertEq(lab.getApproveTransfer(), address(0));
    }

    function testOwnerAndExtensionWritesRejectAdmin() public {
        lab.approveAdmin(BOB);
        vm.startPrank(BOB);
        vm.expectRevert(bytes(OWNER));
        lab.transferOwnership(CAROL);
        vm.expectRevert(bytes(OWNER));
        lab.renounceOwnership();
        vm.expectRevert("Must be registered extension");
        lab.mintExtensionNew(wallets(ALICE), one(1), new string[](0));
        vm.expectRevert("Must be registered extension");
        lab.mintExtensionExisting(wallets(ALICE), one(1), one(1));
        vm.expectRevert("Must be registered extension");
        lab.setBaseTokenURIExtension("uri");
        vm.expectRevert("Must be registered extension");
        lab.setBaseTokenURIExtension("uri", true);
        vm.expectRevert("Must be registered extension");
        lab.setTokenURIExtension(1, "uri");
        vm.expectRevert("Must be registered extension");
        lab.setTokenURIExtension(one(1), new string[](1));
        vm.expectRevert("Must be registered extension");
        lab.setTokenURIPrefixExtension("prefix");
        vm.expectRevert("Must be registered extension");
        lab.setApproveTransferExtension(false);
        vm.stopPrank();
        assertEq(lab.owner(), address(this));
    }
}
