// SPDX-License-Identifier: GPL-3.0
pragma solidity 0.8.24;

import "../lib/forge-std/src/Test.sol";
import "../src/DefiNotary.sol";

contract DefiNotaryFuzzTest is Test {
    DefiNotary public notary;

    address buyer = address(0xBEEF);
    address seller = address(0xCAFE);

    function setUp() public {
        notary = new DefiNotary();
    }

    /// Fuzz Test: should successfully register sales with valid identifiers and random prices
    function testFuzz_RegisterValidPropertySale(string memory propertyId, uint256 price) public {
        vm.assume(bytes(propertyId).length > 3); // filter out empty or junk strings
        vm.assume(price > 0 && price <= 100 ether);

        vm.deal(buyer, price);     // give buyer the funds
        vm.prank(buyer);           // simulate buyer making the call

        bytes32 saleId = notary.registerAndPayPropertySale{value: price}(propertyId, seller, price);
        assertTrue(notary.verifyPropertySale(saleId));
    }

    /// Fuzz Test: should reject sales with a price of 0
    function testFuzz_RejectsZeroPrice(string memory propertyId) public {
        vm.assume(bytes(propertyId).length > 3);

        vm.prank(buyer);
        vm.expectRevert(bytes("02")); // price must be > 0
        notary.registerAndPayPropertySale{value: 0}(propertyId, seller, 0);
    }

    /// Fuzz Test: should reject sales with seller address(0)
    function testFuzz_RejectsZeroSeller(string memory propertyId, uint256 price) public {
        vm.assume(bytes(propertyId).length > 3);
        vm.assume(price > 0 && price < 100 ether);

        vm.deal(buyer, price);
        vm.prank(buyer);

        vm.expectRevert(bytes("01")); // seller must be valid
        notary.registerAndPayPropertySale{value: price}(propertyId, address(0), price);
    }

    /// Fuzz Test: should reject payment amount that doesn’t match the declared price
    function testFuzz_RejectIncorrectPayment(string memory propertyId, uint256 price, uint256 payment) public {
        vm.assume(bytes(propertyId).length > 3);
        vm.assume(price > 0 && price <= 100 ether);
        vm.assume(payment != price); // mismatched payment

        vm.deal(buyer, payment);
        vm.prank(buyer);

        vm.expectRevert(bytes("04")); // incorrect amount sent
        notary.registerAndPayPropertySale{value: payment}(propertyId, seller, price);
    }
}
