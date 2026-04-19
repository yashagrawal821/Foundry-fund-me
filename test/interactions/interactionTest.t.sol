// SPDX-License-Identifer: MIT
pragma solidity ^0.8.30;

import {Test, console} from "forge-std/Test.sol";
import {fundMe} from "../../src/fundMe.sol";
import {deploy_fundMe} from "../../script/deploy_fundMe.s.sol";
import {c_fundfundMe, c_withdrawfundMe} from "../../script/interactions.s.sol";

contract InteractionTest is Test{
    fundMe FundMe;
    address user = makeAddr("user");
    uint256 constant send_value = 1 ether;
    uint256 constant starting_balance = 10 ether; 
    uint256 constant GAS_PRICE = 2; 

    function setUp() external{
        deploy_fundMe Deploy_fundMe = new deploy_fundMe();
        FundMe = Deploy_fundMe.run();
        vm.deal(user, starting_balance);
    }

    function testUserCanFundInteraction() public{
        c_fundfundMe c_FundfundMe = new c_fundfundMe();
        c_FundfundMe.fundfundMe(address(FundMe)); 

        c_withdrawfundMe c_WithdrawfundMe = new c_withdrawfundMe();
        c_WithdrawfundMe.withdrawfundMe(address(FundMe));

        assert(address(FundMe).balance == 0);
    }

}