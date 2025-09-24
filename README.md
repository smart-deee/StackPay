# StackPay: Decentralized Recurring Payments Protocol

## Overview
StackPay is a smart contract implementation for recurring payments and subscription management on the Stacks blockchain. Built with Clarity, it enables merchants to create subscription plans and users to manage their subscriptions in a decentralized manner.

## Features
- 🏪 **Merchant Features**
  - Create customizable subscription plans
  - Set pricing and billing periods
  - Deactivate plans when needed
  - Receive automatic payments

- 👥 **User Features**
  - Subscribe to available plans
  - Cancel subscriptions anytime
  - Automatic payment processing
  - Subscription status tracking

## Technical Details

### Core Functions

```clarity
create-plan (price uint) (period uint)
deactivate-plan (id uint)
subscribe (id uint)
cancel (id uint)
process-payment (id uint) (user principal)
```

### View Functions

```clarity
get-plan (id uint)
get-sub (id uint) (user principal)
```

### Error Codes
- `ERR-NOT-FOUND (u100)`: Resource not found
- `ERR-BAD-ARGS (u101)`: Invalid arguments
- `ERR-UNAUTHORIZED (u102)`: Unauthorized access
- `ERR-ALREADY (u103)`: Already exists
- `ERR-NOT-DUE (u104)`: Payment not due
- `ERR-INSUFFICIENT (u105)`: Insufficient funds
- `ERR-NOT-ACTIVE (u106)`: Resource not active

## Development

### Prerequisites
- Clarinet
- Node.js
- Git

### Installation
```bash
git clone https://github.com/yourusername/StackPay.git
cd StackPay
```

## Testing
Run the test suite using Clarinet:
```bash
clarinet test
```

## Security
- Principal-based authentication
- Automatic subscription cancellation on payment failure
- Active status checks
- Built-in error handling


Built with ❤️ for the Stacks ecosystem
