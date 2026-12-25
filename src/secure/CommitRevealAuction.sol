
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract CommitRevealAuction {
    uint256 public immutable commitEnd;
    uint256 public immutable revealEnd;

    mapping(address => bytes32) public commitments;
    mapping(address => bool) public revealed;

    address public highestBidder;
    uint256 public highestBid;

    constructor(uint256 commitDuration, uint256 revealDuration) {
        require(commitDuration > 0, "Invalid commit duration");
        require(revealDuration > 0, "Invalid reveal duration");

        commitEnd = block.timestamp + commitDuration;
        revealEnd = commitEnd + revealDuration;
    }

    function commitBid(bytes32 commitment) external {
        require(block.timestamp < commitEnd, "Commit phase ended");
        require(commitment != bytes32(0), "Empty commitment");
        require(commitments[msg.sender] == bytes32(0), "Already committed");

        commitments[msg.sender] = commitment;
    }

    function revealBid(uint256 amount, string calldata secret) external {
        require(block.timestamp >= commitEnd, "Reveal phase not started");
        require(block.timestamp < revealEnd, "Reveal phase ended");
        require(commitments[msg.sender] != bytes32(0), "No commitment");
        require(!revealed[msg.sender], "Already revealed");

        bytes32 expectedCommitment = keccak256(
            abi.encode(address(this), block.chainid, msg.sender, amount, secret)
        );

        require(
            commitments[msg.sender] == expectedCommitment,
            "Invalid commitment"
        );

        revealed[msg.sender] = true;

        if (amount > highestBid) {
            highestBid = amount;
            highestBidder = msg.sender;
        }
    }
}
