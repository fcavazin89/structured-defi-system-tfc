const express = require('express');
const cors = require('cors');
require('dotenv').config();

const app = express();
const PORT = process.env.PORT || 5000;

// Middleware
app.use(cors());
app.use(express.json());

// Routes
const regulatorService = require('./services/regulatorPortalService');
const ContractService = require('./services/contractService');
const contractService = new ContractService();

app.get('/', (req, res) => {
  res.json({ message: 'Structured DeFi Backend API' });
});

app.get('/api/health', (req, res) => {
  res.json({ status: 'OK', timestamp: new Date().toISOString() });
});

// Regulator Portal - Tier 1 Access
app.get('/api/regulator/tier1', async (req, res) => {
  try {
    const { startDate, endDate } = req.query;
    const data = await regulatorService.getTier1Data(startDate, endDate);
    res.json({ status: 'success', data });
  } catch (error) {
    res.status(500).json({ status: 'error', message: error.message });
  }
});

// Contract interaction routes
app.get('/api/contract/balance/:address', async (req, res) => {
  try {
    const { address } = req.params;
    const balance = await contractService.getBalance(address);
    res.json({ status: 'success', data: balance });
  } catch (error) {
    res.status(500).json({ status: 'error', message: error.message });
  }
});

app.get('/api/contract/gas-price', async (req, res) => {
  try {
    const gasPrice = await contractService.getGasPrice();
    res.json({ status: 'success', data: gasPrice });
  } catch (error) {
    res.status(500).json({ status: 'error', message: error.message });
  }
});

app.post('/api/contract/deploy', async (req, res) => {
  try {
    const { abi, bytecode, constructorArgs } = req.body;
    const privateKey = process.env.PRIVATE_KEY; // In production, this should be handled more securely

    if (!privateKey) {
      return res.status(400).json({ status: 'error', message: 'Private key not configured' });
    }

    const result = await contractService.deployContract(abi, bytecode, privateKey, constructorArgs || []);
    res.json({ status: 'success', data: result });
  } catch (error) {
    res.status(500).json({ status: 'error', message: error.message });
  }
});

app.post('/api/contract/interact', async (req, res) => {
  try {
    const { contractAddress, abi, functionName, params, privateKey } = req.body;

    // If no private key provided, perform read-only operation
    const result = await contractService.interactWithContract(
      contractAddress,
      abi,
      functionName,
      params,
      privateKey
    );

    res.json({ status: 'success', data: result });
  } catch (error) {
    res.status(500).json({ status: 'error', message: error.message });
  }
});

app.post('/api/contract/transaction', async (req, res) => {
  try {
    const { transaction, privateKey } = req.body;

    if (!privateKey) {
      return res.status(400).json({ status: 'error', message: 'Private key required for transactions' });
    }

    const receipt = await contractService.sendTransaction(transaction, privateKey);
    res.json({ status: 'success', data: receipt });
  } catch (error) {
    res.status(500).json({ status: 'error', message: error.message });
  }
});

app.post('/api/contract/switch-network', async (req, res) => {
  try {
    const { chainId } = req.body;
    const networkInfo = await contractService.switchNetwork(chainId);
    res.json({ status: 'success', data: networkInfo });
  } catch (error) {
    res.status(500).json({ status: 'error', message: error.message });
  }
});

// Error handling middleware
app.use((err, req, res, next) => {
  console.error(err.stack);
  res.status(500).json({ error: 'Something went wrong!' });
});

// 404 handler
app.use('*', (req, res) => {
  res.status(404).json({ error: 'Route not found' });
});

app.listen(PORT, () => {
  console.log(`Server is running on port ${PORT}`);
});