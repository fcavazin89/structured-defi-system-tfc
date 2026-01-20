const ethers = require('ethers');
const Web3 = require('web3');

class ContractService {
  constructor() {
    // Initialize both ethers and web3 providers
    this.alchemyApiKey = process.env.ALCHEMY_API_KEY;
    this.provider = new ethers.JsonRpcProvider(this.alchemyApiKey);
    this.contractAddress = process.env.CONTRACT_ADDRESS;

    // Initialize Web3 provider
    this.web3 = new Web3(new Web3.providers.HttpProvider(this.alchemyApiKey));

    // Default ABI for testing - replace with your actual contract ABI
    this.defaultABI = [];
  }

  async getContractData() {
    // Placeholder for actual contract interaction
    return { message: 'Contract data placeholder' };
  }

  async connectWallet(privateKey) {
    const wallet = new ethers.Wallet(privateKey, this.provider);
    return wallet;
  }

  // Initialize contract with ABI
  initializeContract(abi, address = null) {
    const contractAddress = address || this.contractAddress;
    const contract = new ethers.Contract(contractAddress, abi, this.provider);
    return contract;
  }

  // Deploy a new contract
  async deployContract(abi, bytecode, privateKey, constructorArgs = []) {
    try {
      const wallet = new ethers.Wallet(privateKey, this.provider);
      const factory = new ethers.ContractFactory(abi, bytecode, wallet);

      const contract = await factory.deploy(...constructorArgs);
      await contract.deploymentTransaction().wait(); // Wait for deployment

      return {
        contractAddress: await contract.getAddress(),
        transactionHash: contract.deploymentTransaction().hash,
        contract: contract
      };
    } catch (error) {
      throw new Error(`Contract deployment failed: ${error.message}`);
    }
  }

  // Sign transaction for MetaMask interaction
  async signTransaction(transaction, privateKey) {
    try {
      const wallet = new ethers.Wallet(privateKey, this.provider);
      const signedTx = await wallet.signTransaction(transaction);
      return signedTx;
    } catch (error) {
      throw new Error(`Transaction signing failed: ${error.message}`);
    }
  }

  // Send transaction
  async sendTransaction(transaction, privateKey) {
    try {
      const wallet = new ethers.Wallet(privateKey, this.provider);
      const txResponse = await wallet.sendTransaction(transaction);
      const receipt = await txResponse.wait();
      return receipt;
    } catch (error) {
      throw new Error(`Transaction failed: ${error.message}`);
    }
  }

  // Interact with a deployed contract
  async interactWithContract(contractAddress, abi, functionName, params, privateKey = null) {
    try {
      let signerOrProvider = this.provider;

      // If private key is provided, create a signer with it
      if (privateKey) {
        signerOrProvider = new ethers.Wallet(privateKey, this.provider);
      }

      const contract = new ethers.Contract(contractAddress, abi, signerOrProvider);

      // Execute the function call
      const result = await contract[functionName](...params);
      return result;
    } catch (error) {
      throw new Error(`Contract interaction failed: ${error.message}`);
    }
  }

  // Get current gas price
  async getGasPrice() {
    try {
      const feeData = await this.provider.getFeeData();
      return {
        gasPrice: feeData.gasPrice ? feeData.gasPrice.toString() : null,
        maxFeePerGas: feeData.maxFeePerGas ? feeData.maxFeePerGas.toString() : null,
        maxPriorityFeePerGas: feeData.maxPriorityFeePerGas ? feeData.maxPriorityFeePerGas.toString() : null
      };
    } catch (error) {
      throw new Error(`Failed to get gas price: ${error.message}`);
    }
  }

  // Get account balance
  async getBalance(address) {
    try {
      const balance = await this.provider.getBalance(address);
      return {
        wei: balance.toString(),
        ether: ethers.formatEther(balance)
      };
    } catch (error) {
      throw new Error(`Failed to get balance: ${error.message}`);
    }
  }

  // Switch network (for frontend MetaMask interaction simulation)
  async switchNetwork(chainId) {
    // This would be handled by frontend MetaMask
    // Backend can validate chainId
    const supportedNetworks = {
      '1': 'Ethereum Mainnet',
      '11155111': 'Sepolia Testnet',
      '5': 'Goerli Testnet',
      '137': 'Polygon Mainnet',
      '80001': 'Polygon Mumbai Testnet'
    };

    if (!supportedNetworks[chainId]) {
      throw new Error(`Unsupported network: ${chainId}`);
    }

    return {
      chainId: chainId,
      networkName: supportedNetworks[chainId]
    };
  }
}

module.exports = ContractService;