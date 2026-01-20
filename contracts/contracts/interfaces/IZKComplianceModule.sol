// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

interface IZKComplianceModule {
    function isAddressAuthorized(address user) external view returns (bool);
}
