// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract SignatureReplayVulnerable {
    address public immutable signer;

    constructor(address signerAddress) {
        signer = signerAddress;
    }

    function claim(
        uint256 amount,
        uint256 deadline,
        uint8 v,
        bytes32 r,
        bytes32 s
    ) external {
        require(block.timestamp <= deadline, "Expired");

        bytes32 digest = keccak256(
            abi.encode(address(this), msg.sender, amount, deadline)
        );

        address recoveredSigner = ecrecover(digest, v, r, s);

        require(recoveredSigner == signer, "Invalid signature");

        (bool success, ) = payable(msg.sender).call{value: amount}("");
        require(success, "Transfer failed");
    }

    receive() external payable {}
}