
A blockchain-based public registry for corporate carbon emissions reporting and verification. This system enables companies to transparently record and track their carbon footprint data on-chain, providing stakeholders with immutable access to environmental impact information.

## Overview

The Carbon Transparency Registry creates a decentralized platform where organizations can register, submit emissions data, and maintain a verifiable history of their environmental performance. All data is stored on the blockchain, ensuring transparency and accountability.

## Core Features

### Company Registration
- Organizations register with verified wallet addresses
- Each company receives a unique on-chain identifier
- Registration includes company metadata and verification status
- Administrative controls for managing company registrations

### Emissions Reporting
- Periodic submission of carbon emissions data by scope (1, 2, and 3)
- Timestamped records for historical tracking
- Support for multiple reporting periods per company
- Immutable audit trail of all submissions

### Data Verification
- Multi-level verification system for emissions reports
- Authorized verifiers can validate submitted data
- Verification status tracking for each report
- Administrative oversight of verifier permissions

### Public Transparency
- Anyone can query company emissions data
- Historical emissions trends available on-chain
- Aggregate statistics across all registered companies
- Public access to verification statuses

### Administrative Controls
- Contract owner management capabilities
- Verifier authorization and revocation
- Company registration approval process
- System-wide configuration management

## Technical Architecture

### Data Structures

**Company Registry**: Maps company identifiers to registration details including name, wallet address, verification status, and registration timestamp.

**Emissions Reports**: Stores detailed emissions data linked to companies and reporting periods, including scope 1, 2, and 3 emissions with verification status.

**Verifier Registry**: Maintains authorized verifiers who can validate emissions submissions.

**Reporting Periods**: Tracks sequential reporting cycles for each company.

### Security Model

- Owner-only functions for critical administrative operations
- Verifier authorization required for data validation
- Company-specific permissions for emissions submissions
- Read-only public access to transparency data

## Usage

### For Companies
1. Register your organization through the contract
2. Submit emissions data for each reporting period
3. Track your verification status
4. Maintain historical records

### For Verifiers
1. Receive authorization from contract administrator
2. Review submitted emissions reports
3. Validate data accuracy and completeness
4. Update verification status on-chain

### For Stakeholders
1. Query any registered company's emissions data
2. View historical trends and patterns
3. Check verification status of reports
4. Access aggregate environmental impact data

## Development

### Prerequisites
- Clarinet CLI installed
- Basic understanding of Clarity smart contracts

### Setup
```bash
clarinet check
clarinet test
```

### Project Structure
```
carbon-transparency-registry/
├── contracts/
│   └── carbon-registry.clar
├── tests/
├── settings/
├── docs/
└── README.md
```

## Smart Contract Functions

### Public Functions
- `register-company`: Register a new company in the registry
- `submit-emissions-report`: Submit carbon emissions data for a period
- `verify-report`: Mark a report as verified (verifiers only)
- `authorize-verifier`: Add a new authorized verifier (owner only)
- `revoke-verifier`: Remove verifier authorization (owner only)

### Read-Only Functions
- `get-company-info`: Retrieve company registration details
- `get-emissions-report`: Fetch specific emissions report
- `get-company-total-emissions`: Calculate total emissions for a company
- `get-latest-report`: Get most recent emissions submission
- `is-verifier`: Check if an address is an authorized verifier
- `get-company-report-count`: Get number of reports submitted

## Data Types

### Emissions Scopes
- **Scope 1**: Direct emissions from owned or controlled sources
- **Scope 2**: Indirect emissions from purchased energy
- **Scope 3**: All other indirect emissions in the value chain

### Verification Levels
- **Unverified**: Awaiting validation
- **Verified**: Validated by authorized verifier
- **Pending**: Under review

## License

MIT License

## Contributing

This is an open transparency initiative. Contributions and improvements are welcome.
