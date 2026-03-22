// SPDX-License-Identifier: MIT
pragma solidity ^0.8.21;

import "./UserManager.sol";
import "./AuthorityManager.sol";
import "./CertificateManager.sol";

contract UserRegistry {
    UserManager public userManager;
    AuthorityManager public authorityManager;
    CertificateManager public certificateManager;

    constructor() {
        userManager = new UserManager();
        authorityManager = new AuthorityManager();
        certificateManager = new CertificateManager();
    }
}
