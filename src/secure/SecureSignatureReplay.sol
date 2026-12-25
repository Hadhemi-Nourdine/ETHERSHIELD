// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract SecureSignatureReplay {
    address public immutable signer;

    mapping(address => uint256) public nonces;

    bytes32 public immutable DOMAIN_SEPARATOR;

    bytes32 public constant CLAIM_TYPEHASH =
        keccak256(
            "Claim(address recipient,uint256 amount,uint256 nonce,uint256 deadline)"
        );

    constructor(address signerAddress) {
        signer = signerAddress;

        DOMAIN_SEPARATOR = keccak256(
            abi.encode(
                keccak256(
                    "EIP712Domain(string name,string version,uint256 chainId,address verifyingContract)"
                ),
                keccak256(bytes("EtherShield Signature")),
                keccak256(bytes("1")),
                block.chainid,
                address(this)
            )
        );
    }

    function claim(
        uint256 amount,
        uint256 deadline,
        uint8 v,
        bytes32 r,
        bytes32 s
    ) external {
        require(block.timestamp <= deadline, "Expired");

        uint256 nonce = nonces[msg.sender];

        bytes32 structHash = keccak256(
            abi.encode(
                CLAIM_TYPEHASH,
                msg.sender,
                amount,
                nonce,
                deadline
            )
        );

        bytes32 digest = keccak256(
            abi.encodePacked("\x19\x01", DOMAIN_SEPARATOR, structHash)
        );

        address recoveredSigner = ecrecover(digest, v, r, s);

        require(recoveredSigner == signer, "Invalid signature");

        nonces[msg.sender] = nonce + 1;

        (bool success, ) = payable(msg.sender).call{value: amount}("");
        require(success, "Transfer failed");
    }

    receive() external payable {}
}