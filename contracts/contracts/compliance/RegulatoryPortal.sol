// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/Strings.sol";
import "../interfaces/IIdentityRegistry.sol";
import "../interfaces/IZKComplianceModule.sol";

/**
 * @title RegulatoryPortal
 * @dev Portal para acesso regulatório com níveis hierárquicos de permissão
 */
contract RegulatoryPortal is Ownable {
    IIdentityRegistry public identityRegistry;
    IZKComplianceModule public zkComplianceModule;
    
    mapping(address => bool) public authorizedRegulators;
    mapping(address => uint8) public regulatorAccessLevel;
    mapping(bytes32 => ViewKey) public viewKeys;
    
    struct ViewKey {
        address regulator;
        uint256 validFrom;
        uint256 validTo;
        bytes32 judicialOrderId;
        bool isActive;
    }
    
    address public controller;
    bool public isEmergencyMode;
    
    struct AggregatedMarketData {
        uint256 totalVolume;
        uint256 uniqueParticipants;
        uint256 volatilityIndex;
        RiskMetrics riskMetrics;
    }
    
    struct RiskMetrics {
        uint256 var95;           
        uint256 liquidityRisk;   
        uint256 concentrationRisk; 
    }
    
    struct InvestigationData {
        bytes32 judicialOrderId;
        bytes32[] transactions;
        uint256 accessTime;
        address authorizedBy;
    }

    event RegulatorAuthorized(address indexed regulator, uint8 accessLevel, address indexed authorizedBy);
    event RegulatorAccessRevoked(address indexed regulator, address indexed revokedBy);
    event ViewKeyCreated(bytes32 indexed viewKeyId, address indexed regulator, bytes32 judicialOrderId);
    event ViewKeyRevoked(bytes32 indexed viewKeyId, address indexed revokedBy);
    event EmergencyModeActivated(address indexed caller, string reason);
    event EmergencyModeDeactivated(address indexed caller);
    
    modifier onlyController() {
        require(msg.sender == controller, "RegulatoryPortal: Caller is not the controller");
        _;
    }
    
    modifier onlyAuthorizedRegulator() {
        require(authorizedRegulators[msg.sender], "RegulatoryPortal: Caller is not an authorized regulator");
        _;
    }
    
    modifier hasAccessLevel(uint8 requiredLevel) {
        require(regulatorAccessLevel[msg.sender] >= requiredLevel, 
            string(abi.encodePacked("RegulatoryPortal: Insufficient access level")));
        _;
    }
    
    modifier whenNotEmergency() {
        require(!isEmergencyMode, "RegulatoryPortal: Protocol is in emergency mode");
        _;
    }
    
    constructor(
        address _identityRegistry,
        address _zkComplianceModule,
        address _controller
    ) Ownable(msg.sender) {
        identityRegistry = IIdentityRegistry(_identityRegistry);
        zkComplianceModule = IZKComplianceModule(_zkComplianceModule);
        controller = _controller;
        isEmergencyMode = false;
    }
    
    function authorizeRegulator(address regulator, uint8 accessLevel) external onlyController {
        require(accessLevel == 1 || accessLevel == 2, "RegulatoryPortal: Invalid access level");
        require(identityRegistry.isVerified(regulator), "RegulatoryPortal: Regulator not verified");
        
        authorizedRegulators[regulator] = true;
        regulatorAccessLevel[regulator] = accessLevel;
        emit RegulatorAuthorized(regulator, accessLevel, msg.sender);
    }
    
    function revokeRegulatorAccess(address regulator) external onlyController {
        authorizedRegulators[regulator] = false;
        regulatorAccessLevel[regulator] = 0;
        emit RegulatorAccessRevoked(regulator, msg.sender);
    }
    
    function createViewKey(
        bytes32 judicialOrderId,
        uint256 validFrom,
        uint256 validTo
    ) external onlyController returns (bytes32) {
        bytes32 viewKeyId = keccak256(abi.encodePacked(judicialOrderId, validFrom, validTo, block.timestamp));
        
        viewKeys[viewKeyId] = ViewKey({
            regulator: msg.sender,
            validFrom: validFrom,
            validTo: validTo,
            judicialOrderId: judicialOrderId,
            isActive: true
        });
        
        emit ViewKeyCreated(viewKeyId, msg.sender, judicialOrderId);
        return viewKeyId;
    }
    
    function revokeViewKey(bytes32 viewKeyId) external onlyController {
        require(viewKeys[viewKeyId].isActive, "RegulatoryPortal: View key already revoked");
        viewKeys[viewKeyId].isActive = false;
        emit ViewKeyRevoked(viewKeyId, msg.sender);
    }
    
    function getTier1Data(
        uint256 /*startDate*/,
        uint256 /*endDate*/
    ) external view onlyAuthorizedRegulator hasAccessLevel(1) returns (AggregatedMarketData memory) {
        return AggregatedMarketData({
            totalVolume: 1000000,
            uniqueParticipants: 500,
            volatilityIndex: 15,
            riskMetrics: RiskMetrics({
                var95: 5,
                liquidityRisk: 3,
                concentrationRisk: 2
            })
        });
    }
    
    function getTier2Data(
        bytes32 viewKeyId,
        bytes32[] calldata transactionIds
    ) external view onlyAuthorizedRegulator hasAccessLevel(2) whenNotEmergency returns (InvestigationData memory) {
        ViewKey storage vk = viewKeys[viewKeyId];
        require(vk.isActive, "RegulatoryPortal: View key is not active");
        require(vk.regulator == msg.sender, "RegulatoryPortal: View key not owned by caller");
        require(block.timestamp >= vk.validFrom && block.timestamp <= vk.validTo, "RegulatoryPortal: View key not valid");
        
        return InvestigationData({
            judicialOrderId: vk.judicialOrderId,
            transactions: transactionIds,
            accessTime: block.timestamp,
            authorizedBy: vk.regulator
        });
    }
    
    function activateEmergencyMode(string memory reason) external onlyOwner {
        isEmergencyMode = true;
        emit EmergencyModeActivated(msg.sender, reason);
    }
    
    function deactivateEmergencyMode() external onlyOwner {
        isEmergencyMode = false;
        emit EmergencyModeDeactivated(msg.sender);
    }
}
