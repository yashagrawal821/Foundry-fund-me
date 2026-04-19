//SPDX-License_Identifier: MIT
pragma solidity ^0.8.30;

import {Script} from "forge-std/script.sol";
import {MockV3Aggregator} from "../test/mocks/mockV3Aggregator.sol";

contract helperConfig is Script{

    //if on local anvil, deploy mocks
    // else grab the existing address from the live network

    struct networkConfig{
        address priceFeed;
    }

    networkConfig public activeNetworkConfig;
    uint8 public constant Decimals = 8;
    int256 public constant InitialPrice = 2000e8;

    constructor(){
        if(block.chainid == 11155111){
            activeNetworkConfig = getSepoliaEthConfig();
        }

        else{
            activeNetworkConfig = getAnvilConfig();
        }
    }

    function getSepoliaEthConfig() public pure returns(networkConfig memory){

        networkConfig memory sepoliaConfig = networkConfig(
            {
                priceFeed : 0x694AA1769357215DE4FAC081bf1f309aDC325306
            }
        );
        return sepoliaConfig;
    }

    function getAnvilConfig() public returns(networkConfig memory){

        if(activeNetworkConfig.priceFeed != address(0)){
            return activeNetworkConfig;
        }

        vm.startBroadcast();
        MockV3Aggregator mockPriceFeed = new MockV3Aggregator(Decimals, InitialPrice);
        vm.stopBroadcast();

        networkConfig memory anvilConfig = networkConfig(
            {
                priceFeed : address(mockPriceFeed)
            }
        );

        return anvilConfig;
    }

    
}