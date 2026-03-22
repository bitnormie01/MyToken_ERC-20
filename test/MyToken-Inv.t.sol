//SPDX-License-Identifier:MIT
pragma solidity ^0.8.28;

import {Test} from "forge-std/Test.sol";
import {MyToken} from "../src/MyToken.sol";
import {Handler} from "./Handler/myTokenHandler.t.sol";

contract test is Test {
    //initialize our contracts variables..
    MyToken public myToken;
    Handler public myTokenHandler;

    //our 3 actors, their total token balance should be 3000 ether
    address user1 = makeAddr("user1");
    address user2 = makeAddr("user2");
    address user3 = makeAddr("user3");
    uint256 totalAmountOfActors = 3000 ether;

    //inititalize our dummy address
    address userA = makeAddr("user A");
    address userB = makeAddr("user B");
    uint256 initialTotalSupply;

    function setUp() public {
        myToken = new MyToken("Dark Knight", "DRK", 18); //deploy contract and pass everything to myToken
        myTokenHandler = new Handler(myToken, address(this));
        initialTotalSupply = myToken.totalSupply();

        assertTrue(myToken.transfer(address(myTokenHandler), 5000 ether)); //trying to give 5000 ether tokens to handler
        excludeContract(address(myToken)); //don't run any of test on myToken, only handler functions run is allowed

        // only to run transfer function, avoid any other functions:
        bytes4[] memory selectors = new bytes4[](4);
        selectors[0] = myTokenHandler.transfer.selector;
        selectors[1] = myTokenHandler.burn.selector;
        selectors[2] = myTokenHandler.approve.selector;
        selectors[3] = myTokenHandler.transferFrom.selector;
        targetSelector(FuzzSelector({addr: address(myTokenHandler), selectors: selectors}));
    }

    function invariant_totalSupplyIsConstant() public view {
        assertEq(initialTotalSupply, myTokenHandler.getTotalSupply() + myTokenHandler.ghostBurnAmount());
    }

    function invariant_TransferAccounting() public view {
        //burn amount + balanceof all three actors should be equal to 3000, as 3000 token is only on circulation
        assertEq(
            myTokenHandler.ghostBurnAmount() + myToken.balanceOf(user1) + myToken.balanceOf(user2)
                + myToken.balanceOf(user3),
            totalAmountOfActors
        );
    }
}
