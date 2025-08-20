# Specialty Food Import and Export Smart Contract System

A comprehensive blockchain-based system for managing specialty food import and export operations using Clarity smart contracts on the Stacks blockchain.

## Overview

This system provides a complete solution for specialty food traders, importers, and exporters to manage their operations with transparency, traceability, and regulatory compliance. The platform handles everything from product registration to final delivery tracking.

## Core Features

### 🍯 Product Registry & Traceability
- Register specialty food products with detailed metadata
- Track organic certifications and quality standards
- Maintain complete supply chain history
- Support for batch tracking and lot numbers

### 📋 Customs Documentation Management
- Digital customs declaration processing
- Automated compliance checking
- Document verification and storage
- Multi-jurisdiction regulatory support

### ❄️ Cold Chain Logistics Tracking
- Real-time temperature monitoring
- Quality preservation verification
- Automated alerts for temperature breaches
- Chain of custody documentation

### 💱 Pricing & Currency Exchange
- Multi-currency pricing support
- Real-time exchange rate integration
- Transparent fee calculation
- Payment milestone tracking

### ⚖️ Regulatory Compliance
- International food safety standards
- Automated compliance verification
- Certification management
- Audit trail maintenance

## Smart Contract Architecture

The system consists of five interconnected smart contracts:

1. **Food Registry Contract** (`food-registry.clar`)
    - Product registration and metadata management
    - Batch tracking and traceability
    - Quality certifications

2. **Customs Documentation Contract** (`customs-docs.clar`)
    - Customs declaration processing
    - Document verification
    - Regulatory compliance tracking

3. **Cold Chain Logistics Contract** (`cold-chain.clar`)
    - Temperature monitoring
    - Quality preservation tracking
    - Chain of custody management

4. **Pricing Exchange Contract** (`pricing-exchange.clar`)
    - Multi-currency pricing
    - Exchange rate management
    - Fee calculation and tracking

5. **Regulatory Compliance Contract** (`regulatory-compliance.clar`)
    - Compliance verification
    - Certification management
    - Audit trail maintenance

## Key Benefits

- **Transparency**: Complete visibility into the supply chain
- **Traceability**: Track products from origin to destination
- **Compliance**: Automated regulatory compliance checking
- **Efficiency**: Streamlined documentation and processing
- **Trust**: Immutable record keeping on blockchain

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm for testing
- Basic understanding of Clarity smart contracts

### Installation
\`\`\`bash
git clone <repository-url>
cd specialty-food-contracts
npm install
clarinet check
\`\`\`

### Testing
\`\`\`bash
npm test
\`\`\`

### Deployment
\`\`\`bash
clarinet deploy --testnet
\`\`\`

## Contract Interactions

### Registering a Food Product
```clarity
(contract-call? .food-registry register-product 
  "Organic Honey" 
  "Premium wildflower honey from New Zealand" 
  u1000 
  "organic,honey,wildflower")
