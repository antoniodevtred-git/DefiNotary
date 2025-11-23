// SPDX-License-Identifier: GPL-3.0

pragma solidity 0.8.24;

contract DefiNotary {
    
    struct VehicleSale {
        string plate;
        string vin;
        address buyer;
        address seller;
        uint256 price;
        uint256 timestamp;
        bool exists;
    }

    mapping(bytes32 => VehicleSale) public vehicleSales;

    event VehicleSaleRegistered(
        bytes32 indexed saleId,
        string plate,
        string vin,
        address indexed buyer,
        address indexed seller,
        uint256 price,
        uint256 timestamp
    );

    function registerAndPayVehicleSale(
        string memory plate,
        string memory vin,
        address seller,
        uint256 price
    ) public payable returns (bytes32 saleId) {
        require(seller != address(0), "01");
        require(price > 0, "02");
        require(bytes(plate).length > 0 && bytes(vin).length > 0, "03");
        require(msg.value == price, "04");

        address buyer = msg.sender;

        saleId = keccak256(
            abi.encodePacked(plate, vin, buyer, seller, price, block.timestamp)
        );

        require(!vehicleSales[saleId].exists, "05");

        vehicleSales[saleId] = VehicleSale({
            plate: plate,
            vin: vin,
            buyer: buyer,
            seller: seller,
            price: price,
            timestamp: block.timestamp,
            exists: true
        });

        (bool success, ) = seller.call{value: price}("");
        require(success, "06");

        emit VehicleSaleRegistered(
            saleId,
            plate,
            vin,
            buyer,
            seller,
            price,
            block.timestamp
        );
    }

    function verifyVehicleSale(bytes32 saleId) public view returns (bool) {
        return vehicleSales[saleId].exists;
    }

    function getVehicleSale(bytes32 saleId)
        public
        view
        returns (
            string memory plate,
            string memory vin,
            address buyer,
            address seller,
            uint256 price,
            uint256 timestamp
        )
    {
        require(vehicleSales[saleId].exists, "07");
        VehicleSale memory sale = vehicleSales[saleId];
        return (sale.plate, sale.vin, sale.buyer, sale.seller, sale.price, sale.timestamp);
    }

    struct PropertySale {
        string propertyId;
        address buyer;
        address seller;
        uint256 price;
        uint256 timestamp;
        bool exists;
    }

    mapping(bytes32 => PropertySale) public propertySales;

    event PropertySaleRegistered(
        bytes32 indexed saleId,
        string propertyId,
        address indexed buyer,
        address indexed seller,
        uint256 price,
        uint256 timestamp
    );

    function registerAndPayPropertySale(
        string memory propertyId,
        address seller,
        uint256 price
    ) public payable returns (bytes32 saleId) {
        require(seller != address(0), "01");
        require(price > 0, "02");
        require(bytes(propertyId).length > 0, "09");
        require(msg.value == price, "04");

        address buyer = msg.sender;

        saleId = keccak256(
            abi.encodePacked(propertyId, buyer, seller, price, block.timestamp)
        );

        require(!propertySales[saleId].exists, "05");

        propertySales[saleId] = PropertySale({
            propertyId: propertyId,
            buyer: buyer,
            seller: seller,
            price: price,
            timestamp: block.timestamp,
            exists: true
        });

        (bool sent, ) = seller.call{value: price}("");
        require(sent, "06");

        emit PropertySaleRegistered(
            saleId,
            propertyId,
            buyer,
            seller,
            price,
            block.timestamp
        );
    }

    function verifyPropertySale(bytes32 saleId) public view returns (bool) {
        return propertySales[saleId].exists;
    }

    function getPropertySale(bytes32 saleId)
        public
        view
        returns (
            string memory propertyId,
            address buyer,
            address seller,
            uint256 price,
            uint256 timestamp
        )
    {
        require(propertySales[saleId].exists, "08");
        PropertySale memory sale = propertySales[saleId];
        return (sale.propertyId, sale.buyer, sale.seller, sale.price, sale.timestamp);
    }
    
    struct LoanAgreement {
        address lender;
        address borrower;
        uint256 principal;
        uint256 interestRate;
        uint256 startDate;
        uint256 dueDate;
        uint256 timestamp;
        bool isRepaid;
        bool exists;
    }

    mapping(bytes32 => LoanAgreement) public loanAgreements;

    event LoanRegistered(
        bytes32 indexed loanId,
        address indexed lender,
        address indexed borrower,
        uint256 principal,
        uint256 interestRate,
        uint256 dueDate
    );

    event LoanRepaid(
        bytes32 indexed loanId,
        uint256 totalPaid,
        uint256 repaidAt
    );

    function registerLoanAgreement(
        address lender,
        uint256 principal,
        uint256 interestRate,
        uint256 dueDate
    ) public returns (bytes32 loanId) {
        require(lender != address(0), "18");
        require(principal > 0, "19");
        require(interestRate > 0, "20");
        require(dueDate > block.timestamp, "21");

        address borrower = msg.sender;

        loanId = keccak256(
            abi.encodePacked(lender, borrower, principal, interestRate, dueDate, block.timestamp)
        );

        require(!loanAgreements[loanId].exists, "22");

        loanAgreements[loanId] = LoanAgreement({
            lender: lender,
            borrower: borrower,
            principal: principal,
            interestRate: interestRate,
            startDate: block.timestamp,
            dueDate: dueDate,
            timestamp: block.timestamp,
            isRepaid: false,
            exists: true
        });

        emit LoanRegistered(
            loanId,
            lender,
            borrower,
            principal,
            interestRate,
            dueDate
        );
    }

    function settleLoan(bytes32 loanId) public payable {
        LoanAgreement storage loan = loanAgreements[loanId];
        require(loan.exists, "12");
        require(!loan.isRepaid, "13");
        require(msg.sender == loan.borrower, "14");

        uint256 duration = block.timestamp - loan.startDate;
        uint256 interest = (loan.principal * loan.interestRate * duration) / (10000 * 365 days);
        uint256 totalToPay = loan.principal + interest;

        require(msg.value >= totalToPay, "15");

        loan.isRepaid = true;

        (bool success, ) = loan.lender.call{value: totalToPay}("");
        require(success, "16");

        emit LoanRepaid(loanId, totalToPay, block.timestamp);
    }

    function verifyLoan(bytes32 loanId) public view returns (bool) {
        return loanAgreements[loanId].exists;
    }

    function getLoan(bytes32 loanId)
        public
        view
        returns (
            address lender,
            address borrower,
            uint256 principal,
            uint256 interestRate,
            uint256 startDate,
            uint256 dueDate,
            bool isRepaid,
            uint256 timestamp
        )
    {
        require(loanAgreements[loanId].exists, "17");
        LoanAgreement memory l = loanAgreements[loanId];
        return (
            l.lender,
            l.borrower,
            l.principal,
            l.interestRate,
            l.startDate,
            l.dueDate,
            l.isRepaid,
            l.timestamp
        );
    }
}
