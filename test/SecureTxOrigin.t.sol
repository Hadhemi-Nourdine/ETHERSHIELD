// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/secure/SecureTxOrigin.sol";
import "../src/secure/SecureTxOriginAttacker.sol";

contract SecureTxOriginTest is Test {
    SecureTxOrigin target;
    SecureTxOriginAttacker attacker;

    address alice = address(1);
    address bob = address(2);

    function setUp() public {
        vm.prank(alice);
        target = new SecureTxOrigin();

        vm.prank(bob);
        attacker = new SecureTxOriginAttacker(address(target));
    }

    function testAliceIsOwner() public {
        assertEq(target.owner(), alice);
    }

    function testOwnerCanChangeSecret() public {
        vm.prank(alice);

        target.changeSecret(100);

        assertEq(target.secretValue(), 100);
    }

    function testUnauthorizedDirectCallBlocked() public {
        vm.prank(bob);

        vm.expectRevert("Not owner");
        target.changeSecret(200);
    }

    function testIntermediaryAttackBlocked() public {
        vm.prank(alice);

        vm.expectRevert("Not owner");
        attacker.attack(999);

        assertEq(target.secretValue(), 0);
    }
}
