# WETH — Wrapped Ether

A 1:1 Ether wrapper built with Solidity, Foundry, and OpenZeppelin Contracts. Users deposit ETH to mint the same amount of WETH and burn WETH to withdraw the same amount of ETH. The deployed Sepolia contract and its verified source are linked below.

## Overview

| Item | Details |
| --- | --- |
| Token name | Wrapped Ether |
| Symbol | WETH |
| Decimals | 18 |
| Solidity | 0.8.24 |
| Framework | Foundry |
| OpenZeppelin Contracts | 5.7.0 |
| Network | Ethereum Sepolia testnet |
| Chain ID | 11155111 |

The contract wraps ETH by wei: depositing `1 ether` mints `1 ether` WETH (one token with 18 decimals). Burning WETH through `withdraw` returns the corresponding amount of ETH.

## Features

- `deposit()` accepts ETH and mints the exact same amount of WETH to the caller.
- `receive()` supports deposits by sending ETH directly to the contract.
- `withdraw(uint256 amount)` burns the caller's WETH and returns the same amount of ETH; partial withdrawals are supported.
- OpenZeppelin `ERC20` provides standard token accounting and transfer behavior.
- OpenZeppelin `ReentrancyGuard` protects the deposit and withdrawal entry points.
- `Deposit` and `Withdrawal` events record the account and amount.
- Zero-value deposits and zero-amount withdrawals revert with `ZeroAmount`.
- Insufficient token balances are rejected by ERC20 burn accounting. If the ETH transfer fails, `ETHTransferFailed` reverts the entire withdrawal, including the burn.

## Technologies

- Solidity 0.8.24
- Foundry (`forge`, `anvil`, and `cast`)
- OpenZeppelin Contracts 5.7.0
- forge-std
- Sepolia and Etherscan

The OpenZeppelin and forge-std sources needed by this project are included under `lib/`.

## Project Structure

```text
src/WETH.sol          WETH ERC20 contract
test/WETH.t.sol       Foundry unit and reentrancy tests
script/Deploy.s.sol    Foundry deployment script
lib/                   OpenZeppelin Contracts and forge-std dependencies
foundry.toml           Compiler, optimizer, remappings, RPC, and verifier settings
.env.example           Environment variable template
.gitignore             Excludes secrets and generated Foundry files
```

## Installation

Install [Foundry](https://book.getfoundry.sh/getting-started/installation), clone the repository, and enter the project directory:

```sh
git clone https://github.com/sufyankamran27-a11y/WETH-Foundry.git
cd WETH-Foundry
```

The dependencies used by the project are vendored in `lib/`, so no dependency installation step is required. Build the contracts with:

```sh
forge build
```

## Testing

Run the Foundry test suite:

```sh
forge test -vv
```

Reported result: **8 passed, 0 failed**.

The eight tests are:

1. `testDepositMintsOneToOneAndEmitsEvent`
2. `testFullWithdrawalReturnsExactETH`
3. `testInsufficientWETHBalanceRevertsWithoutChangingBalances`
4. `testMultipleDepositsAccumulate`
5. `testPartialWithdrawalKeepsRemainingBacking`
6. `testReceiveDepositsETH`
7. `testWithdrawalReentryIsBlocked`
8. `testZeroAmountsRevert`

Together they cover deposit minting and events, direct ETH deposits, repeated deposits, full and partial withdrawals, backing balances, insufficient WETH, zero amounts, and a reentrant withdrawal attempt.

## Deployment

### Sepolia deployment record

The WETH contract is deployed on Ethereum Sepolia (chain ID `11155111`).

| Field | Value |
| --- | --- |
| Contract address | [`0x390214375ECE6955212D7E58565fF6F9C56C32E8`](https://sepolia.etherscan.io/address/0x390214375ECE6955212D7E58565fF6F9C56C32E8) |
| Deployment transaction | [`0xb10d17f653f33949e09d19c4744bd1e5cc0611cb1111817120617e07f3068e5f`](https://sepolia.etherscan.io/tx/0xb10d17f653f33949e09d19c4744bd1e5cc0611cb1111817120617e07f3068e5f) |
| Block number | `12336149` |
| Network | Ethereum Sepolia testnet |
| Chain ID | `11155111` |

### Deploying with Foundry

Copy `.env.example` to `.env` and configure `SEPOLIA_RPC_URL` and `PRIVATE_KEY` with your own Sepolia endpoint and funded test wallet. To verify source with Foundry, also configure `ETHERSCAN_API_KEY`. Keep `.env` private; it is ignored by Git.

macOS/Linux:

```sh
cp .env.example .env
```

PowerShell:

```powershell
Copy-Item .env.example .env
```

After configuring `.env`, deploy with:

```sh
forge script script/Deploy.s.sol:Deploy --rpc-url sepolia --broadcast
```

Foundry reports the deployment details and writes local broadcast data under `broadcast/`. Do not commit that generated directory.

## Contract Details

- `deposit()` is payable, rejects `msg.value == 0`, mints `msg.value` WETH, and emits `Deposit(msg.sender, msg.value)`.
- `receive()` forwards a plain ETH transfer through the deposit path.
- `withdraw(amount)` rejects zero, burns `amount` WETH before sending `amount` wei to the caller, and emits `Withdrawal` after a successful transfer.
- A failed ETH send reverts with `ETHTransferFailed`; transaction rollback restores the burned WETH.
- The contract inherits OpenZeppelin ERC20 and ReentrancyGuard. ERC20 uses 18 decimals by default.

## Etherscan and Sourcify Verification

**Etherscan: Successfully Verified — Exact Match.** The verified source corresponds to Solidity v0.8.24 with optimization enabled for 200 runs and EVM version Cancun. **Sourcify: Successfully Verified.**

[View the verified WETH contract on Sepolia Etherscan](https://sepolia.etherscan.io/address/0x390214375ECE6955212D7E58565fF6F9C56C32E8#code)

To submit or repeat verification with Foundry, ensure `ETHERSCAN_API_KEY` is configured in your ignored local `.env`, then run:

```sh
forge verify-contract 0x390214375ECE6955212D7E58565fF6F9C56C32E8 src/WETH.sol:WETH --chain sepolia --watch
```

No API key or private key belongs in this README or in version control.

## GitHub

- Repository: [sufyankamran27-a11y/WETH-Foundry](https://github.com/sufyankamran27-a11y/WETH-Foundry)
- Branch: `main`

Only the deployment and source-verification details above are recorded here; this README does not claim that anyone deposited or withdrew ETH on Sepolia.
