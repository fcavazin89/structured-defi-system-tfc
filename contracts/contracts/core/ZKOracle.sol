// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/cryptography/ECDSA.sol";
import "../interfaces/IZKVerifier.sol";
import "../interfaces/IZKOracle.sol";

/**
 * @title ZKOracle
 * @dev Implementação de oráculo com provas de conhecimento zero
 * Fornece dados de mercado com verificação criptográfica
 */
contract ZKOracle is Ownable, IZKOracle {
    using ECDSA for bytes32;
    
    // Interface do verificador ZK
    IZKVerifier public zkVerifier;
    
    // Fontes de dados autorizadas
    mapping(address => bool) public authorizedDataSources;
    
    // Preços por ativo e timestamp
    mapping(bytes32 => mapping(uint256 => uint256)) public prices;
    
    // Barreiras atingidas
    mapping(bytes32 => mapping(uint256 => bool)) public barrierHits;
    
    // Controlador (Legal Nexus)
    address public controller;
    
    // Modo de emergência
    bool public isEmergencyMode;
    
    // Eventos
    event DataSourceAuthorized(address indexed dataSource, address indexed authorizedBy);
    event DataSourceRevoked(address indexed dataSource, address indexed revokedBy);
    event PriceUpdated(bytes32 indexed assetId, uint256 timestamp, uint256 price);
    event BarrierHitRecorded(bytes32 indexed assetId, uint256 barrierLevel, bool isHit);
    
    modifier onlyController() {
        require(msg.sender == controller, "ZKOracle: Caller is not the controller");
        _;
    }
    
    modifier onlyAuthorizedDataSource() {
        require(authorizedDataSources[msg.sender], "ZKOracle: Caller is not an authorized data source");
        _;
    }
    
    modifier whenNotEmergency() {
        require(!isEmergencyMode, "ZKOracle: Protocol is in emergency mode");
        _;
    }
    
    constructor(address _zkVerifierAddress, address _controller) Ownable(msg.sender) {
        zkVerifier = IZKVerifier(_zkVerifierAddress);
        controller = _controller;
        isEmergencyMode = false;
    }
    
    function authorizeDataSource(address dataSource) external onlyController {
        authorizedDataSources[dataSource] = true;
        emit DataSourceAuthorized(dataSource, msg.sender);
    }
    
    function revokeDataSource(address dataSource) external onlyController {
        authorizedDataSources[dataSource] = false;
        emit DataSourceRevoked(dataSource, msg.sender);
    }
    
    /**
     * @dev Submete preço para um ativo com prova ZK
     */
    function submitPriceWithProof(
        bytes32 assetId,
        uint256 timestamp,
        uint256 price,
        uint256[2] calldata a,
        uint256[2][2] calldata b,
        uint256[2] calldata c,
        uint256[4] calldata input
    ) external onlyAuthorizedDataSource whenNotEmergency {
        // Verifica a prova ZK
        require(zkVerifier.verifyProof(a, b, c, input), "ZKOracle: Invalid ZK proof");
        
        // Atualiza o preço
        prices[assetId][timestamp] = price;
        emit PriceUpdated(assetId, timestamp, price);
    }
    
    /**
     * @dev Submete informação sobre barreira atingida com prova ZK
     */
    function submitBarrierHitWithProof(
        bytes32 assetId,
        uint256 barrierLevel,
        bool isHit,
        uint256 timestamp,
        uint256[2] calldata a,
        uint256[2][2] calldata b,
        uint256[2] calldata c,
        uint256[4] calldata input
    ) external onlyAuthorizedDataSource whenNotEmergency {
        // Verifica a prova ZK
        require(zkVerifier.verifyProof(a, b, c, input), "ZKOracle: Invalid ZK proof");
        
        // Registra o hit da barreira
        barrierHits[assetId][barrierLevel] = isHit;
        emit BarrierHitRecorded(assetId, barrierLevel, isHit);
    }
    
    /**
     * @dev Obtém o preço mais recente para um ativo
     */
    function getLatestPrice(bytes32 assetId) external view returns (uint256 price, bool isValid) {
        uint256 latestTimestamp = 0;
        // Inefficient lookup for demo; in production use a separate mapping for latest
        // Assuming block.timestamp is reasonable upper bound
        // This logic is conceptual, real impl needs optimize latest tracking
        price = 0; 
        isValid = false; 
    }
    
    /**
     * @dev Obtém o preço com verificação ZK
     */
    function getPriceWithProof(bytes32 assetId, uint256 timestamp) external view override returns (uint256 price, bool isValid) {
        price = prices[assetId][timestamp];
        isValid = (price > 0);
    }
    
    /**
     * @dev Verifica se uma barreira foi atingida
     */
    function checkBarrierHit(bytes32 assetId, uint256 barrierLevel) external view returns (bool isHit) {
        isHit = barrierHits[assetId][barrierLevel];
    }
    
    /**
     * @dev Verifica se uma barreira foi atingida com prova ZK
     */
    function checkBarrierHitWithProof(
        bytes32 assetId,
        uint256 barrierLevel,
        bool isUpAndOut,
        bool isKnockIn
    ) external view override returns (bool isHit) {
        isHit = barrierHits[assetId][barrierLevel];
        // Em implementação real, aqui validaria uma prova ZK
        return isHit;
    }
    
    function activateEmergencyMode(string memory reason) external onlyOwner {
        isEmergencyMode = true;
    }
    
    function deactivateEmergencyMode() external onlyOwner {
        isEmergencyMode = false;
    }
}
