// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

interface IClaimTopicsRegistry {
    function getRequiredClaims(address _token) external view returns (uint256[] memory);
}
