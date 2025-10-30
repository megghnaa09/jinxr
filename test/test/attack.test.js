const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("VulnerablePool reentrancy exploit", function () {
  let owner, attackerSigner, user;
  let pool, attacker;

  beforeEach(async function () {
    [owner, attackerSigner, user] = await ethers.getSigners();

    const VulnerablePool = await ethers.getContractFactory("VulnerablePool", owner);
    pool = await VulnerablePool.deploy();
    await pool.deployed();

    // fund pool with owner funds to make exploit interesting
    await owner.sendTransaction({ to: pool.address, value: ethers.utils.parseEther("10") });

    // deploy attacker
    const Attacker = await ethers.getContractFactory("Attacker", attackerSigner);
    attacker = await Attacker.deploy(pool.address);
    await attacker.deployed();
  });

  it("attacker drains vulnerable pool", async function () {
    const poolBalBefore = await ethers.provider.getBalance(pool.address);
    console.log("Pool balance before:", ethers.utils.formatEther(poolBalBefore));

    // attacker deposits 1 ETH and starts attack
    const depositAmt = ethers.utils.parseEther("1");
    const tx = await attacker.connect(attackerSigner).startAttack({ value: depositAmt });
    await tx.wait();

    const poolBalAfter = await ethers.provider.getBalance(pool.address);
    console.log("Pool balance after:", ethers.utils.formatEther(poolBalAfter));

    // Expect pool to be drained significantly
    expect(poolBalAfter).to.be.lt(ethers.utils.parseEther("1")); // pool drained to <1 ETH
  });
});
