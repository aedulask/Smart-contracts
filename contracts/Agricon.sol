// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract Agricon {

    address public admin;

    constructor() {
        admin = msg.sender;
    }

    enum Status { Created, Accepted, Delivered, Completed }

    struct ContractDetails {
        uint256 id;
        address farmer;
        address buyer;
        string cropName;
        uint256 quantity;
        uint256 price;
        uint256 advancePaid;
        Status status;
    }

    uint256 public contractCount = 0;

    mapping(uint256 => ContractDetails) public contracts;

    // EVENTS
    event ContractCreated(uint256 id, address farmer, address buyer);
    event ContractAccepted(uint256 id);
    event AdvancePaid(uint256 id, uint256 amount);
    event CropDelivered(uint256 id);
    event PaymentReleased(uint256 id, uint256 amount);

    // -----------------------------
    // MODIFIER
    // -----------------------------
    modifier validContract(uint256 _id) {
        require(_id > 0 && _id <= contractCount, "Invalid contract ID");
        _;
    }

    // -----------------------------
    // CREATE CONTRACT (ANY USER CAN CREATE)
    // -----------------------------
    function createContract(
        address _farmer,
        string memory _cropName,
        uint256 _quantity,
        uint256 _price
    ) public {

        require(_farmer != address(0), "Invalid farmer address");
        require(_price > 0, "Price must be greater than zero");
        require(_quantity > 0, "Quantity must be greater than zero");

        contractCount++;

        contracts[contractCount] = ContractDetails({
            id: contractCount,
            farmer: _farmer,
            buyer: msg.sender,
            cropName: _cropName,
            quantity: _quantity,
            price: _price,
            advancePaid: 0,
            status: Status.Created
        });

        emit ContractCreated(contractCount, _farmer, msg.sender);
    }

    // -----------------------------
    // FARMER ACCEPTS CONTRACT
    // -----------------------------
    function acceptContract(uint256 _id) public validContract(_id) {

        ContractDetails storage c = contracts[_id];

        require(msg.sender == c.farmer, "Only farmer can accept");
        require(c.status == Status.Created, "Invalid status");

        c.status = Status.Accepted;

        emit ContractAccepted(_id);
    }

    // -----------------------------
    // BUYER PAYS ADVANCE
    // -----------------------------
    function payAdvance(uint256 _id) public payable validContract(_id) {

        ContractDetails storage c = contracts[_id];

        require(msg.sender == c.buyer, "Only buyer can pay");
        require(c.status == Status.Accepted, "Contract not accepted");
        require(msg.value > 0, "Send ETH");
        require(c.advancePaid + msg.value <= c.price, "Exceeds total price");

        c.advancePaid += msg.value;

        emit AdvancePaid(_id, msg.value);
    }

    // -----------------------------
    // FARMER MARKS DELIVERY
    // -----------------------------
    function markDelivered(uint256 _id) public validContract(_id) {

        ContractDetails storage c = contracts[_id];

        require(msg.sender == c.farmer, "Only farmer");
        require(c.status == Status.Accepted, "Invalid status");

        c.status = Status.Delivered;

        emit CropDelivered(_id);
    }

    // -----------------------------
    // BUYER RELEASES PAYMENT
    // -----------------------------
    function releasePayment(uint256 _id) public payable validContract(_id) {

        ContractDetails storage c = contracts[_id];

        require(msg.sender == c.buyer, "Only buyer");
        require(c.status == Status.Delivered, "Crop not delivered");

        uint256 remainingPayment = c.price - c.advancePaid;

        require(msg.value == remainingPayment, "Incorrect remaining payment");

        uint256 totalPayment = c.advancePaid + msg.value;

        (bool success, ) = payable(c.farmer).call{value: totalPayment}("");
        require(success, "Transfer failed");

        c.status = Status.Completed;

        emit PaymentReleased(_id, totalPayment);
    }
}