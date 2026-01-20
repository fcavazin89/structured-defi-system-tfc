// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "../interfaces/IERC3643.sol";
import "../interfaces/IIdentityRegistry.sol";
import "../interfaces/IClaimTopicsRegistry.sol";

contract USFDNToken is ERC20, IERC3643 {
    IIdentityRegistry public identityRegistry;
    IClaimTopicsRegistry public claimTopicsRegistry;
    address public compliance;
    address public admin;

    event IdentityRegistryUpdated(address indexed oldRegistry, address indexed newRegistry);
    event ComplianceUpdated(address indexed oldCompliance, address indexed newCompliance);

    constructor(
        string memory name,
        string memory symbol,
        address _identityRegistry,
        address _claimTopicsRegistry
    ) ERC20(name, symbol) {
        identityRegistry = IIdentityRegistry(_identityRegistry);
        claimTopicsRegistry = IClaimTopicsRegistry(_claimTopicsRegistry);
        admin = msg.sender;
    }

    modifier onlyAdmin() {
        require(msg.sender == admin, "Caller is not admin");
        _;
    }

    function setIdentityRegistry(address _identityRegistry) external override onlyAdmin {
        emit IdentityRegistryUpdated(address(identityRegistry), _identityRegistry);
        identityRegistry = IIdentityRegistry(_identityRegistry);
    }

    function setCompliance(address _compliance) external override onlyAdmin {
        emit ComplianceUpdated(compliance, _compliance);
        compliance = _compliance;
    }

    function isVerified(address _addr) public view override returns (bool) {
        return identityRegistry.isVerified(_addr);
    }

    function transfer(address to, uint256 amount) public override returns (bool) {
        require(_canTransfer(msg.sender, to, amount), "Transfer not compliant");
        return super.transfer(to, amount);
    }

    function transferFrom(address from, address to, uint256 amount) public override returns (bool) {
        require(_canTransfer(from, to, amount), "Transfer not compliant");
        return super.transferFrom(from, to, amount);
    }

    function _canTransfer(address from, address to, uint256 /*amount*/) internal view returns (bool) {
        // 1. Verify Sender
        if (!identityRegistry.isVerified(from)) return false;
        
        // 2. Verify Recipient
        if (!identityRegistry.isVerified(to)) return false;
        
        // 3. Verify Required Claims for this specific token
        uint256[] memory requiredClaims = claimTopicsRegistry.getRequiredClaims(address(this));
        for (uint256 i = 0; i < requiredClaims.length; i++) {
            if (!identityRegistry.hasClaim(to, requiredClaims[i])) {
                return false;
            }
        }

        return true;
    }
}
