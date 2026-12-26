// SPDX-License-Identifier: Apache-2.0
pragma solidity 0.8.37;

import { Test } from "forge-std/Test.sol";
import { IMemeLab } from "../src/IMemeLab.sol";

abstract contract Fixture is Test {
    IMemeLab internal lab;
    address internal constant CORE = 0x6bf5ed59dE0E19999d264746843FF931c0133090;
    address internal constant ALICE = address(0xA11CE);
    address internal constant BOB = address(0xB0B);
    address internal constant CAROL = address(0xCA401);
    string internal constant ADMIN = "AdminControl: Must be owner or admin";
    string internal constant OWNER = "Ownable: caller is not the owner";

    function codeAt(string memory path) internal view returns (bytes memory) {
        return vm.parseBytes(vm.trim(vm.readFile(string.concat("mainnet/", path, ".hex"))));
    }

    function deploy(string memory name) internal returns (address deployed) {
        bytes memory init = codeAt(string.concat(name, "/creation"));
        assembly { deployed := create(0, add(init, 32), mload(init)) }
        assertTrue(deployed != address(0));
        assertEq(deployed.code, codeAt(string.concat(name, "/runtime")));
    }

    function setUp() public virtual {
        vm.etch(CORE, codeAt("core/runtime"));
        lab = IMemeLab(deploy("proxy"));
    }

    function wallets(address a) internal pure returns (address[] memory values) {
        values = new address[](1);
        values[0] = a;
    }

    function one(uint256 a) internal pure returns (uint256[] memory values) {
        values = new uint256[](1);
        values[0] = a;
    }

    function pair(uint256 a, uint256 b) internal pure returns (uint256[] memory values) {
        values = new uint256[](2);
        values[0] = a;
        values[1] = b;
    }

    function recipients() internal pure returns (address[] memory values) {
        values = new address[](2);
        values[0] = ALICE;
        values[1] = BOB;
    }

    function mint(uint256 n) internal returns (uint256) {
        return lab.mintBaseNew(wallets(ALICE), one(n), new string[](0))[0];
    }
}
