// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "../interfaces/IZKVerifier.sol";

/**
 * @title MockZKVerifier
 * @dev Mock ZK verifier for testing - always returns true for proof verification
 * WARNING: For testing only! In production, use a real ZK verifier circuit
 */
contract MockZKVerifier is IZKVerifier {
    bool public verificationResult = true;
    
    function setVerificationResult(bool _result) external {
        verificationResult = _result;
    }
    
    function verifyProof(
        uint256[2] calldata /*a*/,
        uint256[2][2] calldata /*b*/,
        uint256[2] calldata /*c*/,
        uint256[4] calldata /*input*/
    ) external view override returns (bool) {
        return verificationResult;
    }
}
