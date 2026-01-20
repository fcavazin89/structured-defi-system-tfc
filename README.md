# Structured DeFi System

A comprehensive decentralized finance platform with structured products, yield farming, and smart contract integration.

## Project Structure

```
structured-defi-system/
├── backend/              # Express.js backend API
├── contracts/            # Smart contracts (Solidity/Hardhat)
└── frontend/             # React frontend application
```

## Prerequisites

- Node.js (v16 or higher)
- npm or yarn
- Hardhat
- Git

## Setup Instructions

### 1. Clone the repository

```bash
git clone <repository-url>
cd structured-defi-system
```

### 2. Setup Smart Contracts

Navigate to the contracts directory:

```bash
cd contracts
```

Install dependencies:

```bash
npm install
```

Compile the smart contracts:

```bash
npx hardhat compile
```

Run tests:

```bash
npx hardhat test
```

Deploy contracts locally (for development):

```bash
npx hardhat run scripts/deploy.js --network localhost
```

Or deploy to a testnet (after configuring the network in hardhat.config.js):

```bash
npx hardhat run scripts/deploy.js --network sepolia
```

### 3. Setup Backend

Navigate to the backend directory:

```bash
cd ../backend
```

Install dependencies:

```bash
npm install
```

Create a `.env` file based on the template:

```bash
cp .env.example .env
```

Update the `.env` file with your configuration:

- `ALCHEMY_API_KEY`: Your Alchemy API key for Ethereum node access
- `CONTRACT_ADDRESS`: Deployed smart contract address
- `PRIVATE_KEY`: Private key for signing transactions (ensure this is secure)

Start the backend server:

```bash
npm start
```

For development with auto-reload:

```bash
npm run dev
```

### 4. Setup Frontend

Navigate to the frontend directory:

```bash
cd ../frontend
```

Install dependencies:

```bash
npm install
```

Start the development server:

```bash
npm start
```

The frontend will be accessible at `http://localhost:3000`

## Environment Variables

### Backend (.env)

```env
PORT=5000
NODE_ENV=development
ALCHEMY_API_KEY=your_alchemy_api_key_here
CONTRACT_ADDRESS=your_contract_address_here
PRIVATE_KEY=your_private_key_here
```

### Available Scripts

#### Backend
- `npm start` - Start the production server
- `npm run dev` - Start the development server with nodemon

#### Frontend
- `npm start` - Start the development server
- `npm run build` - Build the app for production
- `npm test` - Run tests
- `npm run eject` - Eject from Create React App

#### Contracts
- `npx hardhat compile` - Compile smart contracts
- `npx hardhat test` - Run tests
- `npx hardhat run scripts/deploy.js` - Deploy contracts
- `npx hardhat node` - Start a local Ethereum node

## Development

### Adding New Smart Contracts

1. Create a new `.sol` file in the `contracts/contracts` directory
2. Import necessary OpenZeppelin contracts
3. Add tests in the `contracts/test` directory
4. Update deployment scripts in `contracts/scripts`

### Running the Full Application

1. Start a local Ethereum node: `npx hardhat node`
2. Deploy contracts to the local node: `npx hardhat run scripts/deploy.js --network localhost`
3. Start the backend: `cd backend && npm run dev`
4. Start the frontend: `cd frontend && npm start`

## Architecture

### Frontend
- React with Create React App
- RainbowKit for wallet connection
- Ethers.js for blockchain interactions

### Backend
- Express.js API server
- Middleware for CORS and JSON parsing
- Service layer for blockchain interactions

### Smart Contracts
- Solidity smart contracts
- OpenZeppelin for security standards
- Hardhat for development and testing

## Security Notes

- Never commit private keys or sensitive information to version control
- Use environment variables for sensitive data
- Audit smart contracts before deploying to mainnet
- Validate all inputs on both frontend and backend

## Testing

### Contract Testing
Contract tests are located in the `contracts/test` directory and can be run with:

```bash
cd contracts
npx hardhat test
```

### Frontend Testing
Frontend tests can be run with:

```bash
cd frontend
npm test
```

## Deployment

For production deployment:

1. Update environment configurations
2. Use a proper web server for serving the React build files
3. Deploy smart contracts to mainnet after thorough testing and audit
4. Use environment variables for all sensitive configurations