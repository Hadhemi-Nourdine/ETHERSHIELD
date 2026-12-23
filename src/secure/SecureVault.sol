
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract SecureVault {
    mapping(address => uint256) public balances;

    function deposit() public payable {
        balances[msg.sender] += msg.value;
    }

    function withdraw() public {
        uint256 amount = balances[msg.sender];
        require(amount > 0, "Solde insuffisant");

        // 1. Mise à jour du solde AVANT le transfert
        balances[msg.sender] = 0;

        // 2. Transfert de l'argent
        (bool success, ) = msg.sender.call{value: amount}("");
        require(success, "Echec du transfert");
    }
}
