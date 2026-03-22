// SPDX-License-Identifier: MIT
pragma solidity ^0.8.21;

import "./UserStorage.sol";

contract UserManager is UserStorage {

    event UserRegistered(address indexed user, Role role);
    event UserUpdated(address indexed user);

    function registerUser(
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
            role: Role.User,
            isVerified: true,
            exists: true
        });

        userList.push(msg.sender);

        emit UserRegistered(msg.sender, Role.User);
    }

    function updateUserProfile(
        string memory _name,
        string memory _dob,
        string memory _gender,
        string memory _physicalAddress,
        string memory _mobileNumber
    ) external {
        require(users[msg.sender].exists, "E1");

        UserData storage u = users[msg.sender];
        u.name = _name;
        u.dob = _dob;
        u.gender = _gender;
        u.physicalAddress = _physicalAddress;
        u.mobileNumber = _mobileNumber;

        emit UserUpdated(msg.sender);
    }
}