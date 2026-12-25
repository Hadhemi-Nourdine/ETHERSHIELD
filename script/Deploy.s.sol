// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script} from "forge-std/Script.sol";
import "../src/vulnerable/VulnerableVault.sol";
import "../src/vulnerable/VulnerableAccessControl.sol";
import "../src/vulnerable/TxOriginVulnerable.sol";
import "../src/vulnerable/SignatureReplayVulnerable.sol";
import "../src/vulnerable/FrontRunningVulnerable.sol";
import "../src/vulnerable/DoSVulnerable.sol";
import "../src/secure/SecureVault.sol";
import "../src/secure/SecureAccessControl.sol";
import "../src/secure/SecureTxOrigin.sol";
import "../src/secure/SecureSignatureReplay.sol";
import "../src/secure/CommitRevealAuction.sol";
import "../src/secure/SecureDoS.sol";

// Reseau local Anvil uniquement.
contract Deploy is Script {
    function run() external {
        require(block.chainid == 31337, "Anvil uniquement");
        vm.startBroadcast();

        new VulnerableVault();
        new SecureVault();
        new VulnerableAccessControl();
        new SecureAccessControl();
        new TxOriginVulnerable();
        new SecureTxOrigin();
        new SignatureReplayVulnerable(msg.sender);
        new SecureSignatureReplay(msg.sender);
        new FrontRunningVulnerable();
        new CommitRevealAuction(1 days, 1 days);
        new DoSVulnerable();
        new SecureDoS();

        vm.stopBroadcast();
    }
}
