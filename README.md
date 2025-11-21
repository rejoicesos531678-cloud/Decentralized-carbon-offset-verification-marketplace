# Decentralized Carbon Offset Verification Marketplace

## Overview

This project implements a decentralized marketplace for tokenized carbon credits with transparent provenance and verification. It targets voluntary carbon markets, where trust, auditability, and high-quality verification are critical.

Projects register on-chain, issue credits after third-party verification, trade those credits, and finally retire them when used. The system keeps an immutable record of project metadata, issuance, transfers, and retirement.

A portfolio of 200 reforestation projects across 15 countries and 3,000 corporate buyers can use this system to register projects, mint verified credits, trade them, and publicly retire them when claimed.

## Architecture

The Clarinet workspace is organized as:

- `Clarinet.toml` – Clarinet project configuration
- `contracts/` – Clarity smart contracts
- `settings/` – network configuration
- `tests/` – test scaffolding
- `package.json`, `tsconfig.json` – tooling for tests/scripts

The system is conceptually split into four independent contracts (no traits or cross-contract calls):

- `project-registry`
- `credit-minting`
- `credit-market`
- `retirement-and-audit-log`

## Contracts

### `project-registry`

Registers carbon projects with baseline methodology, location, and monitoring plans. Links to off-chain MRV (measurement, reporting, verification) data via hash or URI fields.

### `credit-minting`

Issues batch-based carbon credit tokens once a verifier submits an approved report that meets methodology rules. In this simplified version, it records mint events and total supply without implementing a full fungible token standard.

### `credit-market`

Enables listing and trading of tokenized credits in a lightweight order-board style. Buyers and sellers can post orders referencing specific credit batches and agree on a price off-chain, while the contract keeps a canonical log of listings and settlements.

### `retirement-and-audit-log`

Permanently retires credits when claimed and exposes an immutable audit trail linking buyers to retired volumes. This provides a public ledger of claims that external auditors can verify.

## Branching strategy

- `main`: Clarinet initialization files, configuration, and this README.
- `development`: All contract implementations and further work.

## Development notes

- Contracts are written in Clarity (`.clar`) and validated with `clarinet check`.
- No traits or cross-contract calls are used; contracts are self-contained, and integration is handled off-chain.
- Read-only functions expose project, credit, and retirement metadata for analytics and audit.

## Getting started

From the project root:

1. Install dependencies (if needed):
   - `npm install`
2. Run checks:
   - `clarinet check`
3. Run tests (once implemented):
   - `npm test`

