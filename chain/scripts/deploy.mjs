// Deploy VeilPayProof to BNB Smart Chain TESTNET (chainId 97) only.
// Run `npm run compile` first. Set PRIVATE_KEY locally (throwaway testnet
// wallet only) in your shell or a gitignored .env. Never paste it into chat,
// never commit it, never use a mainnet-funded key.
import { createPublicClient, createWalletClient, defineChain, http } from "viem";
import { privateKeyToAccount } from "viem/accounts";
import { readFileSync } from "node:fs";

const rpc = process.env.BSC_TESTNET_RPC_URL ?? "https://data-seed-prebsc-1-s1.bnbchain.org:8545";
const key = process.env.PRIVATE_KEY;
if (!key) { console.error("Set PRIVATE_KEY locally first (throwaway testnet wallet)."); process.exit(1); }

const bscTestnet = defineChain({
  id: 97, name: "BNB Smart Chain Testnet", nativeCurrency: { name: "tBNB", symbol: "tBNB", decimals: 18 },
  rpcUrls: { default: { http: [rpc] } },
  blockExplorers: { default: { name: "BscScan Testnet", url: "https://testnet.bscscan.com" } }, testnet: true,
});
const account = privateKeyToAccount(key.startsWith("0x") ? key : `0x${key}`);
const pub = createPublicClient({ chain: bscTestnet, transport: http(rpc) });
const chainId = await pub.getChainId();
if (chainId !== 97) { console.error(`Refusing: RPC chainId is ${chainId}, expected 97 (testnet).`); process.exit(1); }
const balance = await pub.getBalance({ address: account.address });
console.log("Deployer:", account.address, "balance (wei):", balance.toString());
if (balance === 0n) { console.error("No tBNB. Fund this address from the faucet first: https://testnet.bnbchain.org/faucet-smart"); process.exit(1); }

const artifact = JSON.parse(readFileSync(new URL("../artifacts/contracts/VeilPayProof.sol/VeilPayProof.json", import.meta.url), "utf8"));
const wallet = createWalletClient({ account, chain: bscTestnet, transport: http(rpc) });
const hash = await wallet.deployContract({ abi: artifact.abi, bytecode: artifact.bytecode });
console.log("Deploy tx:", `https://testnet.bscscan.com/tx/${hash}`);
const receipt = await pub.waitForTransactionReceipt({ hash });
console.log("VeilPayProof:", receipt.contractAddress);
console.log("Explorer:", `https://testnet.bscscan.com/address/${receipt.contractAddress}`);
console.log("Next: paste the contract address into testnet.html PROOF_CONTRACT and the README proof panel.");
