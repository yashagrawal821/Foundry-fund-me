// SPDX-License-Identifer: MIT
pragma solidity ^0.8.30;

import {Test, console} from "forge-std/Test.sol";
import {fundMe} from "../../src/fundMe.sol";
import {deploy_fundMe} from "../../script/deploy_fundMe.s.sol";

contract fundMeTest is Test{
    fundMe FundMe;
    address user = makeAddr("user");
    uint256 constant send_value = 1 ether;
    uint256 constant starting_balance = 10 ether; 
    uint256 constant GAS_PRICE = 2; 

    function setUp() external{
        // FundMe = new fundMe(0x694AA1769357215DE4FAC081bf1f309aDC325306);
        deploy_fundMe Deploy_fundMe = new deploy_fundMe();
        FundMe = Deploy_fundMe.run();
        vm.deal(user, starting_balance);
    }

    function testMinUsd() view public{
        assertEq(FundMe.MINIMUM_USD(), 5e18);
    }

    function testOwner() view public{
        console.log("owner : ", FundMe.getOwner());
        console.log("message sender : ", msg.sender);
        console.log("test contract address : ", address(this));
        assertEq(FundMe.getOwner(), msg.sender);
    }

    function testCheckVersion() view public{
        uint256 v = FundMe.getVersion();
        assertEq(v,4);
    }

    function testFundWithoutEnoughEth() public{
        vm.expectRevert(); //next line should revert
        FundMe.fund(); //sending 0eth / insufficient eth
    }

    function testFundUpdatesInFundedDataStructures() public {
    vm.prank(user);
    FundMe.fund{value: send_value}();
    
    uint256 amountFunded = FundMe.getAddressToAmountFunded(user);

    assertEq(amountFunded, send_value);
    assertEq(FundMe.getFunder(0), user);
    }

    function testOnlyOwnerCanWithdraw() public funded{
        vm.prank(user); 
        vm.expectRevert(); 
        FundMe.withdraw();
    }

    function testWithdrawWithSingleFunder() public funded{
        //arrange
        uint256 initialOwnerBalance = FundMe.getOwner().balance;
        uint256 initialContractBalance = address(FundMe).balance;

        //act
        // uint256 startGas = gasleft();
        // vm.txGasPrice(GAS_PRICE); //gas price in avil is by default 0, to simulate si real translaction we can set a gas price this way
        vm.prank(FundMe.getOwner());
        FundMe.withdraw();
        // uint256 endGas = gasleft();
        // uint256 gasUsed = (startGas - endGas);
        // uint256 gasCost = (startGas - endGas) * tx.gasprice; 
        //tx.gasprice is gives the gas price for current transaction, thich in this case is GAS_PRICE

        // console.log("gas used : ", gasUsed);
        // console.log("gas cost : ", gasCost);

        //assert
        uint256 finalOwnerBalance = FundMe.getOwner().balance;
        uint256 finalContractBalance = address(FundMe).balance;

        assertEq(finalContractBalance, 0);
        assertEq(initialContractBalance + initialOwnerBalance, finalOwnerBalance);
    }

    function testWithdrawWithMultipleFunders() public funded{
        //arrange
        uint160 startIndex = 1;
        uint160 finalIndex = 10;

        for(uint160 i = startIndex; i< finalIndex; i++){
            //vm.prank(user);
            //vm.deal(user, 1 ether);
            //hoax is one line solution - creates new address and adds fund to it
            hoax(address(i), send_value);
            FundMe.fund{value: send_value}();
        }
        uint256 initialOwnerBalance = FundMe.getOwner().balance;
        uint256 initialContractBalance = address(FundMe).balance;


        //act
        vm.prank(FundMe.getOwner());
        FundMe.withdraw();
        
        //another syntax for v.prank() is:
        //vm.startPrank(user);
        //vm.stopPrank();
        //all the txs in bw will be done by the user declared in the brackets

        //assert
        uint256 finalOwnerBalance = FundMe.getOwner().balance;
        uint finalContractBalance = address(FundMe).balance;

        assertEq(finalContractBalance, 0);
        assertEq(initialContractBalance + initialOwnerBalance, finalOwnerBalance);
    }

    modifier funded() {
        vm.prank(user);
        FundMe.fund{value: send_value}();
        _;
    }
}