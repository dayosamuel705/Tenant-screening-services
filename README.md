# Tenant Screening Services

## Overview

The Tenant Screening Services platform is a blockchain-based rental property system that conducts background checks, credit verification, and rental history validation for landlords, providing comprehensive tenant screening with transparent audit trails.

## Purpose

- **Conduct Background Checks**: Criminal history and public records verification
- **Verify Credit History**: Credit scores and financial background assessment
- **Validate Rental References**: Previous landlord contact and rental history
- **Assess Risk Scores**: Comprehensive tenant risk evaluation
- **Generate Screening Reports**: Complete tenant evaluation summaries

## Key Features

### Background Checks
- Criminal record searches
- Public records verification
- Identity confirmation
- Employment verification

### Credit Verification
- Credit score assessment
- Payment history analysis
- Debt-to-income calculations
- Financial risk evaluation

### Rental History
- Previous landlord references
- Rental payment history
- Eviction record checks
- Lease violation tracking

### Risk Assessment
- Composite risk scoring
- Approval recommendations
- Red flag identification
- Custom screening criteria

## Smart Contract

The `tenant-screener` contract manages screening requests, background checks, credit reports, rental history, and risk assessments for transparent tenant evaluation.

## Getting Started

```bash
git clone https://github.com/dayosamuel705/Tenant-screening-services.git
cd Tenant-screening-services
npm install
clarinet check
```

## Contract Functions

**Administrative:**
- `initiate-screening`: Start tenant screening process
- `submit-background-check`: Record background verification
- `submit-credit-report`: Log credit assessment
- `approve-screening`: Finalize screening decision

**Query:**
- `get-screening-status`: Check screening progress
- `get-risk-score`: Retrieve tenant risk assessment
- `get-screening-report`: Access complete evaluation

## License

MIT License

## Support

Contact: dayosamuel705@gmail.com

Built with Clarity on Stacks blockchain.
