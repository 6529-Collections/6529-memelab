// SPDX-License-Identifier: Apache-2.0
pragma solidity 0.8.37;

import { Test } from "forge-std/Test.sol";
import { IMemeLab } from "../src/IMemeLab.sol";

contract MainnetTest is Test {
    function testPinnedMainnet() public view {
        assertEq(block.chainid, 1);
        assertEq(block.number, 26710761);
        string memory m = vm.readFile("mainnet/manifest.json");
        string[] memory names = vm.parseJsonKeys(m, ".contracts");
        assertEq(names.length, 11);
        IMemeLab lab = IMemeLab(vm.parseJsonAddress(m, ".contracts.proxy.address"));
        assertEq(lab.implementation(), vm.parseJsonAddress(m, ".contracts.core.address"));
        assertEq(lab.name(), "Meme Lab");
        assertEq(lab.symbol(), "MemeLab");
        assertEq(lab.VERSION(), 2);
        assertEq(lab.owner(), 0x4B76837F8D8Ad0A28590d06E53dCD44b6B7D4554);
        assertEq(lab.getApproveTransfer(), address(0));
        address[] memory registered = lab.getExtensions();
        assertEq(registered.length, 7);
        uint256 matched;
        assertEq(block.timestamp, vm.parseJsonUint(m, ".timestamp"));
        for (uint256 i; i < names.length; ++i) {
            string memory key = string.concat(".contracts.", names[i]);
            address account = vm.parseJsonAddress(m, string.concat(key, ".address"));
            assertEq(account.codehash, vm.parseJsonBytes32(m, string.concat(key, ".runtimeHash")));
            if (bytes6(bytes(names[i])) == "claim-" || bytes5(bytes(names[i])) == "burn-") {
                bool found;
                for (uint256 j; j < registered.length; ++j) {
                    if (account == registered[j]) found = true;
                }
                assertTrue(found);
                ++matched;
            }
        }
        assertEq(matched, 7);
    }
}
