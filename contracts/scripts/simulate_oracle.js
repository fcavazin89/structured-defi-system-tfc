const { ethers } = require("hardhat");

async function main() {
    console.log("\n========================================");
    console.log("OFF-CHAIN ORACLE SIMULATION (Node.js)");
    console.log("========================================");
    console.log("Simulating .NET Enterprise Layer Logic...\n");

    const [deployer] = await ethers.getSigners();
    const deployerAddress = await deployer.getAddress();

    // ---------------------------------------------------------
    // 1. SETUP: Deploy Contracts (Required for ephemeral network)
    // ---------------------------------------------------------
    console.log("--- [Setup] Deploying Simulation Contracts ---");

    // Deploy Mock Verifier
    const MockZKVerifier = await ethers.getContractFactory("MockZKVerifier");
    const mockVerifier = await MockZKVerifier.deploy();
    await mockVerifier.waitForDeployment();
    const mockVerifierAddress = await mockVerifier.getAddress();
    console.log(`MockVerifier deployed: ${mockVerifierAddress}`);

    // Deploy ZKOracle
    const ZKOracleFactory = await ethers.getContractFactory("ZKOracle");
    const zkOracle = await ZKOracleFactory.deploy(mockVerifierAddress, deployerAddress);
    await zkOracle.waitForDeployment();
    const zkOracleAddress = await zkOracle.getAddress();
    console.log(`ZKOracle deployed: ${zkOracleAddress}`);

    console.log("---------------------------------------------------------");

    // ---------------------------------------------------------
    // 2. SIMULATION
    // ---------------------------------------------------------

    // A. Simulate Oracle Service (fetching IPCA)
    console.log("\n--- [Oracle Service] Fetching External Data ---");
    const ipcaRate = 5.5 + (Math.random() * 0.5 - 0.25); // Simulate 5.5% +/- volatility
    console.log(`Fetched IPCA Rate: ${ipcaRate.toFixed(4)}%`);

    // B. Authorize Signer as Data Source
    console.log("\n--- [Setup] Authorizing Data Source ---");
    const txAuth = await zkOracle.authorizeDataSource(deployerAddress);
    await txAuth.wait();
    console.log(`DataSource authorized: ${deployerAddress}`);

    // C. Submit Price with Proof to Blockchain
    console.log("\n--- [Nethereum Service] Submitting Price with ZK Proof ---");

    const assetId = ethers.keccak256(ethers.toUtf8Bytes("IPCA"));
    const timestamp = Math.floor(Date.now() / 1000);
    const priceWei = ethers.parseEther(ipcaRate.toString()); // Using 18 decimals for rate

    // Mock Proof Data (a, b, c, input)
    const a = [1, 2];
    const b = [[1, 2], [3, 4]];
    const c = [1, 2];
    const input = [1, 2, 3, 4];

    try {
        const tx = await zkOracle.submitPriceWithProof(
            assetId,
            timestamp,
            priceWei,
            a,
            b,
            c,
            input
        );
        console.log("Transaction sent! Hash:", tx.hash);
        await tx.wait();
        console.log("Transaction confirmed! Price updated on-chain.");
    } catch (error) {
        console.error("Error submitting price:", error.message);
    }

    // D. Verify Data On-Chain
    console.log("\n--- [Verification] Reading Smart Contract State ---");

    try {
        // Read from public mapping
        const savedPrice = await zkOracle.prices(assetId, timestamp);
        console.log(`Price in mapping: ${ethers.formatEther(savedPrice)}%`);

        if (savedPrice > 0n) {
            console.log("SUCCESS: Price was written and verified on-chain.");
        } else {
            console.log("FAILURE: Price is 0 in storage.");
        }
    } catch (err) {
        console.error("Error reading state:", err.message);
    }

    console.log("\n--- Simulation Complete ---");
}

main()
    .then(() => process.exit(0))
    .catch((error) => {
        console.error(error);
        process.exit(1);
    });
