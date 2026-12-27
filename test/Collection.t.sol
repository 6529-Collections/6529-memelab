// SPDX-License-Identifier: Apache-2.0
pragma solidity 0.8.37;

import { Fixture } from "./Fixture.sol";

contract CollectionTest is Fixture {
    event AdminApproved(address indexed account, address indexed sender);
    event TransferSingle(
        address indexed operator,
        address indexed from,
        address indexed to,
        uint256 id,
        uint256 amount
    );

    function testConstructorAndInterfaces() public {
        assertEq(lab.implementation(), CORE);
        assertEq(lab.name(), "Meme Lab");
        assertEq(lab.symbol(), "MemeLab");
        assertEq(lab.VERSION(), 2);
        assertEq(lab.owner(), address(this));
        assertTrue(lab.isAdmin(address(this)));
        assertEq(lab.getAdmins().length, 0);
        assertTrue(lab.supportsInterface(0xd9b67a26));
        assertTrue(lab.supportsInterface(0x0e89341c));
        assertFalse(lab.supportsInterface(0xffffffff));
        vm.expectRevert("Initializable: contract is already initialized");
        lab.initialize("Other", "X");
    }

    function testAdminLifecycle() public {
        vm.expectEmit(address(lab));
        emit AdminApproved(BOB, address(this));
        lab.approveAdmin(BOB);
        lab.approveAdmin(BOB);
        assertEq(lab.getAdmins(), wallets(BOB));
        vm.prank(BOB);
        assertEq(mint(2), 1);
        vm.startPrank(BOB);
        vm.expectRevert(bytes(OWNER));
        lab.approveAdmin(CAROL);
        vm.expectRevert(bytes(OWNER));
        lab.revokeAdmin(BOB);
        vm.stopPrank();
        lab.revokeAdmin(BOB);
        assertFalse(lab.isAdmin(BOB));
        vm.prank(BOB);
        vm.expectRevert(bytes(ADMIN));
        lab.mintBaseNew(wallets(ALICE), one(1), new string[](0));
        assertEq(mint(1), 2);
    }

    function testOwnershipPreservesExplicitAdmins() public {
        lab.approveAdmin(CAROL);
        vm.expectRevert("Ownable: new owner is the zero address");
        lab.transferOwnership(address(0));
        lab.transferOwnership(ALICE);
        assertFalse(lab.isAdmin(address(this)));
        vm.prank(ALICE);
        lab.renounceOwnership();
        assertEq(lab.owner(), address(0));
        assertTrue(lab.isAdmin(CAROL));
        vm.prank(CAROL);
        mint(1);
    }

    function testMintAndBurnToZeroThenReissue() public {
        vm.expectEmit(address(lab));
        emit TransferSingle(address(this), address(0), ALICE, 1, 7);
        uint256 id = mint(7);
        vm.prank(ALICE);
        lab.burn(ALICE, one(id), one(7));
        assertEq(lab.totalSupply(id), 0);
        vm.expectEmit(address(lab));
        emit TransferSingle(address(this), address(0), BOB, id, 3);
        lab.mintBaseExisting(wallets(BOB), one(id), one(3));
        assertEq(lab.balanceOf(BOB, id), 3);
        assertEq(lab.totalSupply(id), 3);
    }

    function testFuzzMultipleRecipients(uint96 a, uint96 b) public {
        uint256[] memory ids = lab.mintBaseNew(recipients(), pair(a, b), new string[](0));
        assertEq(ids, one(1));
        lab.mintBaseExisting(recipients(), ids, one(2));
        lab.mintBaseExisting(recipients(), ids, pair(3, 5));
        assertEq(lab.balanceOfBatch(recipients(), pair(1, 1)), pair(uint256(a) + 5, uint256(b) + 7));
        assertEq(lab.totalSupply(1), uint256(a) + b + 12);
    }

    function testBatchMintTransferAndBurn() public {
        uint256[] memory ids = lab.mintBaseNew(wallets(ALICE), pair(3, 6), new string[](0));
        assertEq(ids, pair(1, 2));
        lab.mintBaseExisting(wallets(ALICE), ids, pair(2, 3));
        lab.mintBaseExisting(recipients(), ids, pair(1, 1));
        vm.prank(ALICE);
        lab.safeBatchTransferFrom(ALICE, BOB, ids, pair(2, 3), "");
        assertEq(lab.balanceOfBatch(recipients(), ids), pair(4, 4));
        vm.prank(BOB);
        lab.burn(BOB, ids, pair(2, 4));
        assertEq(lab.totalSupply(1), 4);
        assertEq(lab.totalSupply(2), 6);
    }

    function testOneQuantityAndOneURIForTwoRecipients() public {
        string[] memory uris = new string[](1);
        uris[0] = "ipfs://shared";
        assertEq(lab.mintBaseNew(recipients(), one(3), uris), one(1));
        assertEq(lab.uri(1), uris[0]);
        assertEq(lab.balanceOfBatch(recipients(), pair(1, 1)), pair(3, 3));
        assertEq(lab.totalSupply(1), 6);
    }

    function testBadMintShapesAndIds() public {
        vm.expectRevert("Invalid input");
        lab.mintBaseNew(recipients(), one(1), new string[](2));
        vm.expectRevert("Invalid input");
        lab.mintBaseNew(wallets(ALICE), pair(1, 2), new string[](1));
        vm.expectRevert("Invalid token");
        lab.mintBaseExisting(recipients(), one(1), one(1));
        vm.expectRevert("ERC1155: mint to the zero address");
        lab.mintBaseNew(wallets(address(0)), one(1), new string[](0));
        assertEq(mint(0), 1);
        assertEq(lab.totalSupply(1), 0);
        vm.expectRevert("Invalid input");
        lab.mintBaseExisting(recipients(), pair(1, 1), one(5));
    }

    function testFuzzOperatorApprovalAndRevocation(uint112 n, uint112 seed) public {
        uint256 amount = bound(seed, 0, n);
        mint(n);
        vm.prank(ALICE);
        lab.setApprovalForAll(BOB, true);
        assertTrue(lab.isApprovedForAll(ALICE, BOB));
        vm.prank(BOB);
        lab.safeTransferFrom(ALICE, CAROL, 1, amount, "");
        vm.prank(BOB);
        lab.burn(ALICE, one(1), one(n - amount));
        assertEq(lab.totalSupply(1), amount);
        assertEq(lab.balanceOf(CAROL, 1), amount);
        vm.prank(ALICE);
        lab.setApprovalForAll(BOB, false);
        vm.startPrank(BOB);
        vm.expectRevert("ERC1155: caller is not token owner nor approved");
        lab.safeTransferFrom(ALICE, BOB, 1, 0, "");
        vm.expectRevert("Caller is not owner nor approved");
        lab.burn(ALICE, one(1), one(0));
        vm.stopPrank();
    }

    function testBatchFailureRollsBackEarlierIds() public {
        lab.mintBaseNew(wallets(ALICE), pair(5, 3), new string[](0));
        vm.startPrank(ALICE);
        vm.expectRevert("ERC1155: insufficient balance for transfer");
        lab.safeBatchTransferFrom(ALICE, BOB, pair(1, 2), pair(5, 4), "");
        vm.expectRevert("ERC1155: burn amount exceeds balance");
        lab.burn(ALICE, pair(1, 1), pair(4, 2));
        vm.stopPrank();
        assertEq(lab.balanceOf(ALICE, 1), 5);
        assertEq(lab.balanceOf(BOB, 1), 0);
        assertEq(lab.totalSupply(1), 5);
    }

    function testMetadataPriority() public {
        mint(1);
        lab.setBaseTokenURI("base/");
        assertEq(lab.uri(1), "base/1");
        lab.setTokenURI(1, "file");
        lab.setTokenURIPrefix("ipfs://");
        assertEq(lab.uri(1), "ipfs://file");
        lab.setTokenURI(one(1), new string[](1));
        assertEq(lab.uri(1), "base/1");
        vm.expectRevert("Invalid token");
        lab.uri(2);
        vm.expectRevert("Invalid token");
        lab.uri(0);
        vm.expectRevert("No extension for token");
        lab.tokenExtension(1);
    }

    function testFuzzRoyaltyRounding(uint192 sale, uint16 seed) public {
        uint256 rate = bound(seed, 1, 9999);
        mint(1);
        lab.setRoyalties(wallets(ALICE), one(rate));
        (address payee, uint256 amount) = lab.royaltyInfo(1, sale);
        assertEq(payee, ALICE);
        assertEq(amount, uint256(sale) * rate / 10000);
        assertEq(lab.getFeeBps(1), one(rate));
        assertEq(lab.getFeeRecipients(1), wallets(ALICE));
    }

    function testSplitRoyaltiesAndLimit() public {
        mint(1);
        (address fallbackPayee, uint256 zero) = lab.royaltyInfo(1, 100);
        assertEq(fallbackPayee, address(lab));
        assertEq(zero, 0);
        lab.setRoyalties(1, recipients(), pair(100, 200));
        (address[] memory payees, uint256[] memory rates) = lab.getFees(1);
        assertEq(payees, recipients());
        assertEq(rates, pair(100, 200));
        vm.expectRevert("More than 1 royalty receiver");
        lab.royaltyInfo(1, 100);
        vm.expectRevert("Invalid total royalties");
        lab.setRoyalties(1, recipients(), pair(9999, 1));
        vm.expectRevert("Invalid input");
        lab.setRoyalties(recipients(), one(1));
    }
}
