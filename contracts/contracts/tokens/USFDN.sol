// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/Pausable.sol";
import "@openzeppelin/contracts/utils/Strings.sol";
import "../interfaces/IIdentityRegistry.sol";
import "../interfaces/IPayoffEngine.sol";

/**
 * @title USFDN
 * @dev Token compatível com ERC-3643 para produtos estruturados tokenizados
 * Implementa controle de transferência baseado em identidade e compliance
 */
contract USFDN is ERC20, Ownable, Pausable {
    using Strings for uint256;

    // Registro de identidade para verificação de compliance
    IIdentityRegistry public identityRegistry;
    
    // Document hash para o prospecto legal
    string public documentHash;
    
    // ID do produto estruturado
    bytes32 public productId;
    
    // Classe do ativo
    enum AssetClass { DEBENTURE, ETF, COE, HYBRID }
    AssetClass public assetClass;
    
    // Metadados do produto estruturado
    struct ProductMetadata {
        address underlyingOracle;
        uint256 principal;
        uint256 participationRate;
        uint256 cap;
        uint256 floor;
        uint256 strikePrice;
        uint256 barrierLevel;
    }
    
    ProductMetadata public metadata;
    
    // Endereço do PayoffEngine
    address public payoffEngine;
    
    // Controlador (Legal Nexus)
    address public controller;
    
    // Tipos de claims requeridos para este token
    uint256[] public requiredClaims;
    
    // Eventos
    event IdentityRegistryUpdated(address indexed oldRegistry, address indexed newRegistry);
    event ProductMetadataUpdated(address indexed updater);
    event RequiredClaimsUpdated(uint256[] claims);
    
    modifier onlyController() {
        require(msg.sender == controller, "USFDN: Caller is not the controller");
        _;
    }
    
    modifier whenCompliant(address sender, address receiver) {
        _checkCompliance(sender, receiver);
        _;
    }
    
    constructor(
        string memory name,
        string memory symbol,
        bytes32 _productId,
        address _controller,
        address _identityRegistry,
        string memory _documentHash,
        AssetClass _assetClass
    ) ERC20(name, symbol) Ownable(msg.sender) {
        productId = _productId;
        controller = _controller;
        identityRegistry = IIdentityRegistry(_identityRegistry);
        documentHash = _documentHash;
        assetClass = _assetClass;
        
        // Define claims padrão para todos os tokens USFDN
        requiredClaims = new uint256[](2);
        requiredClaims[0] = 1; // Accredited Investor
        requiredClaims[1] = 3; // KYC Verified
    }
    
    function setIdentityRegistry(address _identityRegistry) external onlyOwner {
        address oldRegistry = address(identityRegistry);
        identityRegistry = IIdentityRegistry(_identityRegistry);
        emit IdentityRegistryUpdated(oldRegistry, _identityRegistry);
    }
    
    function setPayoffEngine(address _payoffEngine) external onlyOwner {
        payoffEngine = _payoffEngine;
    }
    
    function setMetadata(ProductMetadata calldata _metadata) external onlyController {
        metadata = _metadata;
        emit ProductMetadataUpdated(msg.sender);
    }
    
    function setRequiredClaims(uint256[] calldata _requiredClaims) external onlyController {
        requiredClaims = _requiredClaims;
        emit RequiredClaimsUpdated(_requiredClaims);
    }
    
    function _checkCompliance(address sender, address receiver) internal view {
        require(identityRegistry.isVerified(sender), "USFDN: Sender is not verified");
        require(identityRegistry.isVerified(receiver), "USFDN: Recipient is not verified");
        
        // Verifica se o destinatário tem todas as credenciais necessárias
        for (uint256 i = 0; i < requiredClaims.length; i++) {
            require(identityRegistry.hasClaim(receiver, requiredClaims[i]), 
                string(abi.encodePacked("USFDN: Recipient lacks claim ", Strings.toString(requiredClaims[i]))));
        }
    }
    
    function transfer(address to, uint256 amount) public override whenNotPaused whenCompliant(msg.sender, to) returns (bool) {
        return super.transfer(to, amount);
    }
    
    function transferFrom(address from, address to, uint256 amount) public override whenNotPaused whenCompliant(from, to) returns (bool) {
        return super.transferFrom(from, to, amount);
    }
    
    function mint(address to, uint256 amount) external onlyController whenNotPaused whenCompliant(msg.sender, to) {
        _mint(to, amount);
    }
    
    function burn(address account, uint256 amount) external onlyController whenNotPaused {
        _burn(account, amount);
    }
    
    function freezeAccount(address /*account*/) external onlyController {
        _pause(); // Pausa todas as transferências (Simplificação: congela tudo em vez de conta específica para demo)
    }
    
    function unfreezeAccount(address /*account*/) external onlyController {
        _unpause(); // Retoma todas as transferências
    }
    
    // Função para acionar o cálculo de payoff
    function triggerPayoffCalculation() external {
        require(payoffEngine != address(0), "USFDN: PayoffEngine not set");
        IPayoffEngine(payoffEngine).calculatePayoff(productId, msg.sender);
    }
}
