// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import {Script, console} from "forge-std/Script.sol";
import {RasheedFPD} from "../src/RasheedFPD.sol";

contract IntegrationScript is Script {
    RasheedFPD public rasheedFPD;

    function setUp() public {}

    function run() public {
        vm.startBroadcast();

        // Deploy the RasheedFPD contract
        rasheedFPD = new RasheedFPD(1000);
        console.log("RasheedFPD deployed at:", address(rasheedFPD));

        // Test transfer
        address recipient = address(0x123);
        rasheedFPD.transfer(recipient, 100);
        console.log("Transferred 100 tokens to:", recipient);

        // Test approve and transferFrom
        address spender = address(0x456);
        rasheedFPD.approve(spender, 200);
        console.log("Approved spender:", spender, "for 200 tokens");

        vm.prank(spender);
        rasheedFPD.transferFrom(address(this), address(0x789), 150);
        console.log("Spender transferred 150 tokens to:", address(0x789));

        // Test minting
        rasheedFPD.mint(address(this), 300);
        console.log("Minted 300 tokens to self");

        // Test burning
        rasheedFPD.burn(address(this), 200);
        console.log("Burned 200 tokens from self");

        // Test deposit
        rasheedFPD.Deposit{value: 2}();
        console.log("Deposited 2 ether to mint tokens");

        // Test withdrawal
        rasheedFPD.Withdraw(200);
        console.log("Withdrew 200 tokens for ether");

        // Test minting NFT
        rasheedFPD.mintNFT("https://example.com/token/1");
        console.log("Minted NFT with URI: https://example.com/token/1");

        vm.stopBroadcast();
    }
}
