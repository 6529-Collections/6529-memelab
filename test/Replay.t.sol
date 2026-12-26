// SPDX-License-Identifier: Apache-2.0
pragma solidity 0.8.37;

import { Vm } from "forge-std/Vm.sol";
import { Fixture } from "./Fixture.sol";

contract ReplayTest is Fixture {
    mapping(uint256 => mapping(address => uint256)) internal balance;
    mapping(uint256 => uint256) internal supply;

    function applyTransfer(address from, address to, uint256 id, uint256 amount) internal {
        if (from == address(0)) supply[id] += amount;
        else balance[id][from] -= amount;
        if (to == address(0)) supply[id] -= amount;
        else balance[id][to] += amount;
    }

    function testFuzzReplay(uint96 a, uint96 b) public {
        vm.recordLogs();
        uint256[] memory ids = lab.mintBaseNew(wallets(ALICE), pair(a, b), new string[](0));
        lab.mintBaseExisting(wallets(ALICE), one(1), one(3));
        vm.startPrank(ALICE);
        lab.safeTransferFrom(ALICE, BOB, 1, 3, "");
        lab.safeBatchTransferFrom(ALICE, BOB, ids, pair(a, b), "");
        vm.stopPrank();
        vm.prank(BOB);
        lab.burn(BOB, ids, pair(a / 2, b / 2));
        Vm.Log[] memory logs = vm.getRecordedLogs();
        assertEq(logs.length, 5);
        for (uint256 i; i < logs.length; ++i) {
            Vm.Log memory entry = logs[i];
            assertEq(entry.emitter, address(lab));
            address from = address(uint160(uint256(entry.topics[2])));
            address to = address(uint160(uint256(entry.topics[3])));
            if (
                entry.topics[0]
                    == keccak256("TransferSingle(address,address,address,uint256,uint256)")
            ) {
                (uint256 id, uint256 n) = abi.decode(entry.data, (uint256, uint256));
                applyTransfer(from, to, id, n);
            } else {
                assertEq(
                    entry.topics[0],
                    keccak256("TransferBatch(address,address,address,uint256[],uint256[])")
                );
                (uint256[] memory tokens, uint256[] memory values) =
                    abi.decode(entry.data, (uint256[], uint256[]));
                assertEq(tokens.length, values.length);
                for (uint256 j; j < tokens.length; ++j) {
                    applyTransfer(from, to, tokens[j], values[j]);
                }
            }
        }
        for (uint256 id = 1; id <= 2; ++id) {
            assertEq(balance[id][ALICE], lab.balanceOf(ALICE, id));
            assertEq(balance[id][BOB], lab.balanceOf(BOB, id));
            assertEq(supply[id], lab.totalSupply(id));
        }
    }
}
