// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/secure/SecureVault.sol";

// Le handler limite les actions aleatoires a des appels valides.
contract VaultHandler is Test {
    SecureVault public vault;
    address[3] public users = [address(0x1001), address(0x1002), address(0x1003)];

    constructor(SecureVault _vault) {
        vault = _vault;
    }

    function deposit(uint256 seed, uint96 amount) external {
        address user = users[seed % users.length];
        vm.deal(user, amount);
        vm.prank(user);
        vault.deposit{value: amount}();
    }

    function withdraw(uint256 seed) external {
        address user = users[seed % users.length];
        if (vault.balances(user) == 0) return;
        vm.prank(user);
        vault.withdraw();
    }

    function totalRecorded() external view returns (uint256 total) {
        for (uint256 i = 0; i < users.length; i++) {
            total += vault.balances(users[i]);
        }
    }
}

contract VaultInvariantTest is Test {
    SecureVault vault;
    VaultHandler handler;

    function setUp() public {
        vault = new SecureVault();
        handler = new VaultHandler(vault);
        targetContract(address(handler));
    }

    // Le vault detient toujours exactement ce qu'il doit aux utilisateurs.
    function invariantVaultIsSolvent() public view {
        assertEq(address(vault).balance, handler.totalRecorded());
    }
}
