// SPDX-License-Identifier: MIT
pragma solidity ^0.8.21;

contract UserStorage {

    enum Role { None, User, Authority, Verifier, Admin }
    enum CertificateType { Income }

    struct UserData {
        string name;
        string dob;
        string gender;
        string physicalAddress;
        string mobileNumber;
        Role role;
        bool isVerified;
        bool exists;
    }

    struct Certificate {
        address userAddress;
        bytes32 certificateId;
        string issuanceDate;
        string ipfsHash;
        CertificateType certificateType;
        bool isVerified;
        uint256 timestamp;
        string metadata;
    }

    mapping(address => UserData) public users;
    mapping(address => Certificate[]) public certificates;
    mapping(address => string) public authorityDepartment;
    mapping(address => string) public authorityLocation;

    address[] public userList;
}