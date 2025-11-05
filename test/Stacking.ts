import assert from "node:assert/strict";
import { describe, it } from "node:test";

import { network } from "hardhat";
import { parseEther } from "viem";

describe("Staking", async function () {
  const { viem } = await network.connect();
  const publicClient = await viem.getPublicClient();

  it("Should allow a user to stake and withdraw", async function () {
    const staking = await viem.deployContract("Staking", [0n]); 
    const [deployer, user] = await viem.getWalletClients();

    const deploymentBlockNumber = await publicClient.getBlockNumber();

    await user.sendTransaction({
      to: staking.address,
      value: parseEther("0.1"),
    });

    let balance = await staking.read.balanceOf([user.account.address]);
    assert.equal(balance.toString(), parseEther("0.1").toString());

    await staking.write.withdraw([0n], { account: user.account });

    balance = await staking.read.balanceOf([user.account.address]);
    assert.equal(balance.toString(), "0");

const events = await publicClient.getContractEvents({
  address: staking.address,
  abi: staking.abi,
  eventName: "Staked", 
  fromBlock: deploymentBlockNumber,
  strict: true,
});


    assert(events.length > 0, "Stake events should be emitted");
  });

 it("Only owner can set the fee", async function () {
  const staking = await viem.deployContract("Staking", [0n]);
  const [owner, user] = await viem.getWalletClients();

  await staking.write.setFee([50n], { account: owner.account });
  const fee = await staking.read.feeBasisPoints();
  assert.strictEqual(fee, 50n); 

  let reverted = false;
  try {
    await staking.write.setFee([100n], { account: user.account });
  } catch (err) {
    reverted = true;
  }
  assert(reverted, "Non-owner should not be able to set fee");
});

});
