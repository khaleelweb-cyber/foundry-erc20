// SPDX-License-Identifier: MIT

pragma solidity ^0.8.19;

import "forge-std/Script.sol";
import {ManualToken} from "../src/ManualToken.sol";
import {ManualTokenTest} from "../test/ManualTokenTest.t.sol";

contract DeployManualToken is Script {
    function run() external returns (ManualToken) {
        vm.startBroadcast();
        ManualToken token = new ManualToken();
        vm.stopBroadcast();
        return token;
    }
}
