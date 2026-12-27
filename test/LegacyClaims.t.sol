// SPDX-License-Identifier: Apache-2.0
pragma solidity 0.8.37;

import { Fixture } from "./Fixture.sol";
import { IClaim } from "./IClaim.sol";

interface IFirstClaim {
    struct Parameters {
        uint32 totalMax;
        uint32 walletMax;
        uint48 start;
        uint48 end;
        uint8 protocol;
        bytes32 root;
        string location;
        uint256 cost;
        address receiver;
    }
    function initializeClaim(address creator, uint256 index, Parameters calldata params) external;
}

interface IFeeClaim {
    struct Parameters {
        uint32 totalMax;
        uint32 walletMax;
        uint48 start;
        uint48 end;
        uint8 protocol;
        bytes32 root;
        string location;
        uint256 cost;
        address receiver;
        address currency;
    }
    function initializeClaim(address creator, uint256 index, Parameters calldata params) external;
}

contract LegacyClaimsTest is Fixture {
    uint256 constant PRICE = 0.01 ether;

    function testFirstClaimForwardsFullPrice() public {
        checkSale("claim-44e9", true);
    }

    function testE7d3ClaimKeepsFee() public {
        checkSale("claim-e7d3", false);
    }

    function testDb8dClaimKeepsFee() public {
        checkSale("claim-db8d", false);
    }

    function checkSale(string memory version, bool first) internal {
        IClaim claim = IClaim(deploy(version));
        address creator = address(lab);
        lab.registerExtension(address(claim), "");
        lab.approveAdmin(CAROL);
        vm.warp(100);
        vm.deal(ALICE, 1 ether);
        uint256 fee = first ? 0 : claim.MINT_FEE();
        assertEq(fee, first ? 0 : 0.0005 ether);
        vm.prank(CAROL);
        if (first) {
            IFirstClaim(address(claim))
                .initializeClaim(
                    creator, 42, IFirstClaim.Parameters(3, 1, 100, 200, 3, 0, "art", PRICE, BOB)
                );
        } else {
            IFeeClaim(address(claim))
                .initializeClaim(
                    creator,
                    42,
                    IFeeClaim.Parameters(3, 1, 100, 200, 3, 0, "art", PRICE, BOB, address(0))
                );
        }
        // The earliest release allocates an ID only on the first mint.
        if (first) {
            vm.expectRevert("No extension for token");
            lab.tokenExtension(1);
        } else {
            assertEq(lab.tokenExtension(1), address(claim));
        }
        uint256 price = PRICE + fee;
        vm.startPrank(ALICE);
        if (first) {
            vm.expectRevert("Transaction before start date");
            claim.mint{ value: price }(creator, 42, 0, new bytes32[](0), ALICE);
        }
        vm.warp(101);
        if (first) vm.expectRevert("Must pay more.");
        else vm.expectRevert("Invalid amount");
        claim.mint{ value: price - 1 }(creator, 42, 0, new bytes32[](0), ALICE);
        assertEq(lab.totalSupply(1), 0);
        assertEq(claim.getTotalMints(ALICE, creator, 42), 0);
        claim.mint{ value: price }(creator, 42, 0, new bytes32[](0), ALICE);
        vm.expectRevert("Maximum tokens already minted for this wallet");
        claim.mint{ value: price }(creator, 42, 0, new bytes32[](0), ALICE);
        vm.stopPrank();
        assertEq(lab.tokenExtension(1), address(claim));
        assertEq(lab.uri(1), "ipfs://art");
        assertEq(claim.getTotalMints(ALICE, creator, 42), 1);
        assertEq(lab.balanceOf(ALICE, 1), 1);
        assertEq(lab.totalSupply(1), 1);
        assertEq(BOB.balance, PRICE);
        assertEq(address(claim).balance, fee);
        assertEq(ALICE.balance, 1 ether - price);
    }
}
