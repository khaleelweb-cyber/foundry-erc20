//SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Test} from "forge-std/Test.sol";
import {DeployManualToken} from "../script/DeployManualToken.s.sol";
import {ManualToken} from "../src/ManualToken.sol";

contract ManualTokenTest is Test {
    ManualToken public token;
    DeployManualToken public deployer;

    address noor = makeAddr("Noor");
    address abba = makeAddr("abba");
    address khaleel = makeAddr("khaleel");

    uint256 public constant STARTING_BALANCE = 100 ether;

    function setUp() public {
        deployer = new DeployManualToken();
        token = deployer.run();

        vm.prank(msg.sender);
        token.transfer(noor, STARTING_BALANCE);
    }

    //////////////////////////////////////////////////////////////////
    // Basic token info
    //////////////////////////////////////////////////////////////////

    function testTokenName() public view {
        assertEq(token.name(), "ManualToken");
    }

    function testTokenDecimals() public view {
        assertEq(token.decimals(), 18);
    }

    function testTotalSupply() public view {
        assertEq(token.totalSupply(), 100 ether);
    }

    //////////////////////////////////////////////////////////////////
    // Balance tests
    //////////////////////////////////////////////////////////////////

    function testNoorBalance() public view {
        assertEq(token.balanceOf(noor), STARTING_BALANCE);
    }

    function testUnknownAddressHasZeroBalance() public view {
        assertEq(token.balanceOf(khaleel), 0);
    }

    //////////////////////////////////////////////////////////////////
    // Transfer tests
    //////////////////////////////////////////////////////////////////

    function testTransferReducesSenderBalance() public {
        uint256 transferAmount = 30 ether;

        vm.prank(noor);
        token.transfer(abba, transferAmount);

        assertEq(token.balanceOf(noor), STARTING_BALANCE - transferAmount);
    }

    function testTransferIncreasesReceiverBalance() public {
        uint256 transferAmount = 30 ether;

        vm.prank(noor);
        token.transfer(abba, transferAmount);

        assertEq(token.balanceOf(abba), transferAmount);
    }

    function testTransferFullBalance() public {
        vm.prank(noor);
        token.transfer(abba, STARTING_BALANCE);

        assertEq(token.balanceOf(noor), 0);
        assertEq(token.balanceOf(abba), STARTING_BALANCE);
    }

    function testTransferRevertsIfInsufficientBalance() public {
        uint256 tooMuch = STARTING_BALANCE + 1;

        vm.prank(noor);
        vm.expectRevert();
        token.transfer(abba, tooMuch);
    }

    function testTransferToSelfKeepsBalanceUnchanged() public {
        vm.prank(noor);
        token.transfer(noor, 10 ether);

        assertEq(token.balanceOf(noor), STARTING_BALANCE);
    }

    function testTransferZeroAmount() public {
        vm.prank(noor);
        token.transfer(abba, 0);

        assertEq(token.balanceOf(noor), STARTING_BALANCE);
        assertEq(token.balanceOf(abba), 0);
    }

    //////////////////////////////////////////////////////////////////
    // Allowance tests
    //////////////////////////////////////////////////////////////////

    function testApproveSetAllowance() public {
        vm.prank(noor);
        token.approve(abba, 50 ether);

        assertEq(token.allowance(noor, abba), 50 ether);
    }

    function testApproveOverwritesPreviousAllowance() public {
        vm.prank(noor);
        token.approve(abba, 50 ether);

        vm.prank(noor);
        token.approve(abba, 20 ether);

        assertEq(token.allowance(noor, abba), 20 ether);
    }

    function testApproveReturnsTrue() public {
        vm.prank(noor);
        bool result = token.approve(abba, 50 ether);

        assertTrue(result);
    }

    function testDefaultAllowanceIsZero() public view {
        assertEq(token.allowance(noor, abba), 0);
    }

    //////////////////////////////////////////////////////////////////
    // transferFrom tests
    //////////////////////////////////////////////////////////////////

    function testAllowanceWorks() public {
        uint256 initialAllowance = 1000 ether;
        vm.prank(noor);
        token.approve(abba, initialAllowance);

        uint256 transferAmount = 50 ether;

        vm.prank(abba);
        token.transferFrom(noor, abba, transferAmount);

        assertEq(token.balanceOf(abba), transferAmount);
        assertEq(token.balanceOf(noor), STARTING_BALANCE - transferAmount);
    }

    function testTransferFromDeductsAllowance() public {
        vm.prank(noor);
        token.approve(abba, 80 ether);

        vm.prank(abba);
        token.transferFrom(noor, abba, 30 ether);

        assertEq(token.allowance(noor, abba), 50 ether);
    }

    function testTransferFromRevertsWithoutApproval() public {
        vm.prank(abba);
        vm.expectRevert();
        token.transferFrom(noor, abba, 10 ether);
    }

    function testTransferFromRevertsIfExceedsAllowance() public {
        vm.prank(noor);
        token.approve(abba, 10 ether);

        vm.prank(abba);
        vm.expectRevert();
        token.transferFrom(noor, abba, 50 ether);
    }

    function testTransferFromRevertsIfExceedsBalance() public {
        // allowance is high but balance is only 100 ether
        vm.prank(noor);
        token.approve(abba, 1000 ether);

        vm.prank(abba);
        vm.expectRevert();
        token.transferFrom(noor, abba, 200 ether);
    }

    function testTransferFromReturnsTrue() public {
        vm.prank(noor);
        token.approve(abba, 50 ether);

        vm.prank(abba);
        bool result = token.transferFrom(noor, abba, 50 ether);

        assertTrue(result);
    }

    function testSpenderCannotTransferMoreThanAllowanceInTwoCalls() public {
        vm.prank(noor);
        token.approve(abba, 40 ether);

        vm.prank(abba);
        token.transferFrom(noor, abba, 40 ether);

        // allowance is now 0, this should revert
        vm.prank(abba);
        vm.expectRevert();
        token.transferFrom(noor, abba, 1 ether);
    }
}
