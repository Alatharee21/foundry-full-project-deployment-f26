// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import {Test} from "forge-std/Test.sol";
import {RasheedFPD} from "../../src/RasheedFPD.sol";

contract RasheedFPDTest is Test {
    RasheedFPD public rasheedFPD;

    function setUp() public {
        rasheedFPD = new RasheedFPD(1000);
        rasheedFPD.setRole(address(this), RasheedFPD.Role.Admin);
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

    function test_mint() public {
        rasheedFPD.mint(address(this), 300);
        assertEq(rasheedFPD.totalSupply(), 1300);
        assertEq(rasheedFPD.balanceOf(address(this)), 1300);
    }

    function test_burn() public {
        rasheedFPD.burn(address(this), 200);
        assertEq(rasheedFPD.totalSupply(), 800);
        assertEq(rasheedFPD.balanceOf(address(this)), 800);
    }

    function test_deposit() public {
        rasheedFPD.Deposit{value: 2}();
        assertEq(rasheedFPD.balanceOf(address(this)), 1002);
    }

    function test_withdraw() public {
        rasheedFPD.Withdraw(200);
        assertEq(rasheedFPD.balanceOf(address(this)), 800);
    }

    function test_mintNft() public {
        rasheedFPD.mintNFT("https://example.com/token/1");
        assertEq(rasheedFPD.tokenURI(1), "https://example.com/token/1");
    }
}
