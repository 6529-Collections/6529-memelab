// SPDX-License-Identifier: Apache-2.0
pragma solidity 0.8.37;

import { Fixture } from "./Fixture.sol";
import { IClaim } from "./IClaim.sol";

contract ClaimTest is Fixture {
    IClaim internal claim;
    address internal creator;
    uint256 internal constant PRICE = 0.01 ether;
    uint256 internal payment;

    function setUp() public override {
        super.setUp();
        creator = address(lab);
        claim = IClaim(deploy("claim-26bb"));
        lab.registerExtension(address(claim), "");
        lab.approveAdmin(CAROL);
        payment = PRICE + claim.MINT_FEE();
        vm.deal(ALICE, 10 ether);
        vm.warp(100);
    }

    function open() internal {
        IClaim.ClaimParameters memory params;
        params.totalMax = 3;
        params.walletMax = 2;
        params.startDate = 100;
        params.endDate = 200;
        params.storageProtocol = 3;
        params.location = "art";
        params.cost = PRICE;
        params.paymentReceiver = BOB;
        vm.prank(CAROL);
        claim.initializeClaim(creator, 42, params);
    }

    function buy(uint256 amount) internal {
        vm.prank(ALICE);
        claim.mint{ value: amount }(creator, 42, 0, new bytes32[](0), ALICE);
    }

    function testRegistrationAndMetadata() public {
        open();
        assertEq(lab.totalSupply(1), 0);
        assertEq(lab.tokenExtension(1), address(claim));
        assertEq(claim.getClaim(creator, 42).tokenId, 1);
        assertEq(lab.uri(1), "ipfs://art");
        vm.prank(CAROL);
        claim.updateTokenURIParams(creator, 42, 2, "other");
        assertEq(lab.uri(1), "https://arweave.net/other");
        vm.prank(ALICE);
        vm.expectRevert("Wallet is not an administrator for contract");
        claim.airdrop(creator, 42, wallets(ALICE), one(2));
    }

    function testPaidMintAndWalletLimit() public {
        open();
        buy(payment);
        buy(payment);
        vm.expectRevert(bytes4(keccak256("TooManyRequested()")));
        buy(payment);
        assertEq(claim.getTotalMints(ALICE, creator, 42), 2);
        assertEq(lab.balanceOf(ALICE, 1), 2);
        assertEq(lab.totalSupply(1), 2);
        assertEq(BOB.balance, PRICE * 2);
        assertEq(address(claim).balance, claim.MINT_FEE() * 2);
    }

    function testUnderpaymentRollsBackCounts() public {
        open();
        vm.expectRevert("Invalid amount");
        buy(payment - 1);
        assertEq(claim.getClaim(creator, 42).total, 0);
        assertEq(claim.getTotalMints(ALICE, creator, 42), 0);
        assertEq(lab.totalSupply(1), 0);
        assertEq(BOB.balance, 0);
    }

    function testWindowIncludesBothEndpoints() public {
        open();
        vm.warp(99);
        vm.expectRevert(bytes4(keccak256("ClaimInactive()")));
        buy(payment);
        vm.warp(100);
        buy(payment);
        vm.warp(200);
        buy(payment);
        vm.warp(201);
        vm.expectRevert(bytes4(keccak256("ClaimInactive()")));
        buy(payment);
        assertEq(lab.totalSupply(1), 2);
    }

    function testBatchAndAdminAirdrop() public {
        open();
        vm.prank(ALICE);
        claim.mintBatch{ value: payment * 2 }(
            creator, 42, 2, new uint32[](0), new bytes32[][](0), ALICE
        );
        assertEq(BOB.balance, 2 * PRICE);
        claim.airdrop(creator, 42, recipients(), pair(2, 3));
        IClaim.Claim memory state = claim.getClaim(creator, 42);
        assertEq(state.totalMax, 7);
        assertEq(state.total, 7);
        assertEq(lab.totalSupply(1), 7);
        assertEq(lab.balanceOf(BOB, 1), 3);
        vm.expectRevert("Maximum tokens already minted for this claim");
        buy(payment);
    }

    function testAllowlistIndexAndProof() public {
        IClaim.ClaimParameters memory params;
        params.storageProtocol = 1;
        params.merkleRoot = keccak256(abi.encodePacked(ALICE, uint32(256)));
        vm.prank(CAROL);
        claim.initializeClaim(creator, 42, params);
        vm.startPrank(ALICE);
        vm.expectRevert("Could not verify merkle proof");
        claim.mint{ value: payment }(creator, 42, 255, new bytes32[](0), ALICE);
        claim.mint{ value: payment }(creator, 42, 256, new bytes32[](0), ALICE);
        vm.expectRevert("Already minted");
        claim.mint{ value: payment }(creator, 42, 256, new bytes32[](0), ALICE);
        vm.stopPrank();
        assertEq(claim.getClaim(creator, 42).total, 1);
        assertEq(lab.totalSupply(1), 1);
    }
}
