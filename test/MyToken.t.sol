//SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity ^0.8.28;

import {Test} from "forge-std/Test.sol";
import {MyToken} from "../src/MyToken.sol";

// Things I learnt in this session:

// 1:- makeAddr('{any string}') => returns the fake dummy address, always return same address if the string is same
// 2:- vm.prank(address) => makes the very next call from the address as msg.sender..
// 3:- vm.expectRevert() => tells foundry that next assertion is going to fail and-
//- it's all my planning so show it as pass if assertion is false ;)

contract MyTokenTest is Test {
    MyToken public myToken;

    uint256 public constant INITIAL_SUPPLY = 1000000 * 1e18;

    //dummy addresses
    address public bob = makeAddr("bob");
    address public alice = makeAddr("alice");
    address public charlie = makeAddr("charlie");

    function setUp() public {
        myToken = new MyToken("Dark Knight", "DRK", 18);
    }

    //Supply:- initial token supply
    function testInitialSupply() public view {
        assertEq(myToken.totalSupply(), INITIAL_SUPPLY);
        assertEq(INITIAL_SUPPLY, myToken.balanceOf(address(this)));
    }

    //Transfer:- Token transfer functionality

    function testTransfer() public {
        assertTrue(myToken.transfer(bob, 100 * 1e18)); // Transfer 100 tokens from owner to bob

        //assertion
        assertEq(myToken.balanceOf(address(bob)), 100 * 1e18);
        assertEq(myToken.balanceOf(address(this)), INITIAL_SUPPLY - (100 * 1e18));
    }

    //Allowance system:- testing approve and then transferring balance

    function testAllowance() public {
        // @roles:
        //   bob = recipient
        //   alice = spendor
        //   owner = spendor

        myToken.approve(alice, 500 ether); //approving

        assertEq(myToken.allowance(address(this), alice), 500 ether); //assertion

        vm.prank(alice); //alice is the msg.sender for next function call
        assertTrue(myToken.transferFrom(address(this), bob, 300 ether)); //transferring allowed balance to bob

        assertEq(myToken.balanceOf(address(this)), INITIAL_SUPPLY - 300 ether); //assertion for contract balance
        assertEq(myToken.balanceOf(bob), 300 ether);
        assertEq(myToken.allowance(address(this), alice), 200 ether);
    }

    //functions to test edge cases for over Transfer, transferFrom without allowance
    function test_Revert() public {
        myToken.approve(alice, 100 ether); // approve alice for 100 ether

        vm.prank(alice); //I am alice for next transaction
        vm.expectRevert(MyToken.UnsufficientAllowance.selector); //expect the revert selector specified
        myToken.transferFrom(address(this), bob, 101 ether);

        //Try to transfer from charlie
        vm.prank(charlie); //I am charlie for next close transaction
        vm.expectRevert();
        myToken.transfer(bob, 1 ether);
    }
}
