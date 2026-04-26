# ListLogs Verification

Byte-for-byte bytecode verification for `0xa619c3df689ecb7ef3b99526a1a7599d2e443f65`.

| Field | Value |
|---|---|
| Contract | `0xa619c3df689ecb7ef3b99526a1a7599d2e443f65` |
| Network | Ethereum Mainnet |
| Block | 401,300 |
| Deployed | October 18, 2015 |
| Deployer | `0x1db3439a222c519ab44bb1144fc28167b4fa6ee6` (Vitalik Buterin dev address) |
| Compiler | Serpent (ethereum/serpent commit bc4ce59) |
| Optimizer | N/A |
| Runtime match | ✅ EXACT (302 bytes) |

## Verification

```bash
# Requires Docker with the serpent-bc4ce59 image built locally
./verify.sh
```

## Note on Runtime Extraction

This contract has a `def init()` constructor. With bc4ce59, the `compile()` output is:
- Bytes 0–17: 18-byte init header (constructor code + deployment logic)
- Bytes 18–319: 302-byte runtime (what's stored on-chain)
- Bytes 320–323: 4-byte return tail (`5b6000f3`)

Runtime is extracted as `compiled[18:18+302]`.

## Building the Compiler

```bash
git clone https://github.com/ethereum/serpent
cd serpent
git checkout bc4ce59
docker build -t serpent-bc4ce59 .
```

## What This Contract Does

A simple on-chain event log with "break" markers — think of it as an early blockchain bulletin board.

- **`def init()`**: Initializes `break` to the deployment block number.
- **`addLog(v:str)`**: Emits a `Log` event with any bytes payload.
- **`addBreak()`**: Updates the `break` storage slot to the current block number, creating a section separator.
- **`getLatestBreak()`** (const): Returns the current break block number.

Deployed by Vitalik Buterin from his early development address in October 2015, one of the earliest on-chain logging contracts on Ethereum.
