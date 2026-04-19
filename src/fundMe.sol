//get funds from users
//withdraw money as owner
//set a minimum fund value

// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {AggregatorV3Interface} from "@chainlink/contracts/src/v0.8/interfaces/AggregatorV3Interface.sol";

error notOwner(string message);

contract fundMe {
    uint256 public constant MINIMUM_USD = 5e18;
    address[] public s_funders;
    mapping(address => uint256) public addressToAmount;
    address private immutable i_owner;
    AggregatorV3Interface private s_priceFeed;

    //reading and storing a storage var cost a lot of gas, minimise it
    //thats why naming conentions are important to identify the vars
    // i_ for immutable vars
    // CAPS_LOCK for constant vars
    // s_ for storage vars

    constructor(address priceFeed) {
        i_owner = msg.sender;
        s_priceFeed = AggregatorV3Interface(priceFeed);
    }

    function fund() public payable {
        //allow users to send $ - payable
        //set a minimum value $

        //MINIMUM_USD is 5e18, its not 5eth but 5$, e18 are the extra zeros to match 18 zeros in the converted amount
        require((getConversionRate(msg.value, s_priceFeed) >= MINIMUM_USD), "atleast send ethers worth 5 USD");

        s_funders.push(msg.sender);
        addressToAmount[msg.sender] += msg.value;
    }

    function withdraw() public onlyOwner {
        //reset the array & mapping
        //withdraw the funds

        //require(msg.sender == owner, "must be the owner!"); //to make sure only owner can withdraw the money
        // instead or require, we used the onlyOwner modifier
        
        uint256 fundersLength = s_funders.length;

        for (uint256 funderIndex = 0; funderIndex < fundersLength; funderIndex++) {
            address funder = s_funders[funderIndex];
            addressToAmount[funder] = 0;
        }

        s_funders = new address[](0);

        (bool callSuccess,) = payable(msg.sender).call{value: address(this).balance}("");
        require(callSuccess, "call failed");

        //3 ways to withdraw the funds

        // transfer - throws error & revert the transcation automatically
        // send - returns a bool & does not revert (have to use require keyword manually)
        //call - returns 2 var - a bool & a bytes, does not revert.

        //msg.sender => address, whereas payable(msg.sender) => payable address, that why we typecasted msg.sender.
        //address(this) => address of this contract, address(this).balance => balance of this contract

        //payable(msg.sender).transfer(address(this).balance);

        // bool success = payable(msg.sender).send(address(this).balance);
        //require(success, "balance was not send successfully");
    }

    function getPrice(AggregatorV3Interface priceFeed) public view returns (uint256) {
        //this fucntion gets you the value of eth in terms of dollars

        (, int256 price,,,) = priceFeed.latestRoundData();

        //here price represnts the value of 1 eth in terms of dollars
        //2000_00000000 - with 8 decimal places
        //to match the 18 decimal place of eth we have to multiply by 1e10

        return uint256(price * 1e10);
    }

    function getConversionRate(uint256 ethAmount, AggregatorV3Interface priceFeed) public view returns (uint256) {
        uint256 ethPrice = getPrice(priceFeed);
        uint256 ethAmountInUsd = (ethPrice * ethAmount) / 1e18;
        return ethAmountInUsd;
    }

    //we need to use require keyword at every function which we want to be executed by the owner only
    //to fix this we can use modifiers

    function getVersion() public view returns(uint256){
        return s_priceFeed.version();
    }

    modifier onlyOwner() {
        //_;
        //require(msg.sender == owner, "must be the owner!");

        if (msg.sender != i_owner) revert notOwner("not an owner");
        _;

        //"must be the owner" saving this string array costs gas too, to avoid this we can use custom errors that we created outside the contract

        // " _; " after require => check require first, then execute the rest code in func
        // " _; " before require => execute code in the func and then check require statement

        //place the name of the modifier at function declaration
    }

    receive() external payable {
        fund();
    }

    fallback() external payable {
        fund();
    }

    function getAddressToAmountFunded(address fundingAddress) external view returns(uint256){
        return addressToAmount[fundingAddress];
    }

    function getFunder(uint256 index) external view returns(address){
        return s_funders[index];
    }

    function getOwner() external view returns(address){
        return i_owner;
    }
}




