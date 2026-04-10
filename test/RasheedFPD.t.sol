// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import {Test} from "forge-std/Test.sol";
import {RasheedFPD} from "../src/RasheedFPD.sol";

contract RasheedFPDTest is Test {
    RasheedFPD public rasheedFPD;

    function setUp() public {
        rasheedFPD = new RasheedFPD(1000);
    }

    function test_totalSupply() public {
        assertEq(rasheedFPD.totalSupply(), 1000);
    }

    function test_balanceOf() public {
        assertEq(rasheedFPD.balanceOf(address(this)), 1000);
    }

    function test_transfer() public {
        address recipient = address(0x123);
        rasheedFPD.transfer(recipient, 100);
        assertEq(rasheedFPD.balanceOf(recipient), 100);
        assertEq(rasheedFPD.balanceOf(address(this)), 900);
    }

    function test_approveAndTransferFrom() public {
        address spender = address(0x456);
        rasheedFPD.approve(spender, 200);
        assertEq(rasheedFPD.allowance(address(this), spender), 200);

        vm.prank(spender);
        rasheedFPD.transferFrom(address(this), address(0x789), 150);
        assertEq(rasheedFPD.balanceOf(address(0x789)), 150);
        assertEq(rasheedFPD.balanceOf(address(this)), 850);
        assertEq(rasheedFPD.allowance(address(this), spender), 50);
    }

    function test_insufficientBalance() public {
        vm.expectRevert(RasheedFPD.InsufficientBalance.selector);
        rasheedFPD.transfer(address(0x123), 2000);
    }

    function test_insufficientFund() public {
        address spender = address(0x456);
        rasheedFPD.approve(spender, 200);

        vm.prank(spender);
        vm.expectRevert(RasheedFPD.InsufficientFund.selector);
        rasheedFPD.transferFrom(address(this), address(0x789), 2000);
    }

    function test_allowanceExceeded() public {
        address spender = address(0x456);
        rasheedFPD.approve(spender, 200);

        vm.prank(spender);
        vm.expectRevert(RasheedFPD.AllowanceExceeded.selector);
        rasheedFPD.transferFrom(address(this), address(0x789), 300);
    }

    function test_invalidAddress() public {
        vm.expectRevert(RasheedFPD.InvalidAddress.selector);
        rasheedFPD.transfer(address(0), 100);
    }

    function test_increaseAllowance() public {
        address spender = address(0x456);
        rasheedFPD.approve(spender, 100);
        rasheedFPD.increaseAllowance(spender, 50);
        assertEq(rasheedFPD.allowance(address(this), spender), 150);
    }

    function test_decreaseAllowance() public {
        address spender = address(0x456);
        rasheedFPD.approve(spender, 100);
        rasheedFPD.decreaseAllowance(spender, 30);
        assertEq(rasheedFPD.allowance(address(this), spender), 70);
    }

    function test_burn() public {
        rasheedFPD.burn(address(this), 200);
        assertEq(rasheedFPD.totalSupply(), 800);
        assertEq(rasheedFPD.balanceOf(address(this)), 800);
    }

    function test_mint() public {
        rasheedFPD.mint(address(this), 300);
        assertEq(rasheedFPD.totalSupply(), 1300);
        assertEq(rasheedFPD.balanceOf(address(this)), 1100);
    }

    function test_deposit() public {
        rasheedFPD.Deposit{value: 1 ether}();
        assertEq(rasheedFPD.balanceOf(address(this)), 1100);
    }

    function test_setRole() public {
        address newAdmin = address(0x789);
        uint256(rasheedFPD.setRole(newAdmin, true));
        uint256(assertTrue(rasheedFPD.hasRole(newAdmin)));
    }

    function test_withdraw() public returns (uint256) {
        rasheedFPD.withdraw(0.5 ether);
        assertEq(address(this).balance, 0.5 ether);
    }

    function test_mintNft() public {
        rasheedFPD.mintNft(address(this), 1);
        assertEq(rasheedFPD.ownerOf(1), address(this));
    }
}
