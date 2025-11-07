## Description

This PR implements the tenant-screener smart contract providing comprehensive tenant screening with background checks, credit verification, rental history validation, and automated risk assessment.

## Features

- Background check system with criminal records, identity, employment verification
- Credit report tracking with scores and financial risk assessment
- Rental history validation with eviction and payment records
- Automated composite risk scoring (427 lines)
- Three-tier risk classification (low/medium/high)

## Contract

`contracts/tenant-screener.clar`

- **Lines**: 427
- **Public Functions**: 5
- **Read-Only Functions**: 7
- **Private Functions**: 5
- **Maps**: 5
- **Automated risk calculation** when all checks complete

Clarity 2.0, Epoch 2.5
