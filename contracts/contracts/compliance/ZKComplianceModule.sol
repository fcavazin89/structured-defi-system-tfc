// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/cryptography/ECDSA.sol";
import "../interfaces/IZKVerifier.sol";

/**
 * @title ZKComplianceModule
 * @dev Módulo que gerencia compliance usando provas de conhecimento zero (ZK-proofs)
 * Implementa o protocolo GKR para reduzir tempo de verificação para escala logarítmica
 * Substitui o antigo Whitelist Module por um sistema de provas criptográficas
 */
contract ZKComplianceModule is Ownable {
    using ECDSA for bytes32;
    
    // Interface do verificador ZK
    IZKVerifier public zkVerifier;
    
    // Registro de identidades autorizadas (hashes de identidades)
    mapping(bytes32 => bool) public authorizedIdentities;
    
    // Registro de endereços para identidades
    mapping(address => bytes32) public addressToIdentity;
    
    // Endereço do Legal Nexus (entidade regulatória)
    address public legalNexus;
    
    // Estado de emergência
    bool public isEmergencyMode;
    
    // Eventos
    event IdentityAuthorized(bytes32 indexed identityCommitment, address indexed authorizedBy);
    event IdentityRevoked(bytes32 indexed identityCommitment, address indexed revokedBy);
    event AddressBound(address indexed user, bytes32 indexed identityCommitment);
    event EmergencyModeActivated(address indexed caller, string reason);
    event EmergencyModeDeactivated(address indexed caller);
    
    modifier onlyLegalNexus() {
        require(msg.sender == legalNexus, "ZKCompliance: Caller is not the Legal Nexus");
        _;
    }
    
    modifier whenNotEmergency() {
        require(!isEmergencyMode, "ZKCompliance: Protocol is in emergency mode");
        _;
    }
    
    /**
     * @dev Construtor do módulo de compliance ZK
     * @param _zkVerifierAddress Endereço do contrato verificador ZK
     * @param _legalNexus Endereço da entidade Legal Nexus
     */
    constructor(address _zkVerifierAddress, address _legalNexus) Ownable(msg.sender) {
        zkVerifier = IZKVerifier(_zkVerifierAddress);
        legalNexus = _legalNexus;
        isEmergencyMode = false;
    }
    
    /**
     * @dev Autoriza uma identidade através de compromisso ZK
     * @param identityCommitment Hash da identidade a ser autorizada
     */
    function authorizeIdentity(bytes32 identityCommitment) external onlyLegalNexus {
        authorizedIdentities[identityCommitment] = true;
        emit IdentityAuthorized(identityCommitment, msg.sender);
    }
    
    /**
     * @dev Revoga uma identidade
     * @param identityCommitment Hash da identidade a ser revogada
     */
    function revokeIdentity(bytes32 identityCommitment) external onlyLegalNexus {
        authorizedIdentities[identityCommitment] = false;
        emit IdentityRevoked(identityCommitment, msg.sender);
    }
    
    /**
     * @dev Vincula um endereço à identidade ZK
     * @param user Endereço do usuário
     * @param identityCommitment Hash da identidade ZK
     */
    function bindAddressToIdentity(address user, bytes32 identityCommitment) external {
        require(authorizedIdentities[identityCommitment], "ZKCompliance: Identity not authorized");
        addressToIdentity[user] = identityCommitment;
        emit AddressBound(user, identityCommitment);
    }
    
    /**
     * @dev Verifica se um endereço está autorizado
     * @param user Endereço a ser verificado
     * @return bool Indicando se o endereço está autorizado
     */
    function isAddressAuthorized(address user) public view returns (bool) {
        bytes32 identityCommitment = addressToIdentity[user];
        return authorizedIdentities[identityCommitment];
    }
    
    /**
     * @dev Verifica conformidade com prova ZK
     * @param a Componente 'a' da prova ZK
     * @param b Componente 'b' da prova ZK
     * @param c Componente 'c' da prova ZK
     * @param input Dados de entrada para verificação
     * @return bool Indicando se a prova é válida e o usuário está autorizado
     */
    function verifyCompliance(
        uint256[2] calldata a,
        uint256[2][2] calldata b,
        uint256[2] calldata c,
        uint256[4] calldata input
    ) public view returns (bool) {
        bool isValid = zkVerifier.verifyProof(a, b, c, input);
        if (isValid) {
            bytes32 identityCommitment = bytes32(input[0]);
            return authorizedIdentities[identityCommitment];
        }
        return false;
    }
    
    /**
     * @dev Ativa modo de emergência
     * @param reason Motivo da ativação
     */
    function activateEmergencyMode(string memory reason) external onlyOwner {
        isEmergencyMode = true;
        emit EmergencyModeActivated(msg.sender, reason);
    }
    
    /**
     * @dev Desativa modo de emergência
     */
    function deactivateEmergencyMode() external onlyOwner {
        isEmergencyMode = false;
        emit EmergencyModeDeactivated(msg.sender);
    }
}
