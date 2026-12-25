// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract DoSVulnerable {
    address public king;
    uint256 public highestBid;

    // Vulnerabilite : si l'ancien roi refuse l'ETH, plus personne ne peut le remplacer.
    function claimThrone() external payable {
        require(msg.value > highestBid, "Bid too low");

        address previousKing = king;
        uint256 previousBid = highestBid;

        king = msg.sender;
        highestBid = msg.value;

        if (previousKing != address(0)) {
            (bool success,) = previousKing.call{value: previousBid}("");
            require(success, "Refund failed");
        }
    }
}
