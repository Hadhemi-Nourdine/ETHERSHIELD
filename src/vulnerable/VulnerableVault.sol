
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract VulnerableVault {

    mapping(address => uint256) public balances;

    // Déposer de l'ETH
    function deposit() public payable {
        balances[msg.sender] += msg.value;
    }

    // Retirer de l'ETH
    function withdraw() public {

        uint256 amount = balances[msg.sender];

        require(amount > 0, "Solde insuffisant");

        // ERREUR : transfert avant mise à jour du solde
        (bool success, ) = msg.sender.call{value: amount}("");

        require(success, "Echec du transfert");

        // Mise à jour trop tardive
        balances[msg.sender] = 0;
    }
}
