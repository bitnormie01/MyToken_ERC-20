// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity ^0.8.28;

import {Script} from "forge-std/Script.sol";
import {MyToken} from "../src/MyToken.sol";

contract DeployMyToken is Script {
    function run() public {
        vm.startBroadcast();
        new MyToken("Dark Knight", "DRK", 18);
        vm.stopBroadcast();
    }
}
