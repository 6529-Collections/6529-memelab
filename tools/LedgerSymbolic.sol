// SPDX-License-Identifier: Apache-2.0
pragma solidity 0.8.37;

import { IMemeLab } from "./IMemeLab.sol";
import { Archive } from "./Archive.sol";

interface Vm {
    function etch(address target, bytes memory code) external;
    function prank(address caller) external;
}

contract LedgerSymbolic {
    Vm constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));
    address constant ALICE = address(0xA11CE);
    address constant BOB = address(0xB0B);
    IMemeLab lab;

    function setUp() public {
        vm.etch(0x6bf5ed59dE0E19999d264746843FF931c0133090, Archive.core());
        bytes memory code = Archive.proxy();
        address proxy;
        assembly {
            proxy := create(0, add(code, 32), mload(code))
        }
        require(proxy != address(0));
        lab = IMemeLab(proxy);
    }

    function one(uint256 n) internal pure returns (uint256[] memory a) {
        a = new uint256[](1);
        a[0] = n;
    }

    function issue(uint256 n) internal {
        address[] memory recipients = new address[](1);
        recipients[0] = ALICE;
        (bool ok,) = address(lab)
            .call(abi.encodeCall(lab.mintBaseNew, (recipients, one(n), new string[](0))));
        assert(ok);
        observe(n, 0, n);
    }

    function read(bytes memory data) internal view returns (uint256) {
        (bool ok, bytes memory result) = address(lab).staticcall(data);
        assert(ok && result.length == 32);
        return abi.decode(result, (uint256));
    }

    function observe(uint256 a, uint256 b, uint256 total) internal view {
        assert(read(abi.encodeCall(lab.totalSupply, (1))) == total);
        assert(read(abi.encodeCall(lab.balanceOf, (ALICE, 1))) == a);
        assert(read(abi.encodeCall(lab.balanceOf, (BOB, 1))) == b);
    }

    function check_burn(uint96 n, uint96 units) public {
        issue(n);
        vm.prank(ALICE);
        (bool ok,) = address(lab).call(abi.encodeCall(lab.burn, (ALICE, one(1), one(units))));
        assert(ok == (units <= n));
        uint256 remaining = ok ? n - units : n;
        observe(remaining, 0, remaining);
    }

    function check_transfer(uint96 n, uint96 units) public {
        issue(n);
        vm.prank(ALICE);
        (bool ok,) =
            address(lab).call(abi.encodeCall(lab.safeTransferFrom, (ALICE, BOB, 1, units, "")));
        assert(ok == (units <= n));
        observe(ok ? n - units : n, ok ? units : 0, n);
    }
}
