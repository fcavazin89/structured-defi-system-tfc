// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "../interfaces/IIdentityRegistry.sol";

contract IdentityRegistry is IIdentityRegistry {
    mapping(address => bool) private _verifiedUsers; // KYC status
    mapping(address => mapping(uint256 => bool)) private _userClaims; // Specific claims (e.g., Accredited Investor)
    mapping(address => uint256[]) private _userClaimsList; // List of claims per user
    mapping(address => uint256[]) private _tokenRequiredClaims; // Required claims per token
    mapping(bytes32 => bool) private _authorizedIdentities; // ZK identity commitments
    address public admin;

    event IdentityVerified(address indexed user);
    event IdentityRemoved(address indexed user);
    event ClaimAdded(address indexed user, uint256 indexed claimTopic);
    event ClaimRemoved(address indexed user, uint256 indexed claimTopic);
    event IdentityCommitmentAuthorized(bytes32 indexed identityCommitment);
    event IdentityCommitmentRevoked(bytes32 indexed identityCommitment);

    constructor() {
        admin = msg.sender;
    }

    modifier onlyAdmin() {
        require(msg.sender == admin, "Caller is not admin");
        _;
    }

    function isVerified(address _userAddress) external view override returns (bool) {
        return _verifiedUsers[_userAddress];
    }

    function hasClaim(address _userAddress, uint256 _claimTopic) external view override returns (bool) {
        return _userClaims[_userAddress][_claimTopic];
    }

    function getClaims(address identity) external view override returns (uint256[] memory) {
        return _userClaimsList[identity];
    }

    function getRequiredClaims(address _token) external view override returns (uint256[] memory) {
        return _tokenRequiredClaims[_token];
    }

    function revokeClaims(address user, uint256[] calldata claims) external override onlyAdmin {
        for (uint256 i = 0; i < claims.length; i++) {
            _userClaims[user][claims[i]] = false;
            emit ClaimRemoved(user, claims[i]);
        }
        // Note: Does not remove from _userClaimsList for gas efficiency
    }

    function isIdentityAuthorized(bytes32 identityCommitment) external view override returns (bool) {
        return _authorizedIdentities[identityCommitment];
    }

    // --- Admin Functions ---

    function registerIdentity(address _userAddress) external onlyAdmin {
        _verifiedUsers[_userAddress] = true;
        emit IdentityVerified(_userAddress);
    }

    function removeIdentity(address _userAddress) external onlyAdmin {
        _verifiedUsers[_userAddress] = false;
        emit IdentityRemoved(_userAddress);
    }

    function addClaim(address _userAddress, uint256 _claimTopic) external onlyAdmin {
        _userClaims[_userAddress][_claimTopic] = true;
        _userClaimsList[_userAddress].push(_claimTopic);
        emit ClaimAdded(_userAddress, _claimTopic);
    }

    function removeClaim(address _userAddress, uint256 _claimTopic) external onlyAdmin {
        _userClaims[_userAddress][_claimTopic] = false;
        emit ClaimRemoved(_userAddress, _claimTopic);
    }

    function setRequiredClaims(address _token, uint256[] calldata _claims) external onlyAdmin {
        _tokenRequiredClaims[_token] = _claims;
    }

    function authorizeIdentityCommitment(bytes32 identityCommitment) external onlyAdmin {
        _authorizedIdentities[identityCommitment] = true;
        emit IdentityCommitmentAuthorized(identityCommitment);
    }

    function revokeIdentityCommitment(bytes32 identityCommitment) external onlyAdmin {
        _authorizedIdentities[identityCommitment] = false;
        emit IdentityCommitmentRevoked(identityCommitment);
    }
}
