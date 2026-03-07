# AGRICON - Blockchain Contract Farming System

AGRICON is a local Ethereum dApp that manages contract farming agreements between a buyer and a farmer.

It demonstrates a full on-chain workflow:
1. Buyer creates a contract
2. Farmer accepts it
3. Buyer pays advance
4. Farmer marks delivery
5. Buyer releases final payment

## Overview

AGRICON is built as a Web3-enabled React app connected to a Solidity smart contract.  
The smart contract acts as the source of truth for state transitions, user permissions, and ETH payment logic.

## Tech Stack

- Frontend: React.js, Web3.js, Bootstrap
- Smart Contract: Solidity
- Local Blockchain: Ganache
- Wallet: MetaMask
- Deployment & Compile: Remix IDE
- Runtime/Tooling: Node.js, npm

## Project Structure

```text
agricon/
  contracts/
    Agricon.sol              # Solidity smart contract
  src/
    App.js                   # Main dApp UI and interaction logic
    blockchain.js            # Blockchain helper loader
    AgriconABI.json          # Contract ABI (from Remix compile output)
    config.js                # Chain/address config
    index.js
  .env.example               # Sample environment variable format
  package.json
```

## Smart Contract Logic (Core)

The contract stores each farming agreement in:
- `struct ContractDetails`
- `mapping(uint256 => ContractDetails) public contracts`
- `uint256 public contractCount`

Lifecycle:
- `Status.Created`
- `Status.Accepted`
- `Status.Delivered`
- `Status.Completed`

Main functions:
- `createContract(address farmer, string cropName, uint quantity, uint price)`
- `acceptContract(uint id)`
- `payAdvance(uint id)` payable
- `markDelivered(uint id)`
- `releasePayment(uint id)` payable

Security/business checks include:
- role-based access (`buyer` vs `farmer`)
- status transition checks
- ETH validation for advance/final payments

## Frontend-Web3 Integration

Frontend flow:
1. Connect MetaMask (`eth_requestAccounts`)
2. Read and validate chain id (`eth_chainId`)
3. Ensure Ganache network (`0x539` for 1337, `0x1691` for 5777)
4. Build contract instance from ABI + address
5. Validate deployed bytecode at address (`eth_getCode`)
6. Send transactions through `contract.methods.<fn>().send(...)`

Payable calls include:
- `.send({ from, value: web3.utils.toWei(amountEth, "ether") })`

## Setup Instructions (Local Development)

## 1) Install dependencies

```bash
npm install
```

## 2) Start Ganache

Keep Ganache running and note:
- RPC URL (usually `http://127.0.0.1:7545`)
- Chain ID (1337 or 5777)

## 3) Configure MetaMask

Add/select custom network:
- RPC URL: `http://127.0.0.1:7545`
- Chain ID: match Ganache chain id exactly
- Currency: `ETH`

Import a funded Ganache account private key into MetaMask.

## 4) Deploy contract in Remix

1. Open `contracts/Agricon.sol` in Remix
2. Compile
3. Deploy using `Injected Provider - MetaMask`
4. Ensure MetaMask is on Ganache network while deploying
5. Copy deployed contract address

## 5) Configure frontend contract address

Preferred:
1. Create `.env` in project root
2. Add:

```env
REACT_APP_AGRICON_ADDRESS=0xYourDeployedContractAddress
```

Alternative:
- Use the Contract Connection card in UI and load address at runtime

## 6) Update ABI

Copy ABI from Remix (same compiled/deployed contract) into:
- `src/AgriconABI.json`

## 7) Run app

```bash
npm start
```

Open: `http://localhost:3000`

## Usage Flow

1. Connect wallet in MetaMask
2. Ensure app shows Ganache chain id (`0x539` or `0x1691`)
3. Load deployed contract address
4. Create contract (buyer)
5. Accept contract (farmer)
6. Pay advance (buyer)
7. Mark delivered (farmer)
8. Release final payment (buyer)

## Build

```bash
npm run build
```

## Troubleshooting

## Wrong network (`0x1`) shown in app

- MetaMask is on mainnet. Switch to local Ganache network.

## "No contract deployed at ... on selected network"

- Address has no bytecode on current chain.
- Redeploy in Remix on current Ganache session.
- Update address in `.env` or UI loader.

## MetaMask shows plain "Transfer request" instead of "Contract interaction"

- Usually ABI/address/network mismatch.
- Ensure all 3 match the same deployment:
  - deployed address
  - ABI from same compilation
  - correct chain id in MetaMask

## Ganache restart broke working setup

- Ganache often resets blockchain state and addresses.
- Redeploy contract and update address again.

## Notes for Reviewers

This is a foundational prototype focused on:
- correct blockchain state flow
- wallet-signed contract interactions
- deterministic local testing

Suggested future enhancements:
- contract status dashboard by ID
- event timeline viewer
- automated Solidity tests (Hardhat/Truffle)
- role-aware UX guidance and stronger validation

## License

For academic/project use. Add a formal license file if needed (MIT recommended).
