// SPDX-License-Identifier: MIT
pragma solidity ^0.8.21;

interface IUserManager {
    function registerUser(
        string calldata,
        string calldata,
        string calldata,
        string calldata,
        string calldata
    ) external;

    function updateUserProfile(
        string calldata,
        string calldata,
        string calldata,
        string calldata,
        string calldata
    ) external;

    function users(
        address
    )
        external
        view
        returns (
            string memory,
            string memory,
            string memory,
            string memory,
            string memory,
            uint8,
            bool,
            bool
        );
}

interface IAuthorityManager {
    function registerAuthority(
        string calldata,
        string calldata,
        string calldata,
        string calldata,
        string calldata
    ) external;

    function updateAuthorityDetails(string calldata, string calldata) external;

    function verifyAuthority(address) external;

    function authorityDepartment(address) external view returns (string memory);

    function authorityLocation(address) external view returns (string memory);
}

interface ICertificateManager {
    function uploadCertificate(
        string calldata,
        string calldata,
        string calldata,
        string calldata
    ) external;

    function approve(address, string calldata) external;

    function reject(address, string calldata, string calldata) external;

    function userCertificates(
        address,
        uint256
    )
        external
        view
        returns (
            address,
            string memory,
            string memory,
            string memory,
            uint8,
            bool,
            uint256,
            string memory
        );

    function getUserCertificatesCount(address) external view returns (uint256);
}

/**
 * @title UserRegistry Facade
 * @notice Unifies access to UserManager, AuthorityManager, CertificateManager
 */
contract UserRegistryFacade {
    address public admin;

    IUserManager public userManager;
    IAuthorityManager public authorityManager;
    ICertificateManager public certificateManager;

    modifier onlyAdmin() {
        require(msg.sender == admin, "NOT_ADMIN");
        _;
    }

    constructor(
        address _userManager,
        address _authorityManager,
        address _certificateManager
    ) {
        admin = msg.sender;
        userManager = IUserManager(_userManager);
        authorityManager = IAuthorityManager(_authorityManager);
        certificateManager = ICertificateManager(_certificateManager);
    }

    // ============ Admin Setters ============
    function setUserManager(address addr) external onlyAdmin {
        userManager = IUserManager(addr);
    }

    function setAuthorityManager(address addr) external onlyAdmin {
        authorityManager = IAuthorityManager(addr);
    }

    function setCertificateManager(address addr) external onlyAdmin {
        certificateManager = ICertificateManager(addr);
    }

    // ============ User Functions ============
    function registerUser(
        string calldata a,
        string calldata b,
        string calldata c,
        string calldata d,
        string calldata e
    ) external {
        userManager.registerUser(a, b, c, d, e);
    }

    function updateUserProfile(
        string calldata a,
        string calldata b,
        string calldata c,
        string calldata d,
        string calldata e
    ) external {
        userManager.updateUserProfile(a, b, c, d, e);
    }

    // ============ Authority Functions ============
    function registerAuthority(
        string calldata a,
        string calldata b,
        string calldata c,
        string calldata d,
        string calldata e
    ) external {
        authorityManager.registerAuthority(a, b, c, d, e);
    }

    function updateAuthorityDetails(
        string calldata dept,
        string calldata loc
    ) external {
        authorityManager.updateAuthorityDetails(dept, loc);
    }

    function verifyAuthority(address user) external onlyAdmin {
        authorityManager.verifyAuthority(user);
    }

    // ============ Certificate Functions ============
    function uploadCertificate(
        string calldata id,
        string calldata date,
        string calldata ipfs,
        string calldata meta
    ) external {
        certificateManager.uploadCertificate(id, date, ipfs, meta);
    }

    function approveCertificate(
        address user,
        string calldata id
    ) external onlyAdmin {
        certificateManager.approve(user, id);
    }

    function rejectCertificate(
        address user,
        string calldata id,
        string calldata reason
    ) external onlyAdmin {
        certificateManager.reject(user, id, reason);
    }

    // ============ Views ============

    /// @dev returns user tuple exactly as stored in the manager
    function getUserData(
        address user
    )
        external
        view
        returns (
            string memory,
            string memory,
            string memory,
            string memory,
            string memory,
            uint8,
            bool,
            bool
        )
    {
        return userManager.users(user);
    }

    /// @dev returns all certificates of a user
    function getUserCertificates(
        address user
    )
        external
        view
        returns (
            address[] memory,
            string[] memory,
            string[] memory,
            string[] memory,
            uint8[] memory,
            bool[] memory,
            uint256[] memory,
            string[] memory
        )
    {
        uint256 count = certificateManager.getUserCertificatesCount(user);

        address[] memory addrs = new address[](count);
        string[] memory ids = new string[](count);
        string[] memory dates = new string[](count);
        string[] memory ipfsHashes = new string[](count);
        uint8[] memory typesArr = new uint8[](count);
        bool[] memory verifiedArr = new bool[](count);
        uint256[] memory timestamps = new uint256[](count);
        string[] memory metadataArr = new string[](count);

        for (uint256 i; i < count; i++) {
            (
                addrs[i],
                ids[i],
                dates[i],
                ipfsHashes[i],
                typesArr[i],
                verifiedArr[i],
                timestamps[i],
                metadataArr[i]
            ) = certificateManager.userCertificates(user, i);
        }

        return (
            addrs,
            ids,
            dates,
            ipfsHashes,
            typesArr,
            verifiedArr,
            timestamps,
            metadataArr
        );
    }

    function getAuthorityInfo(
        address auth
    ) external view returns (string memory, string memory, bool) {
        (, , , , , , bool isVerified, bool exists) = userManager.users(auth);

        if (!exists) {
            return ("", "", false);
        }

        return (
            authorityManager.authorityDepartment(auth),
            authorityManager.authorityLocation(auth),
            isVerified
        );
    }
}
