import type { HardhatUserConfig } from "hardhat/config";

// BNB Smart Chain TESTNET only (chainId 97). No mainnet network is defined.
// PRIVATE_KEY, if used, must be a throwaway testnet-only key set locally in
// your shell/.env - never commit it and never paste it into chat.
const config: HardhatUserConfig = {
  solidity: {
    version: "0.8.27",
    settings: { optimizer: { enabled: true, runs: 800 }, viaIR: true, evmVersion: "cancun" },
  },
  networks: {
    bscTestnet: {
      type: "http",
      chainId: 97,
      url: process.env.BSC_TESTNET_RPC_URL ?? "https://data-seed-prebsc-1-s1.bnbchain.org:8545",
      accounts: process.env.PRIVATE_KEY ? [process.env.PRIVATE_KEY] : [],
    },
  },
};

export default config;
