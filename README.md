# MyToken ERC-20

A custom ERC-20 token built while learning Solidity and Foundry.

This project is part of my smart contract development journey. I built it to practice core ERC-20 mechanics, testing in Foundry, fuzz testing, invariant testing, and deployment scripting.

## Features

- ERC-20 style token implementation
- Token transfers
- Allowance and `transferFrom` flow
- Token burning
- Owner-only minting
- Max supply limit
- Custom errors
- Unit, fuzz, and invariant tests

## Tech Stack

- Solidity `^0.8.28`
- Foundry

## Project Structure

- `src/MyToken.sol` - token contract
- `test/MyToken.t.sol` - unit tests
- `test/MyToken-2.t.sol` - extra unit and fuzz tests
- `test/MyToken-Inv.t.sol` - invariant tests
- `test/Handler/myTokenHandler.t.sol` - handler contract for invariant testing
- `script/DeployMyToken.s.sol` - deployment script

## Getting Started

### Build

```bash
forge build
```

### Test

```bash
forge test
```

### Run Invariant Tests

```bash
forge test --match-path test/MyToken-Inv.t.sol -vv
```

## Notes

This is a learning project and is not audited for production use.

## What I Learned

- How ERC-20 balances and allowances work
- How to test success and revert cases in Foundry
- How fuzz testing helps validate behavior across many inputs
- How invariant testing helps verify protocol-level properties

## Next Steps

I am currently learning ERC-721 and plan to keep building more Solidity projects as I progress.

## Author

X: [bitnormie01](https://x.com/bitnormie01)
