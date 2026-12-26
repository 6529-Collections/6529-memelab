// SPDX-License-Identifier: Apache-2.0
pragma solidity 0.8.37;

import { Test } from "forge-std/Test.sol";
import { IMulticall3 } from "forge-std/interfaces/IMulticall3.sol";
import { IMemeLab } from "../src/IMemeLab.sol";

contract MainnetTest is Test {
    function testEditionRecord() public {
        string memory m = vm.readFile("mainnet/manifest.json");
        assertEq(block.chainid, vm.parseJsonUint(m, ".chainId"));
        assertEq(block.number, vm.parseJsonUint(m, ".block"));
        IMemeLab lab = IMemeLab(vm.parseJsonAddress(m, ".contracts.proxy.address"));
        string[] memory lines = vm.split(vm.trim(vm.readFile("docs/editions.csv")), "\n");
        assertEq(
            vm.trim(lines[0]),
            "id,title,artists,first_mint,last_mint,minted,burned,outstanding,origin,first_transaction,uri,last_transaction",
            "unexpected edition columns"
        );
        // See the _tokenCount entry in mainnet/core/storage.json.
        assertEq(lines.length - 1, uint256(vm.load(address(lab), bytes32(uint256(204)))));
        IMulticall3.Result[] memory results = readEditions(lab, lines.length - 1, m);
        for (uint256 id = 1; id < lines.length; ++id) {
            // Only titles and artist credits can contain commas in this archive.
            string[] memory fields = vm.split(lines[id], ",");
            uint256 n = fields.length;
            assertEq(vm.parseUint(fields[0]), id);
            uint256 i = (id - 1) * 3;
            assertTrue(results[i].success && results[i + 1].success, lines[id]);
            assertEq(
                abi.decode(results[i].returnData, (uint256)), vm.parseUint(fields[n - 5]), lines[id]
            );
            assertEq(abi.decode(results[i + 1].returnData, (string)), fields[n - 2], lines[id]);
            IMulticall3.Result memory origin = results[i + 2];
            if (keccak256(bytes(fields[n - 4])) == keccak256("base")) {
                assertFalse(origin.success, lines[id]);
                assertEq(
                    origin.returnData,
                    abi.encodeWithSignature("Error(string)", "No extension for token")
                );
            } else {
                assertTrue(origin.success, lines[id]);
                address extension =
                    vm.parseJsonAddress(m, string.concat(".contracts.", fields[n - 4], ".address"));
                assertEq(abi.decode(origin.returnData, (address)), extension, lines[id]);
            }
        }
    }

    // One read at the manifest block avoids fetching each storage slot over the network.
    function readEditions(IMemeLab lab, uint256 count, string memory manifest)
        internal
        returns (IMulticall3.Result[] memory results)
    {
        IMulticall3.Call[] memory calls = new IMulticall3.Call[](3 * count + 1);
        // Bind the manifest hash used for eth_call to the fork height.
        calls[3 * count] = IMulticall3.Call(
            0xcA11bde05977b3631167028862bE2a173976CA11,
            abi.encodeCall(IMulticall3.getBlockNumber, ())
        );
        for (uint256 id = 1; id <= count; ++id) {
            uint256 i = 3 * (id - 1);
            calls[i] = IMulticall3.Call(address(lab), abi.encodeCall(lab.totalSupply, (id)));
            calls[i + 1] = IMulticall3.Call(address(lab), abi.encodeCall(lab.uri, (id)));
            calls[i + 2] = IMulticall3.Call(address(lab), abi.encodeCall(lab.tokenExtension, (id)));
        }
        bytes memory data = abi.encodeCall(IMulticall3.tryAggregate, (false, calls));
        string memory params = string.concat(
            '[{"to":"0xca11bde05977b3631167028862be2a173976ca11","data":"',
            vm.toString(data),
            '"},{"blockHash":"',
            vm.parseJsonString(manifest, ".blockHash"),
            '","requireCanonical":true}]'
        );
        results = abi.decode(vm.rpc("eth_call", params), (IMulticall3.Result[]));
        assertEq(results.length, calls.length);
        assertTrue(results[3 * count].success);
        assertEq(abi.decode(results[3 * count].returnData, (uint256)), block.number);
    }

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
