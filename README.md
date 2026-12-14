# Wrapped Ether (WETH)

A minimal, fully backed ERC-20 wrapper for Ether, built with Solidity, Foundry, and OpenZeppelin Contracts 5.7.0. Depositing `x` wei mints exactly `x` WETH base units; withdrawing `x` burns exactly `x` WETH base units and returns `x` wei. The token uses 18 decimals through OpenZeppelin's ERC20 implementation.

## Project structure

```text
src/WETH.sol          WETH token and deposit/withdraw logic
test/WETH.t.sol        Foundry unit and reentrancy tests
script/Deploy.s.sol    Local Anvil and Sepolia deployment script
lib/                   OpenZeppelin Contracts and forge-std
foundry.toml           Solidity, remappings, and Sepolia RPC configuration
.env.example           Environment variable template
```

## Requirements and setup

Install [Foundry](https://book.getfoundry.sh/getting-started/installation), then from this directory run:

```sh
forge build
forge test -vv
```

The project includes OpenZeppelin Contracts and forge-std under `lib/`; no dependency installation is needed.

## Contract behavior

- `deposit()` is payable. It mints `msg.value` WETH and emits `Deposit`.
- Sending ETH directly to the contract invokes `receive()` and deposits it.
- `withdraw(amount)` burns the caller's WETH, then sends the same amount of ETH and emits `Withdrawal`.
- Withdrawals can be partial. A failed ETH transfer reverts the burn as part of the same transaction.
- Zero value deposits and zero amount withdrawals revert with `ZeroAmount`.
- OpenZeppelin's ERC20 balance checks reject withdrawals exceeding the caller's WETH balance.
- `ReentrancyGuard` protects both the deposit and withdrawal entry points.

## Tests

The suite covers one-to-one deposits, the `receive()` path, multiple deposits, full and partial withdrawals, insufficient WETH, ETH/WETH backing balances, zero amounts, and a receiver that attempts a nested withdrawal during the ETH payout.

## Deploy to local Anvil

Start a local node in one terminal:

```sh
anvil
```

In another terminal, deploy using one of Anvil's displayed development keys:

```sh
forge script script/Deploy.s.sol:Deploy --rpc-url http://127.0.0.1:8545 --private-key <ANVIL_PRIVATE_KEY> --broadcast
```

`Deploy.s.sol` also supports running without `PRIVATE_KEY` in the environment; Foundry's `--private-key` option supplies the key to the script broadcast context.

## Deploy to Sepolia

Copy the environment template, then set a Sepolia RPC endpoint and a funded test wallet private key. Keep `.env` private and never commit it:

```sh
cp .env.example .env
```

PowerShell alternative:

```powershell
Copy-Item .env.example .env
```

Then deploy:

```sh
forge script script/Deploy.s.sol:Deploy --rpc-url sepolia --broadcast
```

The deployment address is printed by Foundry and recorded under `broadcast/`. The `.env` file is ignored by git.
### Sepolia deployment

The WETH contract was deployed to Sepolia (chain ID `11155111`).

- Contract: [`0x390214375ECE6955212D7E58565fF6F9C56C32E8`](https://sepolia.etherscan.io/address/0x390214375ECE6955212D7E58565fF6F9C56C32E8)
- Deployment transaction: [`0xb10d17f653f33949e09d19c4744bd1e5cc0611cb1111817120617e07f3068e5f`](https://sepolia.etherscan.io/tx/0xb10d17f653f33949e09d19c4744bd1e5cc0611cb1111817120617e07f3068e5f)
- Etherscan source verification: pending (requires `ETHERSCAN_API_KEY` in local `.env`)
To verify the deployed source with Foundry, add a valid Etherscan API key as `ETHERSCAN_API_KEY` in the ignored local `.env`, then run:

```sh
forge verify-contract 0x390214375ECE6955212D7E58565fF6F9C56C32E8 src/WETH.sol:WETH --chain sepolia --watch
```

Foundry uses Solidity 0.8.24 and optimizer settings from `foundry.toml`; verification requires the deployed bytecode to have been built with those same settings.