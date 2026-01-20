// Example script to demonstrate contract deployment using the backend API
// This can be run with Node.js to test contract deployment functionality

require('dotenv').config();
const axios = require('axios');

// Example contract ABI and bytecode (replace with your actual contract)
const EXAMPLE_CONTRACT_ABI = [
  {
    "inputs": [{"name": "_name", "type": "string"}],
    "stateMutability": "nonpayable",
    "type": "constructor"
  },
  {
    "inputs": [],
    "name": "getName",
    "outputs": [{"name": "", "type": "string"}],
    "stateMutability": "view",
    "type": "function"
  },
  {
    "inputs": [{"name": "_name", "type": "string"}],
    "name": "setName",
    "outputs": [],
    "stateMutability": "nonpayable",
    "type": "function"
  }
];

// Example bytecode (this is just placeholder - you'd use your actual contract bytecode)
const EXAMPLE_CONTRACT_BYTECODE = "0x608060405234801561001057600080fd5b5060405161014738038061014783398101604081905261002f9161005e565b600080546001600160a01b03191633179055610074565b60006020828403121561005857600080fd5b5051919050565b6101018061006d6000396000f3fe6080604052348015600f57600080fd5b506004361060325760003560e01c8063eb9ac5b6146037578063f855e6b614604c575b600080fd5b603d6051565b60405160489190607b565b60008054905090565b60005481565b6000819050919050565b634e487b7160e01b600052604160045260246000fd5b600080fd5b6000819050919050565b6077816067565b8114608157600080fd5b5056fea2646970667358221220d2a6b5f9e7f1e9e9e9e9e9e9e9e9e9e9e9e9e9e9e9e9e9e9e9e9e9e9e9e9e9e9e964736f6c63430008040033";

async function deployContract() {
  try {
    const response = await axios.post('http://localhost:5000/api/contract/deploy', {
      abi: EXAMPLE_CONTRACT_ABI,
      bytecode: EXAMPLE_CONTRACT_BYTECODE,
      constructorArgs: ["Example Contract"] // Constructor parameters
    });

    console.log('Contract deployed successfully!');
    console.log('Contract Address:', response.data.data.contractAddress);
    console.log('Transaction Hash:', response.data.data.transactionHash);
    
    return response.data.data;
  } catch (error) {
    console.error('Contract deployment failed:', error.response?.data?.message || error.message);
  }
}

async function getGasPrice() {
  try {
    const response = await axios.get('http://localhost:5000/api/contract/gas-price');
    console.log('Current gas price:', response.data.data);
    return response.data.data;
  } catch (error) {
    console.error('Failed to get gas price:', error.response?.data?.message || error.message);
  }
}

async function getAccountBalance(address) {
  try {
    const response = await axios.get(`http://localhost:5000/api/contract/balance/${address}`);
    console.log('Account balance:', response.data.data);
    return response.data.data;
  } catch (error) {
    console.error('Failed to get balance:', error.response?.data?.message || error.message);
  }
}

async function interactWithContract(contractAddress, functionName, params = []) {
  try {
    const response = await axios.post('http://localhost:5000/api/contract/interact', {
      contractAddress,
      abi: EXAMPLE_CONTRACT_ABI,
      functionName,
      params
    });
    
    console.log(`Contract function ${functionName} result:`, response.data.data);
    return response.data.data;
  } catch (error) {
    console.error(`Failed to call ${functionName}:`, error.response?.data?.message || error.message);
  }
}

// Example usage
async function main() {
  console.log('Starting contract deployment example...');
  
  // First, get gas price
  await getGasPrice();
  
  // Get account balance (replace with your actual address)
  // await getAccountBalance('0xYourAddressHere');
  
  // Deploy the contract
  const deploymentResult = await deployContract();
  
  if (deploymentResult) {
    // After deployment, you could interact with the contract
    // await interactWithContract(deploymentResult.contractAddress, 'getName');
  }
}

// Uncomment the line below to run the example
// main();

module.exports = {
  deployContract,
  getGasPrice,
  getAccountBalance,
  interactWithContract
};