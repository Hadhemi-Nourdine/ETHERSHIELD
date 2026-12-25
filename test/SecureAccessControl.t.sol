// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/secure/SecureAccessControl.sol";

contract SecureAccessControlTest is Test {
    SecureAccessControl accessControl;

    address alice = address(1);
    address bob = address(2);

    function setUp() public {
        vm.prank(alice);
        accessControl = new SecureAccessControl();
    }

    function testAdminCanChangeAdmin() public {
        vm.prank(alice);

        accessControl.changeAdmin(bob);

        assertEq(accessControl.admin(), bob);
    }

    function testUnauthorizedAdminChangeBlocked() public {
        vm.prank(bob);

        vm.expectRevert();
        accessControl.changeAdmin(bob);

        assertEq(accessControl.admin(), alice);
    }

    function testUnauthorizedCriticalChangeBlocked() public {
        vm.prank(bob);

        vm.expectRevert();
        accessControl.changeCriticalValue(999);

        assertEq(accessControl.criticalValue(), 0);
    }

    function testAdminCanChangeCriticalValue() public {
        vm.prank(alice);

        accessControl.changeCriticalValue(100);

        assertEq(accessControl.criticalValue(), 100);
    }
}
