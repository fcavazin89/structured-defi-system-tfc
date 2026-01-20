const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("StructuredDeFiToken", function () {
  let token;
  let owner;
  let addr1;

  beforeEach(async function () {
    [owner, addr1] = await ethers.getSigners();

    const TokenFactory = await ethers.getContractFactory("StructuredDeFiToken");
    token = await TokenFactory.deploy();
    await token.waitForDeployment();
  });

  describe("Deployment", function () {
    it("Should set the right owner", async function () {
      expect(await token.owner()).to.equal(owner.address);
    });

    it("Should have the correct name and symbol", async function () {
      expect(await token.name()).to.equal("Structured DeFi Token");
      expect(await token.symbol()).to.equal("SDEFI");
    });
  });

  describe("Minting", function () {
    it("Should allow owner to mint tokens", async function () {
      await token.mint(addr1.address, 1000);
      expect(await token.balanceOf(addr1.address)).to.equal(1000);
    });

    it("Should not allow non-owner to mint tokens", async function () {
      await expect(
        token.connect(addr1).mint(addr1.address, 1000)
      ).to.be.revertedWithCustomError(token, "OwnableUnauthorizedAccount");
    });
  });

  describe("Burning", function () {
    it("Should allow users to burn their own tokens", async function () {
      await token.mint(addr1.address, 1000);
      await token.connect(addr1).burn(500);
      expect(await token.balanceOf(addr1.address)).to.equal(500);
    });
  });
});