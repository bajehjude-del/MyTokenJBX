//SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {IERC20} from "./interfaces/IERC20.sol";

contract MyEscrow {
    error NotBuyer();
    error NotSeller();
    error InvalidState();
    error TooEarly();
    error TransferFailed();

    enum State {
        PENDING,
        RELEASED,
        REFUNDED
    }

    IERC20 public token;
    address public buyer;
    address public seller;
    uint256 public amount;
    uint256 public deadline;
    State public state;

    event Deposited(address indexed buyer, uint256 amount);
    event Released(address indexed seller, uint256 amount);
    event Refunded(address indexed buyer, uint256 amount);

    constructor(
        address _token,
        address _buyer,
        address _seller,
        uint256 _amount,
        uint256 _duration
    ) {
        token = IERC20(_token);
        buyer = _buyer;
        seller = _seller;
        amount = _amount;
        deadline = block.timestamp + _duration;
        state = State.PENDING;
    }

    function deposit() external {
        if (msg.sender != buyer) revert NotBuyer();
        if (state != State.PENDING) revert InvalidState();

        bool success = token.transferFrom(buyer, address(this), amount);
        if (!success) revert TransferFailed();

        emit Deposited(buyer, amount);
    }

    function release() external {
        if (msg.sender != seller) revert NotSeller();
        if (state != State.PENDING) revert InvalidState();

        state = State.RELEASED;

        bool success = token.transfer(seller, amount);
        if (!success) revert TransferFailed();

        emit Released(seller, amount);
    }

    function refund() external {
        if (msg.sender != buyer) revert NotBuyer();
        if (state != State.PENDING) revert InvalidState();
        if (block.timestamp < deadline) revert TooEarly();

        state = State.REFUNDED;

        bool success = token.transfer(buyer, amount);
        if (!success) revert TransferFailed();

        emit Refunded(buyer, amount);
    }
}
