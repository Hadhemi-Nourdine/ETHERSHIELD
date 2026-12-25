// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/vulnerable/FrontRunningVulnerable.sol";

contract FrontRunningAttackTest is Test {
    // Simulation : Mallory a lu l'offre d'Alice et fait passer sa transaction avant.
    function testMalloryFrontRunsAlice() public {
        FrontRunningVulnerable auction = new FrontRunningVulnerable();
        address alice = address(1);
        address mallory = address(3);
        vm.deal(alice, 1 ether);
        vm.deal(mallory, 2 ether);

        vm.prank(mallory);
        auction.bid{value: 1 ether + 1}();

        vm.prank(alice);
        vm.expectRevert("Bid too low");
        auction.bid{value: 1 ether}();

        assertEq(auction.highestBidder(), mallory);
    }
}
