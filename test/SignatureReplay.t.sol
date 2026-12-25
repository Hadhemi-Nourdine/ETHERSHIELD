// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/vulnerable/SignatureReplayVulnerable.sol";

contract SignatureReplayTest is Test {
    uint256 signerPrivateKey = 0xA11CE;
    address signer;
    address bob = address(2);

    SignatureReplayVulnerable target;

    function setUp() public {
        signer = vm.addr(signerPrivateKey);
        target = new SignatureReplayVulnerable(signer);

        vm.deal(address(target), 2 ether);
    }

    function signClaim(
        uint256 amount,
        uint256 deadline
    ) internal returns (uint8 v, bytes32 r, bytes32 s) {
        bytes32 digest = keccak256(
            abi.encode(address(target), bob, amount, deadline)
        );

        return vm.sign(signerPrivateKey, digest);
    }

    function testFirstSignatureUseSucceeds() public {
        uint256 amount = 1 ether;
        uint256 deadline = block.timestamp + 1 days;

        (uint8 v, bytes32 r, bytes32 s) = signClaim(amount, deadline);

        vm.prank(bob);
        target.claim(amount, deadline, v, r, s);

        assertEq(bob.balance, 1 ether);
    }

    function testSameSignatureCanBeReplayed() public {
        uint256 amount = 1 ether;
        uint256 deadline = block.timestamp + 1 days;

        (uint8 v, bytes32 r, bytes32 s) = signClaim(amount, deadline);

        vm.prank(bob);
        target.claim(amount, deadline, v, r, s);

        // Réutilisation exacte de la même signature
        vm.prank(bob);
        target.claim(amount, deadline, v, r, s);

        assertEq(bob.balance, 2 ether);
    }

    function testExpiredSignatureBlocked() public {
        uint256 amount = 1 ether;
        uint256 deadline = block.timestamp + 1 days;

        (uint8 v, bytes32 r, bytes32 s) = signClaim(amount, deadline);

        vm.warp(deadline + 1);

        vm.prank(bob);
        vm.expectRevert("Expired");
        target.claim(amount, deadline, v, r, s);
    }
}