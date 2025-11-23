# 🔏 DefiNotary

**DefiNotary** is a decentralized notary system built with Solidity and Foundry. It allows users to register and certify peer-to-peer agreements directly on-chain — no intermediaries required.

This DApp provides verifiable, immutable records for:

- 🏠 Real estate sales
- 🚗 Vehicle sales
- 🤝 Loans between individuals

All interactions are validated and timestamped, ensuring transparency, authenticity, and security on the blockchain.

---

## ⚙️ Tech Stack

- **Solidity 0.8.24**
- **Foundry (Forge)** – smart contract development & testing framework
- **forge-std** – testing utilities (cheat codes, assertions, fuzzing)

---

## 📦 Project Structure

```bash
DefiNotary/
├── lib/                         # Dependencies (forge-std)
├── script/                     
├── src/
│   └── DefiNotary.sol           # Main smart contract
├── test/
│   └── DefiNotaryFuzz.t.sol     # Fuzzing tests
│   ├── DefiNotaryProperty.t.sol # Unit tests for property module
├── foundry.toml                # Foundry project configuration
└── README.md                   # Project documentation
└── ERRORS.md                   # Project code errors requires
