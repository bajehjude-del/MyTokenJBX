//SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script, console} from "../lib/forge-std/src/Script.sol";
import {MyEscrow} from "../src/MyEscrow.sol";

contract MyEscrowScript is Script {
    function run() external returns (MyEscrow escrow) {
        vm.startBroadcast();

        address tokenAddress = vm.envAddress("TOKEN_ADDRESS");
        address buyer = vm.envAddress("BUYER_ADDRESS");
        address seller = vm.envAddress("SELLER_ADDRESS");
        uint256 amount = vm.envUint("ESCROW_AMOUNT");

        escrow = new MyEscrow(tokenAddress, buyer, seller, amount, 1 days);

        vm.stopBroadcast();

        console.log("Escrow deployed at:", address(escrow));
        console.log("Token:", address(tokenAddress));
        console.log("Buyer:", buyer);
        console.log("Seller:", seller);
    }
}
