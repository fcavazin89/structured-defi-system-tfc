// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "@openzeppelin/contracts/access/Ownable.sol";
import "../interfaces/IZKVerifier.sol";
import "../interfaces/IZKOracle.sol";
// SafeMath not needed - Solidity 0.8+ has built-in overflow protection

/**
 * @title PayoffEngine
 * @dev Motor de cálculo de payoffs para produtos estruturados
 * Suporta cálculos para Debêntures, COEs e outros produtos híbridos
 */
contract PayoffEngine is Ownable {

    
    // Tipos de produto estruturado
    enum StructuredProductType {
        FIXED_INCOME,       // Renda Fixa (Debêntures)
        EQUITY_LINKED,      // Vinculado a Ações (COEs simples)
        BARRIER_OPTION,     // Opção com Barreira (COEs complexos)
        HYBRID              // Híbrido (múltiplos componentes)
    }
    
    // Parâmetros para opções com barreira
    struct BarrierOptionParams {
        uint256 strikePrice;
        uint256 barrierLevel;
        bool isKnockIn;
        bool isUpAndOut;
    }
    
    // Parâmetros do produto estruturado
    struct ProductParams {
        bytes32 productId;
        address oracleAddress;
        uint256 principal;
        uint256 couponRate;
        uint256 participationRate;
        uint256 cap;
        uint256 floor;
        BarrierOptionParams barrierOption;
        StructuredProductType productType;
    }
    
    // Mapping de parâmetros por productId
    mapping(bytes32 => ProductParams) public productParams;
    
    // Último timestamp de liquidação por productId
    mapping(bytes32 => uint256) public lastSettlementTime;
    
    // Verificador ZK para oráculos
    IZKOracle public zkOracleVerifier;
    
    // Controlador (Legal Nexus)
    address public controller;
    
    // Modo de emergência
    bool public isEmergencyMode;
    
    // Eventos
    event ProductRegistered(bytes32 indexed productId, address indexed registeredBy);
    event PayoffCalculated(bytes32 indexed productId, address indexed recipient, uint256 amount);
    event EmergencyModeActivated(address indexed caller, string reason);
    event EmergencyModeDeactivated(address indexed caller);
    
    modifier onlyController() {
        require(msg.sender == controller, "PayoffEngine: Caller is not the controller");
        _;
    }
    
    modifier whenNotEmergency() {
        require(!isEmergencyMode, "PayoffEngine: Protocol is in emergency mode");
        _;
    }
    
    constructor(address _zkOracleVerifier, address _controller) Ownable(msg.sender) {
        zkOracleVerifier = IZKOracle(_zkOracleVerifier);
        controller = _controller;
        isEmergencyMode = false;
    }
    
    /**
     * @dev Registra um novo produto estruturado
     * @param params Parâmetros do produto
     */
    function registerProduct(ProductParams calldata params) external onlyController {
        require(productParams[params.productId].principal == 0, "PayoffEngine: Product already registered");
        productParams[params.productId] = params;
        emit ProductRegistered(params.productId, msg.sender);
    }
    
    /**
     * @dev Calcula o payoff para um produto específico
     * @param productId ID do produto
     * @param recipient Endereço do destinatário
     */
    function calculatePayoff(bytes32 productId, address recipient) external whenNotEmergency {
        ProductParams storage params = productParams[productId];
        require(params.principal > 0, "PayoffEngine: Product not registered");
        
        // Obtém o preço do ativo subjacente via oráculo
        uint256 underlyingPrice = _getUnderlyingPrice(params.oracleAddress, productId);
        
        // Calcula o payoff baseado no tipo de produto
        uint256 payoffAmount;
        
        if (params.productType == StructuredProductType.BARRIER_OPTION) {
            // Produto com opção de barreira (ex: COE)
            payoffAmount = _calculateBarrierOptionPayoff(
                params, 
                underlyingPrice,
                block.timestamp
            );
        } else if (params.productType == StructuredProductType.FIXED_INCOME) {
            // Produto de renda fixa simples (ex: Debênture)
            payoffAmount = _calculateFixedIncomePayoff(
                params,
                block.timestamp
            );
        } else if (params.productType == StructuredProductType.EQUITY_LINKED) {
            // Produto vinculado a ações
            payoffAmount = _calculateEquityLinkedPayoff(
                params,
                underlyingPrice,
                block.timestamp
            );
        } else {
            // Produto híbrido
            payoffAmount = _calculateHybridPayoff(
                params,
                underlyingPrice,
                block.timestamp
            );
        }
        
        lastSettlementTime[productId] = block.timestamp;
        
        emit PayoffCalculated(productId, recipient, payoffAmount);
        
        // Chama função de distribuição no contrato de token
        // IToken(params.tokenAddress).distributePayoff(recipient, payoffAmount);
    }
    
    function _getUnderlyingPrice(address /*oracleAddress*/, bytes32 productId) internal view returns (uint256) {
        // Obtém o preço através do oráculo com ZK-proof
        (uint256 price, bool isValid) = zkOracleVerifier.getPriceWithProof(productId, block.timestamp);
        require(isValid, "PayoffEngine: Invalid oracle price");
        return price;
    }

    function _calculateEquityLinkedPayoff(ProductParams storage params, uint256 underlyingPrice, uint256 timestamp) internal view returns (uint256) {
        // Simple Equity Linked Payoff Logic for placeholder
        uint256 perf = (underlyingPrice * params.participationRate) / 100;
        if(perf > params.cap) perf = params.cap;
        return (params.principal * perf) / 100;
    }

    function _calculateHybridPayoff(ProductParams storage params, uint256 underlyingPrice, uint256 timestamp) internal view returns (uint256) {
        // Hybrid logic placeholder
        return 0;
    }
    
    function _calculateFixedIncomePayoff(ProductParams storage params, uint256 timestamp) internal view returns (uint256) {
        uint256 lastSettlement = lastSettlementTime[params.productId];
        if (lastSettlement == 0) lastSettlement = block.timestamp - 30 days; // Primeiro período
        
        // Calcula dias desde o último settlement
        uint256 daysSinceLastSettlement = (timestamp - lastSettlement) / 1 days;
        
        // Calcula cupom proporcional aos dias
        uint256 yearlyRate = params.couponRate;
        uint256 couponAmount = (params.principal * yearlyRate * daysSinceLastSettlement) / (100 * 365);
        
        return couponAmount;
    }
    
    function _calculateBarrierOptionPayoff(
        ProductParams storage params,
        uint256 underlyingPrice,
        uint256 timestamp
    ) internal view returns (uint256) {
        // Verifica se a barreira foi atingida usando dados do oráculo
        bool barrierHit = _checkBarrierHit(params.oracleAddress, params.productId, params.barrierOption);
        
        uint256 basePayoff;
        
        if (params.barrierOption.isKnockIn) {
            // Knock-in: só ativa se a barreira for atingida
            basePayoff = barrierHit ? ((underlyingPrice - params.barrierOption.strikePrice) * params.participationRate / 100) : 0;
        } else {
            // Knock-out: se a barreira for atingida, o payoff é zero
            basePayoff = barrierHit ? 0 : ((underlyingPrice - params.barrierOption.strikePrice) * params.participationRate / 100);
        }
        
        // Aplica cap e floor
        if (basePayoff > params.cap) basePayoff = params.cap;
        if (basePayoff < params.floor) basePayoff = params.floor;
        
        return (params.principal * basePayoff) / 100;
    }
    
    function _checkBarrierHit(address /*oracleAddress*/, bytes32 /*productId*/, BarrierOptionParams memory barrier) internal view returns (bool) {
        // Verifica se a barreira foi atingida através do oráculo
        return zkOracleVerifier.checkBarrierHitWithProof(
            bytes32(0), // Placeholder logic as assetId
            barrier.barrierLevel, 
            barrier.isUpAndOut, 
            barrier.isKnockIn
        );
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
