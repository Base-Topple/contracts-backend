import { network } from "hardhat";

async function main() {
  try {
    const { viem } = await network.connect({
      network: "hardhatOp",
      chainType: "op",
    });

    console.log("Connected to the Optimism chain type");

    const publicClient = await viem.getPublicClient();
    const [senderClient] = await viem.getWalletClients();

    const senderAddress = senderClient.account.address;
    console.log("Sending 1 wei from", senderAddress, "to itself");

    const l1Gas = await publicClient.estimateL1Gas({
      account: senderAddress,
      to: senderAddress,
      value: 1n,
    });
    console.log("Estimated L1 gas:", l1Gas);

    const txHash = await senderClient.sendTransaction({
      to: senderAddress,
      value: 1n,
    });

    console.log("Transaction sent with hash:", txHash);

    const receipt = await publicClient.waitForTransactionReceipt({
      hash: txHash,
    });

    console.log("Transaction confirmed:", receipt);
  } catch (error) {
    console.error("Error sending transaction:", error);
  }
}

main();
