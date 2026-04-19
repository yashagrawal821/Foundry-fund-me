//SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

//fund
//withdraw

import {fundMe} from "../src/fundMe.sol";
import {Script,console} from "forge-std/script.sol";
import {DevOpsTools} from "lib/foundry-devops/src/DevOpsTools.sol";

contract c_fundfundMe is Script{

    uint256 constant SEND_VALUE = 0.01 ether;

    function fundfundMe(address mostRecentlyDeployed) public{
        vm.startBroadcast();
        fundMe(payable(mostRecentlyDeployed)).fund{value: SEND_VALUE}();
        console.log("funded fundMe with %s",SEND_VALUE);
        vm.stopBroadcast();
    }

    function run() external{
        address mostRecentlyDeployed = DevOpsTools.get_most_recent_deployment("fundMe", block.chainid);

        fundfundMe(mostRecentlyDeployed);

    }

}

contract c_withdrawfundMe is Script{

    function withdrawfundMe(address mostRecentlyDeployed) public{
        vm.startBroadcast();
        fundMe(payable(mostRecentlyDeployed)).withdraw();
        vm.stopBroadcast();
    }

    function run() external{
        address mostRecentlyDeployed = DevOpsTools.get_most_recent_deployment("fundMe", block.chainid);
        withdrawfundMe(mostRecentlyDeployed);
    }

}



