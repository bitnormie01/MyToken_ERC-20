//SPDX-License-Identifier:MIT
pragma solidity ^0.8.28;

import {Test} from "forge-std/Test.sol";
import {MyToken} from "../../src/MyToken.sol";

contract Handler is Test {
    MyToken public myToken;
    uint256 public ghostBurnAmount;

    //to store allowances:

    address user1 = makeAddr("user1");
    address user2 = makeAddr("user2");
    address user3 = makeAddr("user3");

    address[3] public actors = [user1, user2, user3];

    constructor(MyToken _myToken, address prankInvariant) {
        myToken = _myToken;
        vm.startPrank(prankInvariant);
        assertTrue(myToken.transfer(user1, 1000 ether));
        assertTrue(myToken.transfer(user2, 1000 ether));
        assertTrue(myToken.transfer(user3, 1000 ether));
        vm.stopPrank();
    }

    function burn(uint256 amount, uint256 actor) public {
        address owner = actors[actor % actors.length];
        if (myToken.balanceOf(owner) < 1) return;

        amount = bound(amount, 1, myToken.balanceOf(owner));

        //record the burned amount in ghost variable;
        ghostBurnAmount += amount;

        //prank from msg.sender to actually burn the tokens;
        vm.prank(owner);
        myToken.burn(amount);
    }

    function getTotalSupply() public view returns (uint256) {
        return myToken.totalSupply();
    }

    //function transfer, actors will transfer to each others, given the amount withing their balance
    function transfer(uint256 payeeIndex, uint256 receiverIndex, uint256 amount) public {
        address payee = actors[payeeIndex % actors.length];
        if (myToken.balanceOf(payee) == 0) return;
        address receiver = actors[receiverIndex % actors.length];

        amount = bound(amount, 1, myToken.balanceOf(payee));

        vm.prank(payee);
        assertTrue(myToken.transfer(receiver, amount));
    }

    //function store allowance from users to users and balance allowed
    function transferFrom(uint256 _ownerIndex, uint256 _spender, uint256 _receiver, uint256 amount) public {
        //initialize our actors roles
        address owner = actors[_ownerIndex % actors.length];
        address spender = actors[_spender % actors.length];
        address receiver = actors[_receiver % actors.length];

        uint256 allowance = myToken.allowance(owner, spender);
        if (allowance == 0) return; //skip if there is no approval,

        //given amount should be in between owner balance and 1
        uint256 maxSpendable = _min({a: myToken.balanceOf(owner), b: myToken.allowance(owner, spender)});

        amount = bound(amount, 0, maxSpendable);

        //To transfer amount from owner by spender to receiver
        vm.prank(spender);
        assertTrue(myToken.transferFrom(owner, receiver, amount));
    }

    function _min(uint256 a, uint256 b) private pure returns (uint256) {
        return (a < b) ? a : b; //balance to send should be minimum of spendable amount
    }

    function approve(uint256 _ownerIndex, uint256 _spenderIndex, uint256 amountToApprove) public {
        //get address from actors:
        address owner = actors[_ownerIndex % actors.length];
        address spender = actors[_spenderIndex % actors.length];

        amountToApprove = bound(amountToApprove, 0, myToken.balanceOf(owner));

        vm.prank(owner);
        myToken.approve(spender, amountToApprove);
    }
}
