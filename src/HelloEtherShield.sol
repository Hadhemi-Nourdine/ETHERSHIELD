
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract HelloEtherShield {

    string public message = "Bienvenue dans EtherShield";

    function changeMessage(
        string memory newMessage
    ) public {
        message = newMessage;
    }
}
