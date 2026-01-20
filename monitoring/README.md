# Monitoring Stack for Structured DeFi System

This directory contains the monitoring stack for the Structured DeFi System, including Prometheus for metrics collection and Grafana for visualization.

## Components

- **Prometheus**: Collects metrics from various sources including smart contracts and backend services
- **Grafana**: Visualizes the collected metrics through dashboards
- **Contract Monitor**: Monitors blockchain events from DeFi smart contracts
- **Node Exporter**: Exports system metrics
- **Alertmanager**: Handles alerts from Prometheus

## Setup

### Prerequisites

- Docker and Docker Compose
- Node.js (for running the test script)

### Running the Monitoring Stack

1. Make sure your DeFi contracts are deployed and you have the contract addresses
2. Update the environment variables in the `.env` file in the `contract-monitor` directory with your contract addresses
3. Run the monitoring stack using Docker Compose:

```bash
cd monitoring
docker-compose up -d
```

4. The services will be available at:
   - Grafana: http://localhost:4000 (default credentials: admin/admin)
   - Prometheus: http://localhost:9090
   - Contract Monitor: http://localhost:4001/metrics
   - Node Exporter: http://localhost:9100/metrics

## Configuration

- `prometheus.yml`: Prometheus configuration file
- `prometheus_rules.yml`: Alerting rules for DeFi metrics
- `grafana-datasources.yml`: Grafana data source configuration
- `defi-dashboard.json`: Pre-configured dashboard for DeFi metrics
- `contract-monitor/`: Service that monitors blockchain events and exposes metrics

## Testing

To test the monitoring setup with sample data:

1. Run the test script:
```bash
cd monitoring
npm start
```

2. Visit http://localhost:4000/simulate to trigger DeFi movement simulation
3. Check http://localhost:4000/metrics to see the generated metrics

## Dashboard Metrics

The DeFi dashboard includes:

- Total staked amount
- Staking activity (last 24 hours)
- Withdrawal activity (last 24 hours)
- Staking volume rate
- Withdrawal volume rate
- Rewards claimed rate
- Active stakers count

## Alerts

The system includes the following alerts:

- Significant stake drop (more than 20% in 1 hour)
- High staking activity (more than 50 events in 5 minutes)
- High withdrawal activity (more than 30 events in 5 minutes)
- High rewards claimed (more than 1M tokens in 5 minutes)

## Integration with DeFi System

To integrate with your actual DeFi system:

1. Update the `VAULT_CONTRACT_ADDRESS` and `TOKEN_CONTRACT_ADDRESS` in the contract monitor's `.env` file
2. Ensure your backend service exposes metrics at `/metrics` endpoint
3. Update the `prometheus.yml` file to include your backend service in the scrape configs