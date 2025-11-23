# HonkVerifier Web Interface

Web interface for testing ZK proof verification on Lisk Sepolia.

## Setup

1. Copy the config template:
```bash
cp config.example.js config.js
```

2. Edit `config.js` with your values:
```javascript
export const config = {
    VERIFIER_ADDRESS: "0xYourDeployedContractAddress",
    LISK_SEPOLIA_RPC: "https://rpc.sepolia-api.lisk.com",
    LISK_SEPOLIA_CHAIN_ID: 4202,
    PRIVATE_KEY: "0xYourPrivateKey"
};
```

3. Start a local server:
```bash
python3 -m http.server 8080
```

4. Open http://localhost:8080

## Important

- **Never commit `config.js`** - it contains your private key
- `config.example.js` is the template that should be committed
- Add `config.js` to `.gitignore` (already done)
