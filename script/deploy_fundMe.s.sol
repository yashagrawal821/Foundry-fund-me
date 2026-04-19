//SPDX-License_Identifier: MIT
pragma solidity ^0.8.30;

import {Script} from "forge-std/script.sol";
import {fundMe} from "../src/fundMe.sol";
import {helperConfig} from "./helperConfig.s.sol";

contract deploy_fundMe is Script{

    function run() external returns(fundMe){

        helperConfig HelperConfig = new helperConfig();
        (address ethUsdPriceFeed) = HelperConfig.activeNetworkConfig();

        vm.startBroadcast();
        fundMe FundMe = new fundMe(ethUsdPriceFeed);
        vm.stopBroadcast();
        return FundMe;
    }
}