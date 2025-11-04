# Stakease

## Overview

**Stakease** is an automated royalty distribution smart contract that manages creative works and transparently allocates royalties among contributors based on predefined ownership percentages. It ensures accurate and trustless revenue sharing, eliminating manual tracking or intermediary errors.

## Key Features

* **Automated Royalty Distribution:** Automatically allocates royalties among rights holders.
* **Ownership Management:** Enables the originator to add new rights holders and define their ownership shares.
* **Transparent Accounting:** Tracks all creative works, ownership percentages, and accumulated revenues.
* **Secure Withdrawals:** Allows rights holders to withdraw their pending payments safely.
* **Commission-Based Model:** Deduces commissions from revenues based on customizable rates per creative work.

## Core Components

### 1. **Data Structures**

* **`creative-works`**: Stores details about each registered work, including the originator, title, commission rate, and total revenue.
* **`rights-holders`**: Maps rights holders to their ownership percentages for each work.
* **`pending-payments`**: Tracks unpaid balances for each principal (rights holder).

### 2. **Contract Variables**

* **`work-id-counter`**: Keeps count of registered creative works.
* **`platform-admin`**: Stores the principal who deployed or administers the contract.

### 3. **Functional Modules**

* **Work Registration:**

  * `register-creative-work` allows creators to register a new work and set a commission rate.
* **Rights Management:**

  * `add-rights-holder` lets the originator assign a share of ownership to additional participants.
* **Commission Distribution:**

  * `distribute-commission` processes payment inflows, calculates commissions, and allocates them among rights holders.
* **Withdrawals:**

  * `withdraw-payments` enables rights holders to claim their accumulated royalties.

### 4. **Private Function**

* **`allocate-payment`**: Handles internal calculation and assignment of each stakeholder’s payment share.

### 5. **Read-Only Functions**

* `get-creative-work-details`: Retrieves information about a registered creative work.
* `get-rights-holder-share`: Returns a rights holder’s ownership percentage.
* `get-pending-payments`: Displays pending payouts for a specific principal.

## Error Codes

* **u100–u106**: Handle invalid authorization, share allocation, fund insufficiency, and transfer issues.

## Summary

**Stakease** provides a streamlined and decentralized framework for managing intellectual property royalties. It ensures fair, verifiable, and automatic payment distribution among collaborators, empowering creators to manage rights and revenues transparently on-chain.
