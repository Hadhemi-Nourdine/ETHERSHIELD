// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/secure/SecureSignatureReplay.sol";

contract SecureSignatureReplayTest is Test {
    uint256 signerPrivateKey = 0xA11CE;
    address signer;
    address bob = address(2);

    SecureSignatureReplay target;

    bytes32 constant CLAIM_TYPEHASH =
        keccak256(
            "Claim(address recipient,uint256 amount,uint256 nonce,uint256 deadline)"
        );

    function setUp() public {
        signer = vm.addr(signerPrivateKey);
        target = new SecureSignatureReplay(signer);

        vm.deal(address(target), 2 ether);
    }

    function signClaim(
        uint256 amount,
        uint256 nonce,
        uint256 deadline
    ) internal returns (uint8 v, bytes32 r, bytes32 s) {
        bytes32 structHash = keccak256(
            abi.encode(
                CLAIM_TYPEHASH,
                bob,
                amount,
                nonce,
                deadline
            )
        );

        bytes32 digest = keccak256(
            abi.encodePacked(
                "\x19\x01",
                target.DOMAIN_SEPARATOR(),
                structHash
            )
        );

        return vm.sign(signerPrivateKey, digest);
    }

    function testFirstSignatureUseSucceeds() public {
        uint256 amount = 1 ether;
        uint256 deadline = block.timestamp + 1 days;

        (uint8 v, bytes32 r, bytes32 s) =
            signClaim(amount, 0, deadline);

        vm.prank(bob);
        target.claim(amount, deadline, v, r, s);

        assertEq(bob.balance, 1 ether);
        assertEq(target.nonces(bob), 1);
    }

    function testSameSignatureReplayIsBlocked() public {
        uint256 amount = 1 ether;
        uint256 deadline = block.timestamp + 1 days;

        (uint8 v, bytes32 r, bytes32 s) =
            signClaim(amount, 0, deadline);

        vm.prank(bob);
        target.claim(amount, deadline, v, r, s);

        vm.prank(bob);
        vm.expectRevert("Invalid signature");
        target.claim(amount, deadline, v, r, s);

        assertEq(bob.balance, 1 ether);
    }

    function testExpiredSignatureBlocked() public {
        uint256 amount = 1 ether;
        uint256 deadline = block.timestamp + 1 days;

        (uint8 v, bytes32 r, bytes32 s) =
            signClaim(amount, 0, deadline);

        vm.warp(deadline + 1);

        vm.prank(bob);
        vm.expectRevert("Expired");
        target.claim(amount, deadline, v, r, s);
    }

    function testWrongNonceSignatureBlocked() public {
        uint256 amount = 1 ether;
        uint256 deadline = block.timestamp + 1 days;

        (uint8 v, bytes32 r, bytes32 s) =
            signClaim(amount, 1, deadline);

        vm.prank(bob);
        vm.expectRevert("Invalid signature");
        target.claim(amount, deadline, v, r, s);
    }
}