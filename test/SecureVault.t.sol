
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/secure/SecureVault.sol";

contract SecureVaultTest is Test {
    SecureVault vault;
    address alice = address(1);

    function setUp() public {
        vault = new SecureVault();

        vm.deal(alice, 10 ether);

        vm.prank(alice);
        vault.deposit{value: 5 ether}();
    }

    function testNormalWithdrawalWorks() public {
        assertEq(vault.balances(alice), 5 ether);

        vm.prank(alice);
        vault.withdraw();

        assertEq(vault.balances(alice), 0);
        assertEq(alice.balance, 10 ether);
    }
}
