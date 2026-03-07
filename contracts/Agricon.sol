// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract Agricon {
    enum Status {
        Created,
        Accepted,
        Delivered,
        Completed
    }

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

    mapping(uint256 => ContractDetails) public contracts;
    uint256 public contractCount;

    event ContractCreated(uint256 id, address indexed buyer, address indexed farmer);
    event ContractAccepted(uint256 id);
    event AdvancePaid(uint256 id, uint256 amount);
    event CropDelivered(uint256 id);
    event PaymentReleased(uint256 id, uint256 amount);

    function createContract(
        address _farmer,
        string memory _cropName,
        uint256 _quantity,
        uint256 _price
    ) external {
        require(_farmer != address(0), "Invalid farmer");
        require(bytes(_cropName).length > 0, "Crop required");
        require(_quantity > 0, "Quantity must be > 0");
        require(_price > 0, "Price must be > 0");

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

        emit ContractCreated(contractCount, msg.sender, _farmer);
    }

    function acceptContract(uint256 _id) external {
        ContractDetails storage c = contracts[_id];
        require(c.id != 0, "Contract not found");
        require(msg.sender == c.farmer, "Only farmer can accept");
        require(c.status == Status.Created, "Not in Created state");

        c.status = Status.Accepted;
        emit ContractAccepted(_id);
    }

    function payAdvance(uint256 _id) external payable {
        ContractDetails storage c = contracts[_id];
        require(c.id != 0, "Contract not found");
        require(msg.sender == c.buyer, "Only buyer can pay");
        require(c.status == Status.Accepted, "Not in Accepted state");
        require(msg.value > 0, "Advance must be > 0");
        require(c.advancePaid == 0, "Advance already paid");
        require(msg.value < c.price, "Advance must be less than full price");

        c.advancePaid = msg.value;
        payable(c.farmer).transfer(msg.value);
        emit AdvancePaid(_id, msg.value);
    }

    function markDelivered(uint256 _id) external {
        ContractDetails storage c = contracts[_id];
        require(c.id != 0, "Contract not found");
        require(msg.sender == c.farmer, "Only farmer can mark delivered");
        require(c.status == Status.Accepted, "Not in Accepted state");
        require(c.advancePaid > 0, "Advance not paid");

        c.status = Status.Delivered;
        emit CropDelivered(_id);
    }

    function releasePayment(uint256 _id) external payable {
        ContractDetails storage c = contracts[_id];
        require(c.id != 0, "Contract not found");
        require(msg.sender == c.buyer, "Only buyer can release");
        require(c.status == Status.Delivered, "Not in Delivered state");

        uint256 remaining = c.price - c.advancePaid;
        require(msg.value == remaining, "Incorrect final payment");

        c.status = Status.Completed;
        payable(c.farmer).transfer(msg.value);
        emit PaymentReleased(_id, msg.value);
    }
}
