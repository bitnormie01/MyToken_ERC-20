//SPDX-License-Identifier:MIT
pragma solidity ^0.8.28;

import {Test} from "forge-std/Test.sol";
import {MyToken} from "../src/MyToken.sol";

contract test is Test {
    MyToken public myToken;
    address userA = makeAddr("user A");
    address userB = makeAddr("user B");

    //event: approved tokens spending
    event Approval(address indexed _owner, address indexed _spender, uint256 _value);

    function setUp() public {
        myToken = new MyToken("Dark Knight", "DRK", 18); //deploy contract and pass everything to myToken
        assertTrue(myToken.transfer(userA, 1000e18)); //giving 1000 tokens to user A from owner(e.g... test contract)
    }

    function testTransfer() public {
        vm.prank(userA); //next tx from user A
        assertTrue(myToken.transfer(userB, 100e18)); //transfer userB 100 tokens

        //---verify transaction---
        assertEq(myToken.balanceOf(userA), 1000e18 - 100e18); //should have 100 tokens subtracted from userA balance
        assertEq(myToken.balanceOf(userB), 100e18); // received 100 tokens
        assertEq(myToken.totalSupply(), 1000000e18); //should have 1 million tokens, contract have minted 1 million tokens to owner at constructor
    }

    function testApproval() public {
        //approve user B for 500 tokens
        vm.prank(userA);

        //expect approval emit from this function call
        vm.expectEmit(true, true, false, true, address(myToken));
        emit Approval(userA, userB, 500e18);
        myToken.approve(userB, 500e18);

        //check "allowance" mapping should have updated
        assertEq(myToken.allowance(userA, userB), 500e18);
    }

    function testTransferFuzz(uint256 amount) public {
        //total supply before transfer
        uint256 totalSupplyBeforeTx = myToken.totalSupply();
        //balance of A before transfer
        uint256 userABalance = myToken.balanceOf(userA);

        //only throw values which are in-between 0 and balance of user
        vm.assume(amount > 0 && amount <= myToken.balanceOf(userA));

        //transferring balance to user B from user A
        vm.prank(userA);
        assertTrue(myToken.transfer(userB, amount));

        //assertion
        assertEq(myToken.balanceOf(userA), userABalance - amount); //balance of A
        assertEq(myToken.balanceOf(userB), amount); //balance of B
        assertEq(myToken.totalSupply(), totalSupplyBeforeTx); //total supply check
    }

    function testFuzz_TransferFrom(uint256 amount, uint256 allowedSpendable) public {
        vm.assume(allowedSpendable > 0 && allowedSpendable <= myToken.balanceOf(userA));
        vm.assume(amount > 0 && amount <= allowedSpendable);

        //@stealing - trying to transfer token from user A without allowance
        vm.prank(userB);
        vm.expectRevert();
        myToken.transferFrom(userA, userB, 100e18);

        //@BeforeValues - values before approval and transfer
        uint256 beforeBalanceOfA = myToken.balanceOf(userA);
        uint256 beforeBalanceOfB = myToken.balanceOf(userB);
        uint256 beforeApprove = myToken.allowance(userA, userB);
        uint256 beforeTotalSupply = myToken.totalSupply();

        //@assert - beforeApprove allowance should be 0 at start;
        assertEq(beforeApprove, 0);

        //user a approves user b for certain amount (AMOUNT tokens)
        vm.prank(userA);
        myToken.approve(userB, allowedSpendable);

        //@assertion - check allowance mapping
        assertEq(allowedSpendable, myToken.allowance(userA, userB));

        //B transfer approved amount to B (self)
        vm.prank(userB);
        assertTrue(myToken.transferFrom(userA, userB, amount));

        //@assertions - check balanceOf/allowance mapping/totalSupply
        assertEq(beforeBalanceOfA - amount, myToken.balanceOf(userA));
        assertEq(beforeBalanceOfB + amount, myToken.balanceOf(userB));

        //allowance
        assertEq(allowedSpendable - amount, myToken.allowance(userA, userB));

        //totalSupply
        assertEq(myToken.totalSupply(), beforeTotalSupply);
    }
}
