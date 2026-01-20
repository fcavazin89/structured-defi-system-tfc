// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/structs/EnumerableSet.sol";

/**
 * @title IdentityRegistry
 * @dev Registro de identidades compatível com o padrão ERC-3643 (T-REX)
 * Implementa sistema de credenciais verificáveis e revogação
 */
contract IdentityRegistry is Ownable {
    using EnumerableSet for EnumerableSet.AddressSet;
    using EnumerableSet for EnumerableSet.UintSet;
    
    // Conjunto de endereços verificados
    EnumerableSet.AddressSet private _verifiedAddresses;
    
    // Mapa de endereços para seus claims
    mapping(address => EnumerableSet.UintSet) private _addressClaims;
    
    // Mapa de tipos de claims para descrições
    mapping(uint256 => string) private _claimTypes;
    
    // Endereço do controlador (Legal Nexus/ZKComplianceModule)
    address public controller;
    
    // Estados
    bool public isFrozen;
    
    // Eventos
    event IdentityRegistered(address indexed identity, address indexed registeredBy);
    event IdentityRemoved(address indexed identity, address indexed removedBy);
    event ClaimAdded(address indexed identity, uint256 indexed claimType, address indexed addedBy);
    event ClaimRemoved(address indexed identity, uint256 indexed claimType, address indexed removedBy);
    event ClaimTypeRegistered(uint256 indexed claimType, string description);
    event RegistryFrozen(address indexed freezer);
    event RegistryUnfrozen(address indexed unfreezer);
    
    modifier onlyController() {
        require(msg.sender == controller, "IdentityRegistry: Caller is not the controller");
        _;
    }
    
    modifier whenNotFrozen() {
        require(!isFrozen, "IdentityRegistry: Registry is frozen");
        _;
    }
    
    constructor(address _controller) Ownable(msg.sender) {
        controller = _controller;
        isFrozen = false;
        
        // Registra tipos de claims padrão
        _registerClaimType(1, "Accredited Investor");
        _registerClaimType(2, "Brazilian Resident");
        _registerClaimType(3, "KYC Verified");
        _registerClaimType(4, "AML Cleared");
        _registerClaimType(5, "Professional Investor");
    }
    
    function registerIdentity(address identity) external onlyController whenNotFrozen {
        require(!_verifiedAddresses.contains(identity), "IdentityRegistry: Identity already registered");
        _verifiedAddresses.add(identity);
        emit IdentityRegistered(identity, msg.sender);
    }
    
    function removeIdentity(address identity) external onlyController whenNotFrozen {
        require(_verifiedAddresses.contains(identity), "IdentityRegistry: Identity not registered");
        _verifiedAddresses.remove(identity);
        
        // Remove todos os claims associados
        uint256[] memory claimTypes = _addressClaims[identity].values();
        for (uint256 i = 0; i < claimTypes.length; i++) {
            _addressClaims[identity].remove(claimTypes[i]);
        }
        
        emit IdentityRemoved(identity, msg.sender);
    }
    
    function addClaim(address identity, uint256 claimType) external onlyController whenNotFrozen {
        require(_verifiedAddresses.contains(identity), "IdentityRegistry: Identity not registered");
        require(bytes(_claimTypes[claimType]).length > 0, "IdentityRegistry: Claim type not registered");
        _addressClaims[identity].add(claimType);
        emit ClaimAdded(identity, claimType, msg.sender);
    }
    
    function removeClaim(address identity, uint256 claimType) external onlyController whenNotFrozen {
        require(_verifiedAddresses.contains(identity), "IdentityRegistry: Identity not registered");
        _addressClaims[identity].remove(claimType);
        emit ClaimRemoved(identity, claimType, msg.sender);
    }
    
    function getClaims(address identity) external view returns (uint256[] memory) {
        return _addressClaims[identity].values();
    }
    
    function hasClaim(address identity, uint256 claimType) external view returns (bool) {
        return _addressClaims[identity].contains(claimType);
    }
    
    function isVerified(address identity) external view returns (bool) {
        return _verifiedAddresses.contains(identity);
    }
    
    function getClaimTypes() external view returns (uint256[] memory, string[] memory) {
        // Return hardcoded claim types since we have a fixed set
        uint256 maxClaimType = 5; // Maximum claim type ID we've registered
        uint256 count = 0;
        
        // First pass: count valid claim types
        for (uint256 i = 1; i <= maxClaimType; i++) {
            if (bytes(_claimTypes[i]).length > 0) {
                count++;
            }
        }
        
        // Second pass: populate arrays
        uint256[] memory claimTypeIds = new uint256[](count);
        string[] memory claimTypeDescriptions = new string[](count);
        uint256 index = 0;
        
        for (uint256 i = 1; i <= maxClaimType; i++) {
            if (bytes(_claimTypes[i]).length > 0) {
                claimTypeIds[index] = i;
                claimTypeDescriptions[index] = _claimTypes[i];
                index++;
            }
        }
        
        return (claimTypeIds, claimTypeDescriptions);
    }
    
    function freeze() external onlyOwner {
        isFrozen = true;
        emit RegistryFrozen(msg.sender);
    }
    
    function unfreeze() external onlyOwner {
        isFrozen = false;
        emit RegistryUnfrozen(msg.sender);
    }
    
    function _registerClaimType(uint256 claimType, string memory description) private {
        _claimTypes[claimType] = description;
        emit ClaimTypeRegistered(claimType, description);
    }
}
