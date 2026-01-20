async function main() {
  const [deployer] = await ethers.getSigners();

  console.log("========================================");
  console.log("USFP - Unified Structured Finance Protocol");
  console.log("========================================");
  console.log("Deploying contracts with the account:", deployer.address);
  console.log("Account balance:", (await deployer.provider.getBalance(deployer.address)).toString());
  console.log("");

  // 1. Deploy Mock ZKVerifier (for testing)
  console.log("1. Deploying MockZKVerifier...");
  const MockZKVerifier = await ethers.getContractFactory("MockZKVerifier");
  const mockVerifier = await MockZKVerifier.deploy();
  await mockVerifier.waitForDeployment();
  const mockVerifierAddress = await mockVerifier.getAddress();
  console.log("   MockZKVerifier deployed to:", mockVerifierAddress);

  // 2. Deploy IdentityRegistry (token version - simplified)
  console.log("2. Deploying IdentityRegistry...");
  const IdentityRegistry = await ethers.getContractFactory("contracts/token/IdentityRegistry.sol:IdentityRegistry");
  const identityRegistry = await IdentityRegistry.deploy();
  await identityRegistry.waitForDeployment();
  const identityRegistryAddress = await identityRegistry.getAddress();
  console.log("   IdentityRegistry deployed to:", identityRegistryAddress);

  // 3. Deploy ZKOracle
  console.log("3. Deploying ZKOracle...");
  const ZKOracle = await ethers.getContractFactory("ZKOracle");
  const zkOracle = await ZKOracle.deploy(mockVerifierAddress, deployer.address);
  await zkOracle.waitForDeployment();
  const zkOracleAddress = await zkOracle.getAddress();
  console.log("   ZKOracle deployed to:", zkOracleAddress);

  // 4. Deploy PayoffEngine
  console.log("4. Deploying PayoffEngine...");
  const PayoffEngine = await ethers.getContractFactory("PayoffEngine");
  const payoffEngine = await PayoffEngine.deploy(zkOracleAddress, deployer.address);
  await payoffEngine.waitForDeployment();
  const payoffEngineAddress = await payoffEngine.getAddress();
  console.log("   PayoffEngine deployed to:", payoffEngineAddress);

  // 5. Deploy USFDN Token
  console.log("5. Deploying USFDN Token...");
  const USFDN = await ethers.getContractFactory("USFDN");
  const productId = ethers.keccak256(ethers.toUtf8Bytes("USFDN-DEBENTURE-001"));
  const documentHash = "QmTestDocumentHash123";
  const usfdn = await USFDN.deploy(
    "USFDN Structured Note",  // name
    "USFDN",                  // symbol
    productId,                // productId
    deployer.address,         // controller
    identityRegistryAddress,  // identityRegistry
    documentHash,             // documentHash
    0                         // assetClass (DEBENTURE)
  );
  await usfdn.waitForDeployment();
  const usfdnAddress = await usfdn.getAddress();
  console.log("   USFDN deployed to:", usfdnAddress);

  // 6. Deploy RLAMM (Regulated Liquidity AMM)
  console.log("6. Deploying RLAMM...");
  const RLAMM = await ethers.getContractFactory("RLAMM");
  const rlamm = await RLAMM.deploy(
    identityRegistryAddress,  // identityRegistry
    usfdnAddress,             // stablecoin (using USFDN as placeholder)
    deployer.address          // controller
  );
  await rlamm.waitForDeployment();
  const rlammAddress = await rlamm.getAddress();
  console.log("   RLAMM deployed to:", rlammAddress);

  // 7. Deploy ZKBridge
  console.log("7. Deploying ZKBridge...");
  const ZKBridge = await ethers.getContractFactory("ZKBridge");
  const zkBridge = await ZKBridge.deploy(
    mockVerifierAddress,      // zkVerifier
    identityRegistryAddress,  // identityRegistry
    deployer.address,         // controller
    deployer.address          // emergencyAdmin
  );
  await zkBridge.waitForDeployment();
  const zkBridgeAddress = await zkBridge.getAddress();
  console.log("   ZKBridge deployed to:", zkBridgeAddress);

  // 8. Deploy legacy StructuredDeFiToken (from original deploy script)
  console.log("8. Deploying StructuredDeFiToken (legacy)...");
  const Token = await ethers.getContractFactory("StructuredDeFiToken");
  const token = await Token.deploy(); // No arguments for this constructor
  await token.waitForDeployment();
  const tokenAddress = await token.getAddress();
  console.log("   StructuredDeFiToken deployed to:", tokenAddress);

  // 9. Deploy StructuredDefiVault
  console.log("9. Deploying StructuredDefiVault...");
  const Vault = await ethers.getContractFactory("StructuredDefiVault");
  const vault = await Vault.deploy(tokenAddress, tokenAddress); // Only stakeToken and rewardToken needed
  await vault.waitForDeployment();
  const vaultAddress = await vault.getAddress();
  console.log("   StructuredDefiVault deployed to:", vaultAddress);

  console.log("");
  console.log("========================================");
  console.log("Deployment Summary");
  console.log("========================================");
  console.log({
    MockZKVerifier: mockVerifierAddress,
    IdentityRegistry: identityRegistryAddress,
    ZKOracle: zkOracleAddress,
    PayoffEngine: payoffEngineAddress,
    USFDN: usfdnAddress,
    RLAMM: rlammAddress,
    ZKBridge: zkBridgeAddress,
    StructuredDeFiToken: tokenAddress,
    StructuredDefiVault: vaultAddress
  });
  console.log("========================================");
  console.log("Deployment completed successfully!");
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });