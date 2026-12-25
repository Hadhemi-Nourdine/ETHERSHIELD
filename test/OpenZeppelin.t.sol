// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/secure/SecureVaultOZ.sol";
import "../src/secure/SecureRoles.sol";
import "../src/vulnerable/ReentrantAttacker.sol";

contract OpenZeppelinTest is Test {
    address bob = address(2);

    function testGuardedVaultBlocksReentrancy() public {
        SecureVaultOZ vault = new SecureVaultOZ();
        ReentrantAttacker attacker = new ReentrantAttacker(address(vault));
        vm.deal(address(this), 6 ether);
        vault.deposit{value: 5 ether}();

        vm.expectRevert("Echec du transfert");
        attacker.attack{value: 1 ether}();

        assertEq(address(vault).balance, 5 ether);
    }

    function testOnlyOperatorCanChangeValue() public {
        SecureRoles roles = new SecureRoles();

        vm.prank(bob);
        vm.expectRevert();
        roles.changeCriticalValue(1);

        roles.grantRole(roles.OPERATOR_ROLE(), bob);
        vm.prank(bob);
        roles.changeCriticalValue(42);

        assertEq(roles.criticalValue(), 42);
    }

    function testStrangerCannotGrantRole() public {
        SecureRoles roles = new SecureRoles();
        bytes32 role = roles.OPERATOR_ROLE();

        vm.prank(bob);
        vm.expectRevert();
        roles.grantRole(role, bob);
    }
}
