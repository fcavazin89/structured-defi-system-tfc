const { ethers } = require('ethers');
const express = require('express');
const client = require('prom-client');

// Create a Registry which registers all metrics
const register = new client.Registry();

// Define the same metrics as the contract monitor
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

// Simulate some DeFi movements
function simulateDefiMovements() {
  console.log('Simulating DeFi movements...');
  
  // Simulate initial total staked
  totalStakedGauge.set(1000000); // 1M tokens
  
  // Simulate some staking events
  for (let i = 0; i < 10; i++) {
    const amount = Math.floor(Math.random() * 10000) + 1000; // Random amount between 1000-11000
    stakingEventsCounter.inc();
    stakingAmountCounter.inc(amount);
    totalStakedGauge.inc(amount);
    
    // Simulate user stake
    const user = `0x${i.toString().padStart(40, '0')}`;
    userStakedGauge.set({ user: user }, amount);
    
    console.log(`Staking event ${i+1}: ${amount} tokens staked by user ${user}`);
  }
  
  // Simulate some withdrawal events
  for (let i = 0; i < 5; i++) {
    const amount = Math.floor(Math.random() * 5000) + 500; // Random amount between 500-5500
    withdrawalEventsCounter.inc();
    withdrawalAmountCounter.inc(amount);
    totalStakedGauge.dec(amount);
    
    console.log(`Withdrawal event ${i+1}: ${amount} tokens withdrawn`);
  }
  
  // Simulate some rewards claimed
  for (let i = 0; i < 3; i++) {
    const amount = Math.floor(Math.random() * 20000) + 1000; // Random amount between 1000-21000
    rewardsClaimedCounter.inc(amount);
    
    console.log(`Rewards claimed ${i+1}: ${amount} tokens claimed`);
  }
  
  console.log('DeFi movement simulation completed.');
}

// Create a simple server to expose metrics
const app = express();
const PORT = 4000;

app.get('/metrics', async (req, res) => {
  try {
    res.set('Content-Type', register.contentType);
    res.end(await register.metrics());
  } catch (ex) {
    res.status(500).end(ex);
  }
});

app.get('/simulate', (req, res) => {
  simulateDefiMovements();
  res.json({ message: 'DeFi movements simulated successfully' });
});

app.listen(PORT, () => {
  console.log(`Test monitoring server running on port ${PORT}`);
  console.log(`Visit http://localhost:${PORT}/metrics to see metrics`);
  console.log(`Visit http://localhost:${PORT}/simulate to trigger simulation`);
  
  // Run initial simulation
  simulateDefiMovements();
});