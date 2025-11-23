#!/bin/bash
# Quick start script for deploying HonkVerifier

set -e

echo "==================================="
echo "HonkVerifier Deployment Quick Start"
echo "==================================="
echo ""

# Check if .env exists
if [ ! -f .env ]; then
    echo "⚠️  .env file not found!"
    echo "Creating .env from .env.example..."
    cp .env.example .env
    echo "✅ .env file created. Please edit it with your PRIVATE_KEY before deploying."
    echo ""
    exit 1
fi

# Source environment variables
source .env

# Check if PRIVATE_KEY is set
if [ -z "$PRIVATE_KEY" ] || [ "$PRIVATE_KEY" = "your_private_key_here" ]; then
    echo "❌ PRIVATE_KEY not set in .env file!"
    echo "Please edit .env and add your private key."
    exit 1
fi

echo "Select deployment option:"
echo "1) Deploy to Local Anvil (requires anvil running)"
echo "2) Deploy to Sepolia Testnet"
echo "3) Deploy with CREATE2 (deterministic address)"
echo "4) Deploy and Test (comprehensive)"
echo ""
read -p "Enter choice [1-4]: " choice

case $choice in
    1)
        echo ""
        echo "🚀 Deploying to local Anvil..."
        forge script script/Deploy.s.sol:DeployScript \
            --rpc-url localhost \
            --broadcast \
            -vvvv
        ;;
    2)
        echo ""
        echo "🚀 Deploying to Sepolia Testnet..."
        forge script script/Deploy.s.sol:DeployScript \
            --rpc-url sepolia \
            --broadcast \
            --verify \
            -vvvv
        ;;
    3)
        echo ""
        echo "🚀 Deploying with CREATE2..."
        forge script script/Deploy.s.sol:DeployWithCreate2 \
            --rpc-url sepolia \
            --broadcast \
            --verify \
            -vvvv
        ;;
    4)
        echo ""
        echo "🚀 Deploying with comprehensive testing..."
        forge script script/DeployHelpers.s.sol:DeployAndTest \
            --rpc-url sepolia \
            --broadcast \
            -vvvv
        ;;
    *)
        echo "Invalid choice!"
        exit 1
        ;;
esac

echo ""
echo "✅ Deployment complete!"
echo "Check the output above for your contract address."
