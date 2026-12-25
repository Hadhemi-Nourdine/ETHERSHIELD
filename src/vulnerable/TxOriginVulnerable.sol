// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract TxOriginVulnerable {
    address public owner;
    uint256 public secretValue;

    constructor() {
        owner = msg.sender;
    }

    // Vulnérabilité : tx.origin ne vérifie pas l'appelant immédiat
    function changeSecret(uint256 newValue) external {
        require(tx.origin == owner, "Not owner");
        secretValue = newValue;
    }
}
