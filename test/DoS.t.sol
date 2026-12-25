// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/vulnerable/DoSVulnerable.sol";
import "../src/vulnerable/DoSAttacker.sol";

contract DoSTest is Test {
    DoSVulnerable throne;
    DoSAttacker attacker;

    address alice = address(1);
    address bob = address(2);

    function setUp() public {
        throne = new DoSVulnerable();

        attacker = new DoSAttacker();
        vm.deal(alice, 10 ether);
        vm.deal(bob, 10 ether);
    }

    function testPreviousKingIsRefunded() public {
        vm.prank(alice);
        throne.claimThrone{value: 1 ether}();

        vm.prank(bob);
        throne.claimThrone{value: 2 ether}();

        assertEq(throne.king(), bob);
        assertEq(alice.balance, 10 ether);
    }


    function testAttackerBlocksNewKing() public {
        attacker.attack{value: 1 ether}(address(throne));

        vm.prank(bob);
        vm.expectRevert("Refund failed");
        throne.claimThrone{value: 2 ether}();

        assertEq(throne.king(), address(attacker));
    }
}