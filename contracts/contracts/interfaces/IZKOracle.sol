// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

interface IZKOracle {
    function getPriceWithProof(bytes32 assetId, uint256 timestamp) external view returns (uint256 price, bool isValid);
    function checkBarrierHitWithProof(
        bytes32 assetId,
        uint256 barrierLevel,
        bool isUpAndOut,
        bool isKnockIn
    ) external view returns (bool isHit);
}
