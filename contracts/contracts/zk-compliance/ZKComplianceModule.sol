// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "./IVerifier.sol";

contract ZKComplianceModule {
    IVerifier public verifier;
    mapping(bytes32 => bool) public authorizedIdentities;
    address public admin;

    event IdentityAuthorized(bytes32 indexed identityCommitment);
    event IdentityRevoked(bytes32 indexed identityCommitment);
    event VerifierUpdated(address indexed newVerifier);

    constructor(address _verifierAddress) {
        verifier = IVerifier(_verifierAddress);
        admin = msg.sender;
    }

    modifier onlyAdmin() {
        require(msg.sender == admin, "Caller is not admin");
        _;
    }

    function updateVerifier(address _newVerifier) external onlyAdmin {
        verifier = IVerifier(_newVerifier);
        emit VerifierUpdated(_newVerifier);
    }

    function authorizeIdentity(bytes32 identityCommitment) public onlyAdmin {
        authorizedIdentities[identityCommitment] = true;
        emit IdentityAuthorized(identityCommitment);
    }

    function revokeIdentity(bytes32 identityCommitment) public onlyAdmin {
        authorizedIdentities[identityCommitment] = false;
        emit IdentityRevoked(identityCommitment);
    }

    function verifyCompliance(
        uint256[2] calldata a,
        uint256[2][2] calldata b,
        uint256[2] calldata c,
        uint256[4] calldata input
    ) public view returns (bool) {
        // Verify the ZK proof
        bool isValidProof = verifier.verifyProof(a, b, c, input);
        if (!isValidProof) {
            return false;
        }

        // Check if the identity commitment (assumed to be the first public input) is authorized
        bytes32 identityCommitment = bytes32(input[0]);
        return authorizedIdentities[identityCommitment];
    }
}
