// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "../interfaces/IClaimTopicsRegistry.sol";

contract ClaimTopicsRegistry is IClaimTopicsRegistry {
    // Mapping from token address to list of required claim topics
    mapping(address => uint256[]) private _tokenRequiredClaims;
    address public admin;

    event ClaimTopicAdded(address indexed token, uint256 indexed claimTopic);
    event ClaimTopicRemoved(address indexed token, uint256 indexed claimTopic);

    constructor() {
        admin = msg.sender;
    }

    modifier onlyAdmin() {
        require(msg.sender == admin, "Caller is not admin");
        _;
    }

    function getRequiredClaims(address _token) external view override returns (uint256[] memory) {
        return _tokenRequiredClaims[_token];
    }

    // --- Admin Functions ---

    function addRequiredClaim(address _token, uint256 _claimTopic) external onlyAdmin {
        _tokenRequiredClaims[_token].push(_claimTopic);
        emit ClaimTopicAdded(_token, _claimTopic);
    }

    function removeRequiredClaim(address _token, uint256 _claimTopic) external onlyAdmin {
        // Naive removal (swap and pop) - adequate for low frequency updates
        uint256[] storage claims = _tokenRequiredClaims[_token];
        for (uint256 i = 0; i < claims.length; i++) {
            if (claims[i] == _claimTopic) {
                claims[i] = claims[claims.length - 1];
                claims.pop();
                emit ClaimTopicRemoved(_token, _claimTopic);
                break;
            }
        }
    }
}
