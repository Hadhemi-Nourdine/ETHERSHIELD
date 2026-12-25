// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract SecureAccessControl {
    address public admin;
    uint256 public criticalValue;

    constructor() {
        admin = msg.sender;
    }

    modifier onlyAdmin() {
        require(msg.sender == admin, "Not authorized");
        _;
    }

    function changeAdmin(address newAdmin) public onlyAdmin {
        require(newAdmin != address(0), "Invalid address");
        admin = newAdmin;
    }

    function changeCriticalValue(uint256 newValue) public onlyAdmin {
        criticalValue = newValue;
    }
}
