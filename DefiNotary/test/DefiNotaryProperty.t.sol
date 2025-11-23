// SPDX-License-Identifier: GPL-3.0

pragma solidity 0.8.24;

import "../lib/forge-std/src/Test.sol";
import "../src/DefiNotary.sol";

contract DefiNotaryPropertyTest is Test {
    DefiNotary public notary;

    address buyer = address(0xBEEF);
    address seller = address(0xCAFE);

    function setUp() public {
        notary = new DefiNotary();
        vm.deal(buyer, 20 ether);
    }

    function testRegisterAndPayPropertySale() public {
        vm.prank(buyer);

        string memory propertyId = "REF-CATASTRAL-123";
        uint256 price = 5 ether;

        bytes32 saleId = notary.registerAndPayPropertySale{value: price}(
            propertyId,
            seller,
            price
        );

        bool exists = notary.verifyPropertySale(saleId);
        assertTrue(exists, "La propiedad no fue registrada");

        (
            string memory pid,
            address b,
            address s,
            uint256 p,
            uint256 ts
        ) = notary.getPropertySale(saleId);

        assertEq(pid, propertyId);
        assertEq(b, buyer);
        assertEq(s, seller);
        assertEq(p, price);
        assertGt(ts, 0);

        assertEq(seller.balance, price);
    }

    function testRevertsOnIncorrectPayment() public {
        vm.prank(buyer);

        string memory propertyId = "REF-CATASTRAL-999";
        uint256 price = 3 ether;

        vm.expectRevert(bytes("04")); 
        notary.registerAndPayPropertySale{value: 1 ether}(
            propertyId,
            seller,
            price
        );
    }

    function testRejectsDuplicatePropertySale() public {
        string memory propertyId = "REF-456";
        uint256 price = 4 ether;
        uint256 timestamp = 1111111;

        vm.warp(timestamp);
        vm.prank(buyer);
        notary.registerAndPayPropertySale{value: price}(
            propertyId,
            seller,
            price
        );

        vm.warp(timestamp); 
        vm.prank(buyer);

        vm.expectRevert(bytes("05"));
        notary.registerAndPayPropertySale{value: price}(
            propertyId,
            seller,
            price
        );
    }


        function testVerifyNonexistentSaleReturnsFalse() public {
            bytes32 fakeId = keccak256(abi.encodePacked("inexistente"));
            assertFalse(notary.verifyPropertySale(fakeId));
        }
}
