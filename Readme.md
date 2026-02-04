<div align="center">

<span style="font-size: 100px;">🛡️</span>

# Whitelisted Vault

<!-- Typing Animation -->
<a href="https://git.io/typing-svg">
  <img src="https://readme-typing-svg.demolab.com?font=Fira+Code&weight=600&size=22&duration=3000&pause=1000&color=8A2BE2&center=true&vCenter=true&width=500&lines=Exclusive+Access.;Absolute+Control.;Uncompromised+Security.;The+Fortress+for+Your+Digital+Assets." alt="Typing SVG" />
</a>

<br/>

<!-- BADGES -->
![Aptos](https://img.shields.io/badge/Aptos-Testnet-000000?style=for-the-badge&logo=aptos&logoColor=white)
![Move](https://img.shields.io/badge/Language-Move-blueviolet?style=for-the-badge&logo=rust)
![License](https://img.shields.io/badge/License-MIT-green?style=for-the-badge)

<p align="center">
  <a href="#-about-the-project">About</a> •
  <a href="#-architecture">Architecture</a> •
  <a href="#-features">Features</a> •
  <a href="#-quick-start">Quick Start</a> •
  <a href="#-cli-cheatsheet">Cheatsheet</a>
</p>

</div>

---

## 💎 About The Project

**Imagine a bank vault that only opens for a select few.**

In the chaotic world of decentralized finance, public access is the default. **Whitelisted Vault** flips the script. It is an **elite, invite-only treasury** designed for high-stakes environments where security is paramount and exclusivity is mandatory.

We have engineered a smart contract that acts as a **digital bouncer**:
*   **If you're on the list**, the doors open seamlessly.
*   **If you're not**, you don't even exist to the protocol.

Whether you are managing a **Private Investment Club**, a **KYC-Compliant Fund**, or a **Corporate Treasury**, this vault provides the granite-solid foundation you need to sleep soundly at night.

> *"Security isn't a feature; it's our foundation."*

---

## 🏛️ Architecture

We leverage the **Move** language's resource-oriented architecture to create a secure environment.

### 🧠 Logic Flow
```mermaid
graph LR
    subgraph "Admin Zone"
    A[👑 Admin] -->|1. Whitelist| W{Whitelist Registry}
    A -->|2. Manage| C[Vault Config]
    A -->|Emergency| E[Withdraw Funds]
    end

    subgraph "User Zone"
    U[👤 User] -->|Check Status| W
    U -->|3. Deposit APT/FA| V[💰 Vault Treasury]
    end

    W -.->|Guard| V
    style A fill:#f9f,stroke:#333,stroke-width:2px
    style V fill:#bbf,stroke:#333,stroke-width:2px
```

### 📂 Project Structure
```text
whitelisted_vault/
├── 📄 Move.toml          # Project Manifest
├── 📁 sources/           # 🧠 Smart Contract Logic
│   └── 📜 vault.move     # Core Logic (Whitelist, Deposits, Treasury)
├── 📁 tests/             # 🧪 Unit Tests
└── 📜 Readme.md          # You are here
```

---

## 🌟 Features

| Feature | Description | Power Level |
| :--- | :--- | :---: |
| **🛡️ Ironclad Gatekeeping** | Zero-tolerance policy. Only explicitly whitelisted addresses can deposit. | ⭐⭐⭐⭐⭐ |
| **⚡ Bulk Operations** | Onboard or delist hundreds of users in a single transaction. | ⭐⭐⭐⭐⭐ |
| **🪙 Multi-Asset Core** | Native support for **APT** coins and the new **Fungible Asset (FA)** standard. | ⭐⭐⭐⭐ |
| **🏗️ Segregated Storage** | Vault funds and Whitelist data live in separate, secure resource accounts. | ⭐⭐⭐⭐⭐ |
| **🔍 Full Auditability** | On-chain events for every deposit, listing, and removal. | ⭐⭐⭐⭐ |

---

## 🚀 Quick Start

Initialize your fortress in **3 simple steps**.

### 1️⃣ Clone & Inspect
```bash
git clone https://github.com/yourusername/whitelisted_vault.git
cd whitelisted_vault
```

### 2️⃣ Build the Citadel
Compile the move modules to ensure integrity.
```bash
aptos move compile
```

### 3️⃣ Verify Security
Run the battle-tested suite of unit tests.
```bash
aptos move test
```
> **Success:** `Total tests: 9; passed: 9; failed: 0`

---

## 🎮 CLI Cheatsheet

Copy-paste commands to manage your vault directly from the terminal.

### 👑 Admin Commands

**🟢 Add User to Whitelist**
```bash
aptos move run --function-id 'default::whitelisted_vault::whitelist_address' \
  --args 'address:0xUSER_ADDR'
```

**🚀 Bulk Add Users (Batch)**
```bash
aptos move run --function-id 'default::whitelisted_vault::bulk_whitelist_address' \
  --args 'vector<address>:0xUSER1,0xUSER2,0xUSER3'
```

**🔴 Delist User**
```bash
aptos move run --function-id 'default::whitelisted_vault::delist_address' \
  --args 'address:0xUSER_ADDR'
```

**💸 Emergency Withdraw**
```bash
aptos move run --function-id 'default::whitelisted_vault::admin_withdraw' \
  --args 'u64:1000000'
```

### 👤 User Commands

**💰 Deposit Funds (APT)**
```bash
aptos move run --function-id 'default::whitelisted_vault::deposit' \
  --args 'u64:5000000' # 0.05 APT
```

---

## 🔍 Error Dictionary

If the Vault rejects you, here is why.

| Code | Error Name | Meaning |
|:---:|:--- |:--- |
| `1` | `E_IS_NOT_ADMIN` | 🛑 **STOP.** You are not the King (Admin). |
| `2` | `E_ALREADY_EXIST` | ⚠️ Address is already on the list. |
| `3` | `E_NOT_EXIST` | 👻 Cannot remove ghost (address not found). |
| `4` | `E_NOT_WHITELISTED` | 🔒 **ACCESS DENIED.** You are not on the list. |
| `5` | `E_INSUFFICIENT_FUNDS` | 📉 Vault balance is too low for withdrawal. |

---

<div align="center">

<img src="https://media.giphy.com/media/v1.Y2lkPTc5MGI3NjExM3Z5a2Z5a2Z5a2Z5a2Z5a2Z5a2Z5a2Z5/3o7TKSjRrfIPjeiVyQ/giphy.gif" width="50">

**Secured by Move.** *Built for the Future.*

</div>
