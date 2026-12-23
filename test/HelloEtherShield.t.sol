
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/HelloEtherShield.sol";

contract HelloEtherShieldTest is Test {

    HelloEtherShield hello;

    function setUp() public {
        hello = new HelloEtherShield();
    }

    function testInitialMessage() public view {
        assertEq(
            hello.message(),
            "Bienvenue dans EtherShield"
        );
    }

    function testChangeMessage() public {
        hello.changeMessage("Mon premier test");
        assertEq(hello.message(), "Mon premier test");
    }
}
