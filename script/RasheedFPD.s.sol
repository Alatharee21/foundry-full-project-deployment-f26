// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import {Script} from "forge-std/Script.sol";
import {RasheedFPD} from "../src/RasheedFPD.sol";

contract RasheedFPDScript is Script {
    RasheedFPD public rasheedFPD;

    function setUp() public {}

    function run() public {
        vm.startBroadcast();

        rasheedFPD = new RasheedFPD(1000);

        vm.stopBroadcast();
    }
}
