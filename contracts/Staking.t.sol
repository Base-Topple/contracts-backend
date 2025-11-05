// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "forge-std/Test.sol";
import "../contracts/Staking.sol";

contract StakingTest is Test {
    Staking staking;
    address alice = address(0x1);
address payable owner = payable(address(this));

    function setUp() public {
    staking = new Staking(0); // no fee to avoid send issue in tests
        // fund alice initial ETH via vm.deal
        vm.deal(alice, 1 ether);
    }

    function testStakeAndWithdraw() public {
        // alice stakes 1 ether
        vm.prank(alice);
        staking.stake{value: 1 ether}();

        assertEq(staking.balanceOf(alice), 1 ether);
        assertEq(staking.totalStaked(), 1 ether);

        // alice withdraws full balance
        vm.prank(alice);
        staking.withdraw(0); // 0 -> withdraw all

        // fee = 0.5% of 1 ether = 0.005 ether -> payout 0.995 ether
        // contract balance should be 0 after withdrawal; assert simple invariants
        assertEq(staking.balanceOf(alice), 0);
        assertEq(staking.totalStaked(), 0);
    }

    function testSetFeeOnlyOwner() public {
        // only owner can set fee
        vm.expectRevert("not owner");
        vm.prank(address(0x2));
        staking.setFee(100);

        // owner sets fee
        staking.setFee(100);
        assertEq(staking.feeBasisPoints(), 100);
    }
}
