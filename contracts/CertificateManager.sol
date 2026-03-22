// SPDX-License-Identifier: MIT
pragma solidity ^0.8.21;

import "./UserStorage.sol";

contract CertificateManager is UserStorage {

    event CertificateUploaded(address user, bytes32 id);
    event CertificateApproved(address user, bytes32 id);
    event CertificateRejected(address user, bytes32 id);

    modifier onlyUser() {
        require(users[msg.sender].exists, "E1");
        _;
    }

    modifier onlyAuthority() {
        require(users[msg.sender].role == Role.Authority, "E3");
        _;
    }

    function uploadCertificate(
        bytes32 _certificateId,
        string memory _issuanceDate,
        string memory _ipfsHash,
        string memory _metadata
    ) external onlyUser {
        certificates[msg.sender].push(
            Certificate({
                userAddress: msg.sender,
                certificateId: _certificateId,
                issuanceDate: _issuanceDate,
                ipfsHash: _ipfsHash,
                certificateType: CertificateType.Income,
                isVerified: false,
                timestamp: block.timestamp,
                metadata: _metadata
            })
        );

        emit CertificateUploaded(msg.sender, _certificateId);
    }

    function approve(bytes32 _certificateId, address _user) external onlyAuthority {
        emit CertificateApproved(_user, _certificateId);
    }

    function reject(bytes32 _certificateId, address _user) external onlyAuthority {
        emit CertificateRejected(_user, _certificateId);
    }
}