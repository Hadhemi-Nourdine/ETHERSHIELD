
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/vulnerable/VulnerableVault.sol";

contract ReentrancyTest is Test {

    VulnerableVault vault;

    address alice = address(1);

    function setUp() public {
        vault = new VulnerableVault();

        vm.deal(alice, 10 ether);

        vm.prank(alice);
        vault.deposit{value: 5 ether}();
    }

    function testNormalDepositAndWithdraw() public {

        assertEq(vault.balances(alice), 5 ether);

        vm.prank(alice);
        vault.withdraw();

        assertEq(vault.balances(alice), 0);
    }
}
