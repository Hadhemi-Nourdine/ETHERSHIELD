// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface ISecureTxOrigin {
    function changeSecret(uint256 newValue) external;
}

contract SecureTxOriginAttacker {
    ISecureTxOrigin public target;

    constructor(address targetAddress) {
        target = ISecureTxOrigin(targetAddress);
    }

    function attack(uint256 newValue) external {
        target.changeSecret(newValue);
    }
}
