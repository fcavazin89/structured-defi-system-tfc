// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
// SafeMath removed - Solidity 0.8+ has built-in overflow protection
import "../interfaces/IIdentityRegistry.sol";

/**
 * @title RLAMM
 * @dev Automated Market Maker Regulado para tokens USFDN
 */
contract RLAMM is Ownable {
    using SafeERC20 for IERC20;
    
    // Interface do registro de identidade
    IIdentityRegistry public identityRegistry;
    
    // Pares de liquidez (token => pool)
    mapping(address => LiquidityPool) public pools;
    
    // Estrutura do pool de liquidez
    struct LiquidityPool {
        address token;           // Token do pool
        uint256 reserveToken;    // Reserva do token
        uint256 reserveStable;   // Reserva da stablecoin
        uint256 totalLiquidity;  // Liquidez total do pool
        uint256 fee;             // Taxa do pool (em basis points)
        bool isActive;           // Status do pool
    }
    
    // Stablecoin usada nos pools
    address public stablecoin;
    
    // Controlador (Legal Nexus)
    address public controller;
    
    // Modo de emergência
    bool public isEmergencyMode;
    
    // Eventos
    event PoolCreated(address indexed token, address indexed creator);
    event LiquidityAdded(address indexed provider, address indexed token, uint256 amountToken, uint256 amountStable);
    event LiquidityRemoved(address indexed provider, address indexed token, uint256 amountToken, uint256 amountStable);
    event SwapExecuted(address indexed trader, address indexed tokenIn, address indexed tokenOut, uint256 amountIn, uint256 amountOut);
    event EmergencyModeActivated(address indexed caller, string reason);
    event EmergencyModeDeactivated(address indexed caller);
    
    modifier onlyController() {
        require(msg.sender == controller, "RLAMM: Caller is not the controller");
        _;
    }
    
    modifier onlyAuthorized(address user) {
        require(identityRegistry.isVerified(user), "RLAMM: User is not verified");
        _;
    }
    
    modifier poolExists(address token) {
        require(pools[token].isActive, "RLAMM: Pool does not exist or is inactive");
        _;
    }
    
    modifier whenNotEmergency() {
        require(!isEmergencyMode, "RLAMM: Protocol is in emergency mode");
        _;
    }
    
    constructor(
        address _identityRegistry,
        address _stablecoin,
        address _controller
    ) Ownable(msg.sender) {
        identityRegistry = IIdentityRegistry(_identityRegistry);
        stablecoin = _stablecoin;
        controller = _controller;
        isEmergencyMode = false;
    }
    
    function createPool(
        address token,
        uint256 initialReserveToken,
        uint256 initialReserveStable,
        uint256 fee
    ) external onlyController {
        require(!pools[token].isActive, "RLAMM: Pool already exists");
        require(fee <= 1000, "RLAMM: Invalid fee (max 10%)");
        
        IERC20(token).safeTransferFrom(msg.sender, address(this), initialReserveToken);
        IERC20(stablecoin).safeTransferFrom(msg.sender, address(this), initialReserveStable);
        
        pools[token] = LiquidityPool({
            token: token,
            reserveToken: initialReserveToken,
            reserveStable: initialReserveStable,
            totalLiquidity: 0, 
            fee: fee,
            isActive: true
        });
        
        emit PoolCreated(token, msg.sender);
    }
    
    function addLiquidity(
        address token,
        uint256 amountToken,
        uint256 amountStable
    ) external onlyAuthorized(msg.sender) poolExists(token) whenNotEmergency {
        LiquidityPool storage pool = pools[token];
        
        IERC20(token).safeTransferFrom(msg.sender, address(this), amountToken);
        IERC20(stablecoin).safeTransferFrom(msg.sender, address(this), amountStable);
        
        pool.reserveToken = pool.reserveToken + amountToken;
        pool.reserveStable = pool.reserveStable + amountStable;
        
        // Simplified LP calculation
        uint256 liquidity = amountToken + amountStable; // Very simplified placeholder
        
        pool.totalLiquidity = pool.totalLiquidity + liquidity;
        
        emit LiquidityAdded(msg.sender, token, amountToken, amountStable);
    }
    
    function removeLiquidity(
        address token,
        uint256 liquidity
    ) external onlyAuthorized(msg.sender) poolExists(token) whenNotEmergency {
        LiquidityPool storage pool = pools[token];
        require(liquidity <= pool.totalLiquidity, "RLAMM: Insufficient liquidity");
        
        uint256 amountToken = (liquidity * pool.reserveToken) / pool.totalLiquidity;
        uint256 amountStable = (liquidity * pool.reserveStable) / pool.totalLiquidity;
        
        pool.reserveToken = pool.reserveToken - amountToken;
        pool.reserveStable = pool.reserveStable - amountStable;
        pool.totalLiquidity = pool.totalLiquidity - liquidity;
        
        IERC20(token).safeTransfer(msg.sender, amountToken);
        IERC20(stablecoin).safeTransfer(msg.sender, amountStable);
        
        emit LiquidityRemoved(msg.sender, token, amountToken, amountStable);
    }
    
    function swap(
        address tokenIn,
        address tokenOut,
        uint256 amountIn,
        uint256 minAmountOut
    ) external onlyAuthorized(msg.sender) poolExists(tokenIn == stablecoin ? tokenOut : tokenIn) whenNotEmergency {
        // Logic for stable <-> token
        address poolToken = tokenIn == stablecoin ? tokenOut : tokenIn;
        LiquidityPool storage pool = pools[poolToken];
        
        IERC20(tokenIn).safeTransferFrom(msg.sender, address(this), amountIn);
        
        uint256 amountOut;
        if (tokenIn == stablecoin) {
             uint256 inputAmountWithFee = amountIn * (10000 - pool.fee);
             uint256 numerator = inputAmountWithFee * pool.reserveToken;
             uint256 denominator = (pool.reserveStable * 10000) + inputAmountWithFee;
             amountOut = numerator / denominator;
             
             pool.reserveStable = pool.reserveStable + amountIn;
             pool.reserveToken = pool.reserveToken - amountOut;
        } else {
             uint256 inputAmountWithFee = amountIn * (10000 - pool.fee);
             uint256 numerator = inputAmountWithFee * pool.reserveStable;
             uint256 denominator = (pool.reserveToken * 10000) + inputAmountWithFee;
             amountOut = numerator / denominator;
             
             pool.reserveToken = pool.reserveToken + amountIn;
             pool.reserveStable = pool.reserveStable - amountOut;
        }
        
        require(amountOut >= minAmountOut, "RLAMM: Insufficient output amount");
        IERC20(tokenOut).safeTransfer(msg.sender, amountOut);
        
        emit SwapExecuted(msg.sender, tokenIn, tokenOut, amountIn, amountOut);
    }
    
    function getTokenPrice(address token) external view poolExists(token) returns (uint256) {
        LiquidityPool storage pool = pools[token];
        return (pool.reserveStable * 1e18) / pool.reserveToken;
    }
    
    function getReserves(address token) external view poolExists(token) returns (uint256, uint256) {
        LiquidityPool storage pool = pools[token];
        return (pool.reserveToken, pool.reserveStable);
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
