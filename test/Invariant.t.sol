// SPDX-License-Identifier: Apache-2.0
pragma solidity 0.8.37;

import { Test } from "forge-std/Test.sol";
import { Fixture } from "./Fixture.sol";
import { IMemeLab } from "../src/IMemeLab.sol";
import { IClaim } from "./IClaim.sol";

contract LedgerHandler is Test {
    IMemeLab internal immutable lab;
    address[3] internal actors;
    uint256[3] public units;
    uint256 public issued;
    uint256 public destroyed;

    constructor(IMemeLab instance, address[3] memory holders) {
        lab = instance;
        actors = holders;
    }

    function issue(uint8 index, uint96 amount) external {
        uint256 i = index % 3;
        address[] memory to = new address[](1);
        to[0] = actors[i];
        lab.mintBaseExisting(to, one(1), one(amount));
        units[i] += amount;
        issued += amount;
    }

    function move(uint8 from, uint8 to, uint256 seed) external {
        uint256 i = from % 3;
        uint256 j = to % 3;
        uint256 n = bound(seed, 0, units[i]);
        vm.prank(actors[i]);
        lab.safeTransferFrom(actors[i], actors[j], 1, n, "");
        units[i] -= n;
        units[j] += n;
    }

    function destroy(uint8 index, uint256 seed) external {
        uint256 i = index % 3;
        uint256 n = bound(seed, 0, units[i]);
        vm.prank(actors[i]);
        lab.burn(actors[i], one(1), one(n));
        units[i] -= n;
        destroyed += n;
    }

    function one(uint256 n) internal pure returns (uint256[] memory a) {
        a = new uint256[](1);
        a[0] = n;
    }
}

contract LedgerInvariantTest is Fixture {
    LedgerHandler internal handler;
    address[3] internal holders = [ALICE, BOB, CAROL];

    function setUp() public override {
        super.setUp();
        mint(0);
        handler = new LedgerHandler(lab, holders);
        lab.approveAdmin(address(handler));
        targetContract(address(handler));
    }

    function invariant_balancesAndSupply() public view {
        uint256 sum;
        for (uint256 i; i < holders.length; ++i) {
            uint256 quantity = lab.balanceOf(holders[i], 1);
            assertEq(quantity, handler.units(i));
            sum += quantity;
        }
        assertEq(sum, lab.totalSupply(1));
        assertEq(sum + handler.destroyed(), handler.issued());
        assertEq(lab.implementation(), CORE);
    }
}

contract PaymentHandler is Test {
    IClaim internal immutable claim;
    address internal immutable creator;
    uint256 internal immutable fee;
    uint256 public paid;
    uint256 public gifts;
    uint256 public excess;

    constructor(IClaim deployed, address proxy) {
        claim = deployed;
        creator = proxy;
        fee = deployed.MINT_FEE();
    }

    function collect(uint16 extra) external {
        vm.prank(address(111));
        claim.mint{ value: 0.01 ether + fee + extra }(creator, 1, 0, new bytes32[](0), address(111));
        paid++;
        excess += extra;
    }

    function gift(uint16 quantity) external {
        address[] memory to = new address[](1);
        to[0] = address(111);
        uint256[] memory amounts = new uint256[](1);
        amounts[0] = quantity;
        claim.airdrop(creator, 1, to, amounts);
        gifts += quantity;
    }
}

contract PaymentInvariantTest is Fixture {
    PaymentHandler internal handler;
    IClaim internal claim;

    function setUp() public override {
        super.setUp();
        claim = IClaim(deploy("claim-26bb"));
        lab.registerExtension(address(claim), "");
        lab.approveAdmin(CAROL);
        IClaim.ClaimParameters memory params;
        params.storageProtocol = 1;
        params.cost = 0.01 ether;
        params.paymentReceiver = BOB;
        vm.prank(CAROL);
        claim.initializeClaim(address(lab), 1, params);
        handler = new PaymentHandler(claim, address(lab));
        vm.deal(address(111), 100 ether);
        lab.approveAdmin(address(handler));
        targetContract(address(handler));
    }

    function invariant_paymentsAndDistribution() public view {
        uint256 total = handler.paid() + handler.gifts();
        assertEq(lab.totalSupply(1), total);
        assertEq(lab.balanceOf(address(111), 1), total);
        assertEq(claim.getClaim(address(lab), 1).total, total);
        assertEq(BOB.balance, handler.paid() * 0.01 ether);
        assertEq(address(claim).balance, handler.paid() * claim.MINT_FEE() + handler.excess());
        assertEq(address(111).balance + BOB.balance + address(claim).balance, 100 ether);
    }
}
