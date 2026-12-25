
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/secure/CommitRevealAuction.sol";

contract CommitRevealAuctionTest is Test {
    CommitRevealAuction auction;

    address alice = address(1);
    address bob = address(2);

    function setUp() public {
        auction = new CommitRevealAuction(1 days, 1 days);
    }

    function makeCommitment(
        address bidder,
        uint256 amount,
        string memory secret
    ) internal view returns (bytes32) {
        return keccak256(
            abi.encode(
                address(auction),
                block.chainid,
                bidder,
                amount,
                secret
            )
        );
    }

    function testAliceCanCommitAndReveal() public {
        bytes32 commitment = makeCommitment(
            alice,
            1 ether,
            "alice-secret"
        );

        vm.prank(alice);
        auction.commitBid(commitment);

        vm.warp(auction.commitEnd());

        vm.prank(alice);
        auction.revealBid(1 ether, "alice-secret");

        assertEq(auction.highestBidder(), alice);
        assertEq(auction.highestBid(), 1 ether);
        assertTrue(auction.revealed(alice));
    }

    function testWrongSecretIsRejected() public {
        bytes32 commitment = makeCommitment(
            alice,
            1 ether,
            "correct-secret"
        );

        vm.prank(alice);
        auction.commitBid(commitment);

        vm.warp(auction.commitEnd());

        vm.prank(alice);
        vm.expectRevert("Invalid commitment");
        auction.revealBid(1 ether, "wrong-secret");
    }

    function testCannotRevealTwice() public {
        bytes32 commitment = makeCommitment(
            alice,
            1 ether,
            "alice-secret"
        );

        vm.prank(alice);
        auction.commitBid(commitment);

        vm.warp(auction.commitEnd());

        vm.prank(alice);
        auction.revealBid(1 ether, "alice-secret");

        vm.prank(alice);
        vm.expectRevert("Already revealed");
        auction.revealBid(1 ether, "alice-secret");
    }

    function testHigherRevealedBidWins() public {
        bytes32 aliceCommitment = makeCommitment(
            alice,
            1 ether,
            "alice-secret"
        );

        bytes32 bobCommitment = makeCommitment(
            bob,
            2 ether,
            "bob-secret"
        );

        vm.prank(alice);
        auction.commitBid(aliceCommitment);

        vm.prank(bob);
        auction.commitBid(bobCommitment);

        vm.warp(auction.commitEnd());

        vm.prank(alice);
        auction.revealBid(1 ether, "alice-secret");

        vm.prank(bob);
        auction.revealBid(2 ether, "bob-secret");

        assertEq(auction.highestBidder(), bob);
        assertEq(auction.highestBid(), 2 ether);
    }
}
