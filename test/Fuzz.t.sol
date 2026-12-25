// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/secure/SecureVault.sol";
import "../src/secure/SecureAccessControl.sol";
import "../src/secure/SecureTxOrigin.sol";
import "../src/secure/SecureDoS.sol";

contract FuzzTest is Test {
    address alice = address(0xA11CE);
    address bob = address(0xB0B);

    function testFuzzDepositWithdraw(uint96 amount) public {
        vm.assume(amount > 0);
        SecureVault vault = new SecureVault();
        vm.deal(alice, amount);

        vm.startPrank(alice);
        vault.deposit{value: amount}();
        vault.withdraw();
        vm.stopPrank();

        assertEq(alice.balance, amount);
        assertEq(address(vault).balance, 0);
    }

    function testFuzzStrangerCannotAdmin(address stranger, uint256 value) public {
        SecureAccessControl target = new SecureAccessControl();
        vm.assume(stranger != address(this));

        vm.prank(stranger);
        vm.expectRevert("Not authorized");
        target.changeCriticalValue(value);
    }

    function testFuzzStrangerCannotChangeSecret(address stranger, uint256 value) public {
        SecureTxOrigin target = new SecureTxOrigin();
        vm.assume(stranger != address(this));

        vm.prank(stranger, address(this));
        vm.expectRevert("Not owner");
        target.changeSecret(value);
    }

    function testFuzzPreviousKingIsCredited(uint96 first, uint96 extra) public {
        vm.assume(first > 0 && extra > 0);
        uint256 second = uint256(first) + extra;
        SecureDoS throne = new SecureDoS();
        vm.deal(alice, first);
        vm.deal(bob, second);

        vm.prank(alice);
        throne.claimThrone{value: first}();
        vm.prank(bob);
        throne.claimThrone{value: second}();

        assertEq(throne.pendingReturns(alice), first);
    }
}
