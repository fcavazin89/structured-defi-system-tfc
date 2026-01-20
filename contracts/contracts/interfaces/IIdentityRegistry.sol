// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

interface IIdentityRegistry {
    function isVerified(address _userAddress) external view returns (bool);
    function hasClaim(address _userAddress, uint256 _claimTopic) external view returns (bool);
    function getClaims(address identity) external view returns (uint256[] memory);
    function getRequiredClaims(address _token) external view returns (uint256[] memory);
    function revokeClaims(address user, uint256[] calldata claims) external;
    function isIdentityAuthorized(bytes32 identityCommitment) external view returns (bool);
}
