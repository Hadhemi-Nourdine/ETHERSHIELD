// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/secure/SecureDoS.sol";
import "../src/vulnerable/DoSAttacker.sol";

contract SecureDoSTest is Test {
    SecureDoS throne;
    DoSAttacker attacker;

    address alice = address(1);
    address bob = address(2);

    function setUp() public {
        throne = new SecureDoS();

        attacker = new DoSAttacker();
        vm.deal(alice, 10 ether);
        vm.deal(bob, 10 ether);
    }

    function testAttackerCannotBlockNewKing() public {
        attacker.attack{value: 1 ether}(address(throne));

        vm.prank(bob);
        throne.claimThrone{value: 2 ether}();

        assertEq(throne.king(), bob);
    }

    function testPreviousKingCanWithdraw() public {
        vm.prank(alice);

        throne.claimThrone{value: 1 ether}();

        vm.prank(bob);
        throne.claimThrone{value: 2 ether}();

        vm.prank(alice);
        throne.withdraw();

        assertEq(alice.balance, 10 ether);
        assertEq(throne.pendingReturns(alice), 0);
    }

    function testCannotWithdrawWithoutRefund() public {
        vm.prank(alice);
        vm.expectRevert("Nothing to withdraw");
        throne.withdraw();

    }

    function testLowBidRejected() public {
        vm.prank(alice);
        throne.claimThrone{value: 1 ether}();

        vm.prank(bob);
        vm.expectRevert("Bid too low");
        throne.claimThrone{value: 1 ether}();
    }
}