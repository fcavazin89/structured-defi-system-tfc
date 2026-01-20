// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

interface IERC3643 {
    function setIdentityRegistry(address _identityRegistry) external;
    function setCompliance(address _compliance) external;
    function isVerified(address _addr) external view returns (bool);
}
