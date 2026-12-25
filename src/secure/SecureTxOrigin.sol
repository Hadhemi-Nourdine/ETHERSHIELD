// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract SecureTxOrigin {
    address public owner;
    uint256 public secretValue;

    constructor() {
        owner = msg.sender;
    }

    // Correction : vérification de l'appelant immédiat
    function changeSecret(uint256 newValue) external {
        require(msg.sender == owner, "Not owner");
        secretValue = newValue;
    }
}
