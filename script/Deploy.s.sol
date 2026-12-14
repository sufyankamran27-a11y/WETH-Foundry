// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script} from "forge-std/Script.sol";
import {WETH} from "../src/WETH.sol";

contract Deploy is Script {
    function run() external returns (WETH weth) {
        uint256 deployerKey = vm.envOr("PRIVATE_KEY", uint256(0));
        if (deployerKey == 0) {
            vm.startBroadcast();
            weth = new WETH();
            vm.stopBroadcast();
        } else {
            vm.startBroadcast(deployerKey);
            weth = new WETH();
            vm.stopBroadcast();
        }
    }
}
