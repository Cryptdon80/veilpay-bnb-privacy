# VeilPay testnet guide — DoN test (26 Dec 2026)

Status: ready to test. Contract + Hardhat (Zama FHE, BNB Smart Chain **testnet chainId 97**) in `chain/`, proof panel in `testnet.html`, logo `assets/logo-1024.svg` (1024x1024), cover `assets/cover-1500x500.svg` (1500x500), demo script `DEMO-SCRIPT.md`. Compile proof: GitHub Actions workflow **Compile VeilPayProof** (`.github/workflows/compile.yml`) runs `npx hardhat compile` on every `chain/**` push.

Hard rules: **testnet only, no mainnet. Never paste a private key or seed phrase into chat, email, GitHub, or this guide.** Use a fresh throwaway wallet that has never held real funds.

## 1. Throwaway wallet (exact)
1. In MetaMask (or Rabby): account menu -> **Add account / Create a new account** -> name it `VeilPay testnet throwaway`. Do not reuse your main account. (A separate browser profile is even better.)
2. Add BNB Smart Chain Testnet if missing: Networks -> Add network manually -> Name `BNB Smart Chain Testnet`, RPC `https://data-seed-prebsc-1-s1.bnbchain.org:8545`, Chain ID `97`, Symbol `tBNB`, Explorer `https://testnet.bscscan.com`.
3. Switch to that network and confirm the wallet header shows chain **97 / tBNB** before every signature. If it shows 56, stop — that is mainnet.
4. Copy only the public address (`0x...`). The private key stays in the wallet; for the CLI deploy below you export it locally only (step 3.3).

## 2. Faucet (exact)
UPDATE 26 Dec 2026: the official BNB faucet now requires at least 0.002 BNB on mainnet, so DoN must NOT pay/buy mainnet BNB for this. Use a free no-mainnet-balance alternative instead (verified live 26 Dec 2026): 1. **thirdweb (first choice):** https://thirdweb.com/binance-testnet — BNB Smart Chain Testnet faucet, 0.01 tBNB/day, connect the throwaway wallet (chain 97). No mainnet-balance requirement was stated on the page. 2. **Zalalena (backup, no login):** https://faucet.zalalena.com/bsc — page states "No login - No balance required", claim 0.0005 tBNB, paste only the public throwaway address and complete the captcha. Small amount; repeat within its limits if needed. Do NOT use these for DoN (they also gate on mainnet funds, verified 26 Dec 2026): QuickNode https://faucet.quicknode.com/binance-smart-chain (requires a small mainnet balance) and Chainstack https://faucet.chainstack.com/bnb-testnet-faucet (requires 0.08 ETH on Ethereum mainnet, wallet history and an API key). Tatum also requires 0.001 BNB mainnet. Never enter a private key or seed phrase on any faucet site.
2. Claim to the throwaway public address only; confirm chain 97 / tBNB in the wallet before connecting or signing anything.
3. Wait ~1 minute, then check the address at https://testnet.bscscan.com — balance should show tBNB. No tBNB = deploy script refuses to run.

## 3. Compile + deploy + sign (exact)
```bash
git clone https://github.com/Cryptdon80/veilpay-bnb-privacy.git
cd veilpay-bnb-privacy/chain
npm install
npm run compile        # Hardhat compiles VeilPayProof.sol (Zama @fhevm/solidity)
```
1. Export the throwaway key **locally in your own terminal only** (MetaMask: account -> Account details -> Show private key; type it nowhere else):
   `export PRIVATE_KEY=0x...`  (Windows PowerShell: `$env:PRIVATE_KEY="0x..."`)
2. Deploy: `npm run deploy:testnet`
   - The script hard-refuses any RPC whose chainId is not **97**, prints deployer + balance, and stops if balance is 0.
   - Signing happens locally via the env key; no website asks you to sign, and nothing is sent to chat.
3. It prints `VeilPayProof: 0x...` plus `https://testnet.bscscan.com/address/0x...` and the deploy tx link. Open both; confirm contract creation succeeded on **testnet** BscScan.
4. Paste the contract address into `testnet.html` (the Contract line) and commit. That flips the proof panel from compile-ready to deployed.
5. Unset the key when done: `unset PRIVATE_KEY`.

## 4. Site proof panel test
1. Open the site, then `testnet.html`.
2. Click **Run read-only testnet test**. PASS = the public RPC reports chainId 97. This button never requests a signature or a key.
3. Demo flow: follow `DEMO-SCRIPT.md` (invoice -> commit -> pay -> audience switch -> proof packet -> tamper check).

## 5. X post draft (do not post until contract address is in)
> Prove the invoice was paid. Keep the deal private. 🧾🔐
> VeilPay uses Zama FHE on BNB Smart Chain testnet so invoice + paid amounts stay encrypted — the chain only sees a commitment and an encrypted paid-enough flag.
> Testnet proof: [site link] · Contract: [testnet.bscscan link]
> #BNBChain #Zama #FHE #privacy

Attach `assets/cover-1500x500.svg` (export PNG 1500x500) and use `assets/logo-1024.svg` as the profile/logo image (export PNG 1024x1024).

## Honest limits
- The web demo is still a local simulator for the invoice UX; the on-chain piece is `VeilPayProof` (encrypted amount + paid-enough check). Amounts are encrypted handles, not token transfers — no real funds move.
- Encrypted-input creation (relayer SDK) for `createInvoice`/`recordPayment` calls is the next integration step after deploy.
