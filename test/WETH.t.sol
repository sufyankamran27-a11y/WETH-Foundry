// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {WETH} from "../src/WETH.sol";

contract ReentrantReceiver {
    WETH public immutable weth;
    bool public reentrySucceeded;

    constructor(WETH _weth) { weth = _weth; }

    function deposit() external payable { weth.deposit{value: msg.value}(); }

    function attackWithdraw(uint256 amount) external { weth.withdraw(amount); }

    receive() external payable {
        (reentrySucceeded,) = address(weth).call(abi.encodeCall(WETH.withdraw, (1 ether)));
    }
}

contract WETHTest is Test {
    WETH internal weth;
    address internal alice = address(0xA11CE);

    function setUp() public {
        weth = new WETH();
        vm.deal(alice, 100 ether);
    }

    function testDepositMintsOneToOneAndEmitsEvent() public {
        vm.expectEmit(true, false, false, true);
        emit WETH.Deposit(alice, 1 ether);
        vm.prank(alice);
        weth.deposit{value: 1 ether}();
        assertEq(weth.balanceOf(alice), 1 ether);
        assertEq(address(weth).balance, 1 ether);
        assertEq(weth.totalSupply(), 1 ether);
    }

    function testReceiveDepositsETH() public {
        vm.prank(alice);
        (bool ok,) = address(weth).call{value: 2 ether}("");
        assertTrue(ok);
        assertEq(weth.balanceOf(alice), 2 ether);
    }

    function testMultipleDepositsAccumulate() public {
        vm.startPrank(alice);
        weth.deposit{value: 1 ether}();
        weth.deposit{value: 0.25 ether}();
        vm.stopPrank();
        assertEq(weth.balanceOf(alice), 1.25 ether);
        assertEq(address(weth).balance, 1.25 ether);
    }

    function testFullWithdrawalReturnsExactETH() public {
        vm.startPrank(alice);
        weth.deposit{value: 3 ether}();
        uint256 beforeBalance = alice.balance;
        weth.withdraw(3 ether);
        vm.stopPrank();
        assertEq(alice.balance, beforeBalance + 3 ether);
        assertEq(weth.balanceOf(alice), 0);
        assertEq(address(weth).balance, 0);
    }

    function testPartialWithdrawalKeepsRemainingBacking() public {
        vm.startPrank(alice);
        weth.deposit{value: 3 ether}();
        uint256 beforeBalance = alice.balance;
        weth.withdraw(1 ether);
        vm.stopPrank();
        assertEq(alice.balance, beforeBalance + 1 ether);
        assertEq(weth.balanceOf(alice), 2 ether);
        assertEq(address(weth).balance, 2 ether);
    }

    function testInsufficientWETHBalanceRevertsWithoutChangingBalances() public {
        vm.prank(alice);
        weth.deposit{value: 1 ether}();
        uint256 ethBefore = alice.balance;
        vm.expectRevert();
        vm.prank(alice);
        weth.withdraw(1 ether + 1);
        assertEq(weth.balanceOf(alice), 1 ether);
        assertEq(alice.balance, ethBefore);
        assertEq(address(weth).balance, 1 ether);
    }

    function testZeroAmountsRevert() public {
        vm.expectRevert(WETH.ZeroAmount.selector);
        weth.deposit();
        vm.expectRevert(WETH.ZeroAmount.selector);
        weth.withdraw(0);
    }

    function testWithdrawalReentryIsBlocked() public {
        ReentrantReceiver attacker = new ReentrantReceiver(weth);
        vm.deal(address(attacker), 2 ether);
        attacker.deposit{value: 2 ether}();
        attacker.attackWithdraw(1 ether);
        assertFalse(attacker.reentrySucceeded());
        assertEq(weth.balanceOf(address(attacker)), 1 ether);
        assertEq(address(weth).balance, 1 ether);
    }
}
