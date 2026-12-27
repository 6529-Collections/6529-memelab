// SPDX-License-Identifier: Apache-2.0
pragma solidity 0.8.37;

import { Fixture } from "./Fixture.sol";

interface IBurn {
    struct Item {
        uint8 validationType;
        address token;
        uint8 tokenSpec;
        uint8 burnSpec;
        uint72 amount;
        uint256 minId;
        uint256 maxId;
        bytes32 root;
    }

    struct Group {
        uint256 required;
        Item[] items;
    }

    struct Params {
        address receiver;
        uint8 protocol;
        uint16 redeemAmount;
        uint32 supply;
        uint48 start;
        uint48 end;
        uint160 cost;
        string location;
        Group[] groups;
    }

    struct Token {
        uint48 group;
        uint48 item;
        address token;
        uint256 id;
        bytes32[] proof;
    }
    function initializeBurnRedeem(address creator, uint256 instance, Params calldata params)
        external;
    function burnRedeem(address creator, uint256 instance, uint32 count, Token[] calldata tokens)
        external
        payable;
    function BURN_FEE() external view returns (uint256);
}

contract BurnTest is Fixture {
    IBurn internal redemption;
    uint256 internal price;

    function version() internal pure virtual returns (string memory) {
        return "burn-fc29";
    }

    function legacy() internal pure returns (bool) {
        return keccak256(bytes(version())) != keccak256("burn-fc29");
    }

    function setUp() public override {
        super.setUp();
        vm.etch(0x70b4070953cDf0cf33D69322495df78A83B734E9, codeAt("library-70b4/runtime"));
        vm.etch(0xF56dfC2F506f3fBE85d33FD70653d7bAC0907d56, codeAt("library-f56d/runtime"));
        redemption = IBurn(deploy(version()));
        lab.registerExtension(address(redemption), "");
        lab.approveAdmin(CAROL);
        mint(10);
        IBurn.Params memory params;
        params.receiver = BOB;
        params.protocol = 3;
        params.location = "edition";
        params.cost = 0.01 ether;
        params.redeemAmount = 3;
        params.supply = 6;
        params.groups = new IBurn.Group[](1);
        params.groups[0].required = 1;
        params.groups[0].items = new IBurn.Item[](1);
        // Range validation, ERC-1155 tokens and Manifold's batch burn.
        params.groups[0].items[0] = IBurn.Item(2, address(lab), 2, 1, 2, 1, 1, 0);
        vm.prank(CAROL);
        redemption.initializeBurnRedeem(address(lab), 7, params);
        price = redemption.BURN_FEE() + params.cost;
        vm.deal(ALICE, 1 ether);
        vm.prank(ALICE);
        lab.setApprovalForAll(address(redemption), true);
    }

    function redeem(uint32 n, uint256 amount) internal {
        IBurn.Token[] memory tokens = new IBurn.Token[](1);
        tokens[0] = IBurn.Token(0, 0, address(lab), 1, new bytes32[](0));
        vm.prank(ALICE);
        redemption.burnRedeem{ value: amount }(address(lab), 7, n, tokens);
    }

    function testBurnRedeemLimitedFillAndRefund() public {
        assertEq(lab.tokenExtension(2), address(redemption));
        assertEq(lab.uri(2), "ipfs://edition");
        redeem(3, 3 * price);
        assertEq(lab.balanceOf(ALICE, 1), 6);
        assertEq(lab.totalSupply(1), 6);
        assertEq(lab.balanceOf(ALICE, 2), 6);
        assertEq(lab.totalSupply(2), 6);
        assertEq(BOB.balance, 0.02 ether);
        assertEq(ALICE.balance, 1 ether - 2 * price);
        assertEq(address(redemption).balance, 2 * redemption.BURN_FEE());
        if (legacy()) vm.expectRevert("No tokens available");
        else vm.expectRevert(bytes4(keccak256("InvalidRedeemAmount()")));
        redeem(1, price);
    }

    function testRedemptionRequiresPaymentAndApproval() public {
        if (legacy()) vm.expectRevert("Invalid amount");
        else vm.expectRevert(bytes4(keccak256("InvalidPaymentAmount()")));
        redeem(1, price - 1);
        vm.prank(ALICE);
        lab.setApprovalForAll(address(redemption), false);
        vm.expectRevert("Caller is not owner nor approved");
        redeem(1, price);
        assertEq(BOB.balance, 0);
        assertEq(lab.totalSupply(1), 10);
        assertEq(lab.totalSupply(2), 0);
    }
}

contract BurnFa1bTest is BurnTest {
    function version() internal pure override returns (string memory) {
        return "burn-fa1b";
    }
}

contract BurnDe65Test is BurnTest {
    function version() internal pure override returns (string memory) {
        return "burn-de65";
    }
}
