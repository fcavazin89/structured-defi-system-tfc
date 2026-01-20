// Example implementation for MetaMask integration in frontend
// This would typically be used in your frontend application

class MetaMaskService {
  constructor(apiBaseUrl = 'http://localhost:5000') {
    this.apiBaseUrl = apiBaseUrl;
  }

  // Check if MetaMask is installed
  isMetaMaskInstalled() {
    return typeof window.ethereum !== 'undefined';
  }

  // Connect to MetaMask
  async connectWallet() {
    if (!this.isMetaMaskInstalled()) {
      throw new Error('MetaMask is not installed');
    }

    try {
      // Request account access
      const accounts = await window.ethereum.request({
        method: 'eth_requestAccounts'
      });
      
      return {
        address: accounts[0],
        status: 'connected'
      };
    } catch (error) {
      throw new Error(`Wallet connection failed: ${error.message}`);
    }
  }

  // Get account balance
  async getBalance(address) {
    try {
      const response = await fetch(`${this.apiBaseUrl}/api/contract/balance/${address}`);
      const result = await response.json();
      return result;
    } catch (error) {
      throw new Error(`Failed to get balance: ${error.message}`);
    }
  }

  // Get current gas price
  async getGasPrice() {
    try {
      const response = await fetch(`${this.apiBaseUrl}/api/contract/gas-price`);
      const result = await response.json();
      return result;
    } catch (error) {
      throw new Error(`Failed to get gas price: ${error.message}`);
    }
  }

  // Switch network
  async switchNetwork(chainId) {
    if (!this.isMetaMaskInstalled()) {
      throw new Error('MetaMask is not installed');
    }

    try {
      // First validate the network with our backend
      const validationResponse = await fetch(`${this.apiBaseUrl}/api/contract/switch-network`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json'
        },
        body: JSON.stringify({ chainId })
      });
      
      const validationResult = await validationResponse.json();
      
      if (validationResult.status !== 'success') {
        throw new Error(`Network validation failed: ${validationResult.message}`);
      }

      // Then switch the network in MetaMask
      await window.ethereum.request({
        method: 'wallet_switchEthereumChain',
        params: [{ chainId: `0x${parseInt(chainId).toString(16)}` }]
      });

      return validationResult;
    } catch (error) {
      if (error.code === 4902) {
        throw new Error(`Network ${chainId} not added to MetaMask. Please add it first.`);
      }
      throw new Error(`Network switch failed: ${error.message}`);
    }
  }

  // Add a custom network to MetaMask
  async addNetwork(networkParams) {
    if (!this.isMetaMaskInstalled()) {
      throw new Error('MetaMask is not installed');
    }

    try {
      await window.ethereum.request({
        method: 'wallet_addEthereumChain',
        params: [networkParams]
      });
    } catch (error) {
      throw new Error(`Network addition failed: ${error.message}`);
    }
  }

  // Interact with a smart contract (read operations)
  async readContract(contractAddress, abi, functionName, params = []) {
    try {
      const response = await fetch(`${this.apiBaseUrl}/api/contract/interact`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json'
        },
        body: JSON.stringify({
          contractAddress,
          abi,
          functionName,
          params
        })
      });

      const result = await response.json();
      return result;
    } catch (error) {
      throw new Error(`Contract read failed: ${error.message}`);
    }
  }

  // Send a transaction through MetaMask
  async sendTransaction(transactionParams) {
    if (!this.isMetaMaskInstalled()) {
      throw new Error('MetaMask is not installed');
    }

    try {
      const txHash = await window.ethereum.request({
        method: 'eth_sendTransaction',
        params: [transactionParams]
      });

      return { txHash, status: 'submitted' };
    } catch (error) {
      throw new Error(`Transaction failed: ${error.message}`);
    }
  }

  // Sign a message with MetaMask
  async signMessage(message) {
    if (!this.isMetaMaskInstalled()) {
      throw new Error('MetaMask is not installed');
    }

    try {
      const accounts = await window.ethereum.request({
        method: 'eth_accounts'
      });

      const address = accounts[0];
      const signature = await window.ethereum.request({
        method: 'personal_sign',
        params: [message, address]
      });

      return { signature, address };
    } catch (error) {
      throw new Error(`Message signing failed: ${error.message}`);
    }
  }

  // Get current network
  async getCurrentNetwork() {
    if (!this.isMetaMaskInstalled()) {
      throw new Error('MetaMask is not installed');
    }

    try {
      const chainId = await window.ethereum.request({
        method: 'eth_chainId'
      });

      return parseInt(chainId, 16);
    } catch (error) {
      throw new Error(`Failed to get network: ${error.message}`);
    }
  }

  // Listen for account changes
  onAccountChange(callback) {
    if (this.isMetaMaskInstalled()) {
      window.ethereum.on('accountsChanged', callback);
    }
  }

  // Listen for network changes
  onNetworkChange(callback) {
    if (this.isMetaMaskInstalled()) {
      window.ethereum.on('chainChanged', callback);
    }
  }
}

// Example usage:
/*
// Initialize the service
const metaMaskService = new MetaMaskService();

// Connect to wallet
async function connectToWallet() {
  try {
    const result = await metaMaskService.connectWallet();
    console.log('Connected to wallet:', result.address);
    
    // Get balance
    const balanceResult = await metaMaskService.getBalance(result.address);
    console.log('Balance:', balanceResult.data);
  } catch (error) {
    console.error('Error:', error.message);
  }
}

// Example contract interaction
async function interactWithContract() {
  const contractAddress = '0x...'; // Your contract address
  const abi = [...]; // Your contract ABI
  const functionName = 'myFunction';
  const params = []; // Function parameters

  try {
    const result = await metaMaskService.readContract(
      contractAddress,
      abi,
      functionName,
      params
    );
    console.log('Contract result:', result.data);
  } catch (error) {
    console.error('Error:', error.message);
  }
}
*/

module.exports = MetaMaskService;