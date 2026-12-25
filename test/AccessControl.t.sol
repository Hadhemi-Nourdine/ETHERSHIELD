// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/vulnerable/VulnerableAccessControl.sol";

contract AccessControlTest is Test {
    VulnerableAccessControl accessControl;

    address alice = address(1);
    address bob = address(2);

    function setUp() public {
        vm.prank(alice);
        accessControl = new VulnerableAccessControl();
    }

    function testAliceIsInitialAdmin() public {
        assertEq(accessControl.admin(), alice);
    }

    function testUnauthorizedAdminChange() public {
        vm.prank(bob);

        accessControl.changeAdmin(bob);

        assertEq(accessControl.admin(), bob);
    }

    function testUnauthorizedCriticalValueChange() public {
        vm.prank(bob);

        accessControl.changeCriticalValue(999);

        assertEq(accessControl.criticalValue(), 999);
    }
}
