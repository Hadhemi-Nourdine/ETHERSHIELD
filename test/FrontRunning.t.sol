
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/vulnerable/FrontRunningVulnerable.sol";

contract FrontRunningTest is Test {
    FrontRunningVulnerable auction;

    address alice = address(1);
    address bob = address(2);

    function setUp() public {
        auction = new FrontRunningVulnerable();

        vm.deal(alice, 2 ether);
        vm.deal(bob, 3 ether);
    }

    function testBobOutbidsAlice() public {
        // Alice propose 1 ETH
        vm.prank(alice);
        auction.bid{value: 1 ether}();

        assertEq(auction.highestBidder(), alice);
        assertEq(auction.highestBid(), 1 ether);

        // Bob propose ensuite 2 ETH
        vm.prank(bob);
        auction.bid{value: 2 ether}();

        assertEq(auction.highestBidder(), bob);
        assertEq(auction.highestBid(), 2 ether);
    }
}
