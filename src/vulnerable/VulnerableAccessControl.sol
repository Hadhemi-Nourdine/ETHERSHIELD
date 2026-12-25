// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract VulnerableAccessControl {
    address public admin;
    uint256 public criticalValue;

    constructor() {
        admin = msg.sender;
    }

    // Vulnérabilité : aucune vérification de l'appelant
    function changeAdmin(address newAdmin) public {
        admin = newAdmin;
    }

    // Vulnérabilité : tout le monde peut modifier cette valeur
    function changeCriticalValue(uint256 newValue) public {
        criticalValue = newValue;
    }
}
