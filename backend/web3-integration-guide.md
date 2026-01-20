# Web3 Integration Guide

This guide explains how to use the web3 integration in the Structured DeFi System backend to interact with MetaMask and deploy contracts to EVM-compatible networks.

## Setup

1. Make sure you have the required dependencies installed:
   ```bash
   cd backend
   npm install web3 ethers
   ```

2. Configure your environment variables in `.env`:
   - `ALCHEMY_API_KEY`: Your Alchemy API key (or other RPC provider URL)
   - `CONTRACT_ADDRESS`: Default contract address (optional)
   - `PRIVATE_KEY`: Private key for contract deployment (for testing only)

## Available API Endpoints

### Contract Operations

- **GET** `/api/contract/balance/:address` - Get ETH balance of an address
- **GET** `/api/contract/gas-price` - Get current gas price
- **POST** `/api/contract/deploy` - Deploy a new contract
- **POST** `/api/contract/interact` - Interact with a deployed contract
- **POST** `/api/contract/transaction` - Send a transaction
- **POST** `/api/contract/switch-network` - Validate network switch

### Request Examples

#### Deploy a Contract
```javascript
const response = await fetch('http://localhost:5000/api/contract/deploy', {
  method: 'POST',
  headers: {
    'Content-Type': 'application/json'
  },
  body: JSON.stringify({
    abi: contractABI,
    bytecode: contractBytecode,
    constructorArgs: ["Example Contract"]
  })
});
```

#### Interact with a Contract
```javascript
const response = await fetch('http://localhost:5000/api/contract/interact', {
  method: 'POST',
  headers: {
    'Content-Type': 'application/json'
  },
  body: JSON.stringify({
    contractAddress: '0x...',
    abi: contractABI,
    functionName: 'myFunction',
    params: [param1, param2]
  })
});
```

## Frontend MetaMask Integration

Use the MetaMaskService class provided in `metaMaskExample.js` to integrate with your frontend:

```javascript
import MetaMaskService from './metaMaskExample';

const metaMaskService = new MetaMaskService();

// Connect wallet
const result = await metaMaskService.connectWallet();

// Get balance
const balance = await metaMaskService.getBalance(result.address);

// Read from contract
const contractResult = await metaMaskService.readContract(
  contractAddress,
  abi,
  functionName,
  params
);
```

## Security Considerations

- Never expose private keys in frontend code
- Use environment variables for sensitive data
- Implement proper authentication for contract deployment endpoints
- Validate all inputs on the backend
- Use proper error handling to avoid exposing sensitive information

## Networks Supported

The backend supports interaction with all EVM-compatible networks:
- Ethereum Mainnet (chainId: 1)
- Sepolia Testnet (chainId: 11155111)
- Goerli Testnet (chainId: 5)
- Polygon Mainnet (chainId: 137)
- Polygon Mumbai Testnet (chainId: 80001)
- And any other EVM-compatible networks

## Testing

To test the contract deployment functionality:

1. Start the backend server:
   ```bash
   cd backend
   npm run dev
   ```

2. Run the example deployment script:
   ```bash
   node contractDeploymentExample.js
   ```

## Troubleshooting

- If you get "Provider not connected" errors, check your Alchemy/Infura API key
- For deployment failures, ensure your private key has sufficient funds
- If MetaMask connection fails, ensure the extension is installed and unlocked