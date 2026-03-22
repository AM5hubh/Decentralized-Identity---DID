// SPDX-License-Identifier: MIT
pragma solidity ^0.8.21;

import "./UserStorage.sol";

contract AuthorityManager is UserStorage {

    event AuthorityRegistered(address authority);
    event AuthorityVerified(address authority);

    address public admin;

    constructor() {
        admin = msg.sender;
    }

    modifier onlyAdmin() {
        require(msg.sender == admin, "E2");
        _;
    }

    function registerAuthority(
        string memory _name,
        string memory _dob,
        string memory _gender,
        string memory _physicalAddress,
        string memory _mobileNumber
    ) external {
        require(!users[msg.sender].exists, "E1");

        users[msg.sender] = UserData({
            name: _name,
            dob: _dob,
            gender: _gender,
            physicalAddress: _physicalAddress,
            mobileNumber: _mobileNumber,
            role: Role.Authority,
            isVerified: false,
            exists: true
        });

        userList.push(msg.sender);
        emit AuthorityRegistered(msg.sender);
    }

    function verifyAuthority(address _authority) external onlyAdmin {
        require(users[_authority].role == Role.Authority, "E3");
        users[_authority].isVerified = true;
        emit AuthorityVerified(_authority);
    }

    function updateAuthorityDetails(
        string memory _department,
        string memory _location
    ) external {
        require(users[msg.sender].role == Role.Authority, "E3");
        authorityDepartment[msg.sender] = _department;
        authorityLocation[msg.sender] = _location;
    }
}