// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/vulnerable/TxOriginVulnerable.sol";
import "../src/vulnerable/TxOriginAttacker.sol";

contract TxOriginTest is Test {
    TxOriginVulnerable target;
    TxOriginAttacker attacker;

    address alice = address(1);
    address bob = address(2);

    function setUp() public {
        vm.prank(alice);
        target = new TxOriginVulnerable();

        vm.prank(bob);
        attacker = new TxOriginAttacker(address(target));
    }

    function testAliceIsOwner() public {
        assertEq(target.owner(), alice);
    }

    function testUnauthorizedDirectCallBlocked() public {
        vm.prank(bob);

        vm.expectRevert("Not owner");
        target.changeSecret(100);
    }

    function testIntermediaryCanExploitTxOrigin() public {
        vm.prank(alice, alice);
        attacker.attack(999);

        assertEq(target.secretValue(), 999);
    }
}
