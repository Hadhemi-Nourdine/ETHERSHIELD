// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract SecureDoS {
    address public king;
    uint256 public highestBid;
    mapping(address => uint256) public pendingReturns;

    // Correction : pull payment, aucun envoi d'ETH pendant l'enchere.
    function claimThrone() external payable {
        require(msg.value > highestBid, "Bid too low");

        if (king != address(0)) {
            pendingReturns[king] += highestBid;
        }


        king = msg.sender;
        highestBid = msg.value;
    }

    function withdraw() external {
        uint256 amount = pendingReturns[msg.sender];
        require(amount > 0, "Nothing to withdraw");

        pendingReturns[msg.sender] = 0;

        (bool success,) = msg.sender.call{value: amount}("");
        require(success, "Transfer failed");
    }
}