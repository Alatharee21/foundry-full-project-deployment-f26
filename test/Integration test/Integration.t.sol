// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import {Script} from "forge-std/Script.sol";
import {RasheedFPD} from "../../src/RasheedFPD.sol";

contract IntegrationTest is Script {
    RasheedFPD public rasheedFPD;

    function setUp() public {
        rasheedFPD = new RasheedFPD(1000);
    }

    function testIntegration() public {
        // Test transfer
        address recipient = address(0x123);
        rasheedFPD.transfer(recipient, 100);
        assertEq(rasheedFPD.balanceOf(recipient), 100);

        // Test approve and transferFrom
        address spender = address(0x456);
        rasheedFPD.approve(spender, 200);
        vm.prank(spender);
        rasheedFPD.transferFrom(address(this), address(0x789), 150);
        assertEq(rasheedFPD.balanceOf(address(0x789)), 150);

        // Test minting
        rasheedFPD.mint(address(this), 300);
        assertEq(rasheedFPD.balanceOf(address(this)), 1150);

        // Test burning
        rasheedFPD.burn(address(this), 200);
        assertEq(rasheedFPD.balanceOf(address(this)), 950);

        // Test deposit
        rasheedFPD.Deposit{value: 2}();
        assertEq(rasheedFPD.balanceOf(address(this)), 952);

        // Test withdrawal
        rasheedFPD.Withdraw(200);
        assertEq(rasheedFPD.balanceOf(address(this)), 752);

        // Test minting NFT
        rasheedFPD.mintNFT("https://example.com/token/1");
        assertEq(rasheedFPD.tokenURI(1), "https://example.com/token/1");
    }
}
