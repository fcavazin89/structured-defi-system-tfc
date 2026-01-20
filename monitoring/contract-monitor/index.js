const express = require('express');
const client = require('prom-client');
const { ethers } = require('ethers');
require('dotenv').config();
const winston = require('winston');

// Create logger
const logger = winston.createLogger({
  level: 'info',
  format: winston.format.combine(
    winston.format.timestamp(),
    winston.format.json()
  ),
  transports: [
    new winston.transports.Console(),
    new winston.transports.File({ filename: 'contract-monitor.log' })
  ]
});

// Create a Registry which registers all metrics
const register = new client.Registry();

// Define metrics
const totalStakedGauge = new client.Gauge({
  name: 'total_staked',
  help: 'Total amount staked in the vault',
  registers: [register]
});

const stakingEventsCounter = new client.Counter({
  name: 'staking_events_total',
  help: 'Total number of staking events',
  registers: [register]
});

const stakingAmountCounter = new client.Counter({
  name: 'staking_amount_total',
  help: 'Total amount staked',
  registers: [register]
});

const withdrawalEventsCounter = new client.Counter({
  name: 'withdrawal_events_total',
  help: 'Total number of withdrawal events',
  registers: [register]
});

const withdrawalAmountCounter = new client.Counter({
  name: 'withdrawal_amount_total',
  help: 'Total amount withdrawn',
  registers: [register]
});

const rewardsClaimedCounter = new client.Counter({
  name: 'rewards_claimed_total',
  help: 'Total rewards claimed',
  registers: [register]
});

const userStakedGauge = new client.Gauge({
  name: 'user_staked_amount',
  help: 'Amount staked by user',
  labelNames: ['user'],
  registers: [register]
});

// Register metrics
register.registerMetric(totalStakedGauge);
register.registerMetric(stakingEventsCounter);
register.registerMetric(stakingAmountCounter);
register.registerMetric(withdrawalEventsCounter);
register.registerMetric(withdrawalAmountCounter);
register.registerMetric(rewardsClaimedCounter);
register.registerMetric(userStakedGauge);

const app = express();
const PORT = process.env.PORT || 3001;

// Prometheus metrics endpoint
app.get('/metrics', async (req, res) => {
  try {
    res.set('Content-Type', register.contentType);
    res.end(await register.metrics());
  } catch (ex) {
    res.status(500).end(ex);
  }
});

// Health check endpoint
app.get('/health', (req, res) => {
  res.json({ status: 'OK', timestamp: new Date().toISOString() });
});

// Initialize provider and contract
let provider;
let vaultContract;

async function initializeContracts() {
  try {
    // Using Alchemy provider or default JSON-RPC provider
    const providerUrl = process.env.ALCHEMY_API_URL || process.env.PROVIDER_URL || 'http://localhost:8545';
    provider = new ethers.JsonRpcProvider(providerUrl);

    const vaultAddress = process.env.VAULT_CONTRACT_ADDRESS;
    const vaultAbi = [
      "event Staked(address indexed user, uint256 amount)",
      "event Withdrawn(address indexed user, uint256 amount)", 
      "event RewardsClaimed(address indexed user, uint256 amount)",
      "function totalStaked() view returns (uint256)",
      "function stakedAmount(address) view returns (uint256)"
    ];

    if (vaultAddress) {
      vaultContract = new ethers.Contract(vaultAddress, vaultAbi, provider);
      
      // Set up event listeners
      setupEventListeners();
      
      // Update initial metrics
      await updateInitialMetrics();
    } else {
      logger.warn('VAULT_CONTRACT_ADDRESS not set, skipping contract monitoring');
    }
  } catch (error) {
    logger.error('Error initializing contracts:', error);
  }
}

async function setupEventListeners() {
  if (!vaultContract) return;

  // Listen for Staked events
  vaultContract.on('Staked', (user, amount) => {
    logger.info(`Staking event: ${user} staked ${ethers.formatEther(amount)} tokens`);
    stakingEventsCounter.inc();
    stakingAmountCounter.inc(ethers.formatEther(amount));
    updateUserStake(user);
  });

  // Listen for Withdrawn events
  vaultContract.on('Withdrawn', (user, amount) => {
    logger.info(`Withdrawal event: ${user} withdrew ${ethers.formatEther(amount)} tokens`);
    withdrawalEventsCounter.inc();
    withdrawalAmountCounter.inc(ethers.formatEther(amount));
    updateUserStake(user);
  });

  // Listen for RewardsClaimed events
  vaultContract.on('RewardsClaimed', (user, amount) => {
    logger.info(`Rewards claimed: ${user} claimed ${ethers.formatEther(amount)} tokens`);
    rewardsClaimedCounter.inc(ethers.formatEther(amount));
  });
}

async function updateInitialMetrics() {
  if (!vaultContract) return;

  try {
    // Update total staked amount
    const totalStaked = await vaultContract.totalStaked();
    totalStakedGauge.set(ethers.formatEther(totalStaked));
    logger.info(`Initial total staked: ${ethers.formatEther(totalStaked)}`);

    // You could also fetch and update user stakes here if needed
  } catch (error) {
    logger.error('Error updating initial metrics:', error);
  }
}

async function updateUserStake(user) {
  if (!vaultContract) return;

  try {
    const userStake = await vaultContract.stakedAmount(user);
    userStakedGauge.set({ user: user }, ethers.formatEther(userStake));
  } catch (error) {
    logger.error(`Error updating user stake for ${user}:`, error);
  }
}

// Start the server
app.listen(PORT, async () => {
  logger.info(`Contract monitor server running on port ${PORT}`);
  
  // Initialize contracts after server starts
  await initializeContracts();
});

// Graceful shutdown
process.on('SIGTERM', () => {
  logger.info('Received SIGTERM, shutting down gracefully');
  process.exit(0);
});

process.on('SIGINT', () => {
  logger.info('Received SIGINT, shutting down gracefully');
  process.exit(0);
});