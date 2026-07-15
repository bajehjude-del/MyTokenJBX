// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "../lib/forge-std/src/Test.sol";
import {MyToken} from "../src/MyToken.sol";
import {MyEscrow} from "../src/MyEscrow.sol";

contract MyEscrowTest is Test {
    MyToken public token;
    MyEscrow public escrow;

    address public buyer = address(0xBEEF);
    address public seller = address(0xCAFE);
    uint256 public amount = 100e18;

    function setUp() public {
        token = new MyToken("JBX", "JBX", 18, 1_000_000e18);
        token.transfer(buyer, amount);

        escrow = new MyEscrow(address(token), buyer, seller, amount, 1 days);
    }

    function test_release_sends_funds_to_seller() public {
        vm.startPrank(buyer);
        token.approve(address(escrow), amount);
        escrow.deposit();
        vm.stopPrank();

        vm.prank(seller);
        escrow.release();

        assertEq(token.balanceOf(seller), amount);
        assertEq(token.balanceOf(address(escrow)), 0);
    }

    function test_refund_returns_funds_after_deadline() public {
        vm.startPrank(buyer);
        token.approve(address(escrow), amount);
        escrow.deposit();
        vm.stopPrank();

        vm.warp(block.timestamp + 2 days);

        vm.prank(buyer);
        escrow.refund();

        assertEq(token.balanceOf(buyer), amount);
        assertEq(token.balanceOf(address(escrow)), 0);
    }
}
