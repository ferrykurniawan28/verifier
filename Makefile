# Makefile for HonkVerifier

.PHONY: help install build test deploy-local deploy-testnet clean fmt lint

help: ## Show this help message
	@echo 'Usage: make [target]'
	@echo ''
	@echo 'Available targets:'
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  %-20s %s\n", $$1, $$2}'

install: ## Install dependencies
	forge install

build: ## Build the project
	forge build

test: ## Run tests
	forge test -vv

test-gas: ## Run tests with gas report
	forge test --gas-report

test-coverage: ## Run test coverage
	forge coverage

clean: ## Clean build artifacts
	forge clean

fmt: ## Format code
	forge fmt

lint: ## Lint code
	forge fmt --check

# Deployment targets
deploy-local: ## Deploy to local Anvil (must be running)
	@echo "Deploying to local Anvil..."
	forge script script/Deploy.s.sol:DeployScript --rpc-url http://127.0.0.1:8545 --broadcast -vvvv

deploy-testnet: ## Deploy to Sepolia testnet
	@echo "Deploying to Sepolia testnet..."
	@test -n "$(SEPOLIA_RPC_URL)" || (echo "SEPOLIA_RPC_URL not set" && exit 1)
	forge script script/Deploy.s.sol:DeployScript --rpc-url $(SEPOLIA_RPC_URL) --broadcast --verify -vvvv

deploy-create2: ## Deploy with CREATE2 for deterministic address
	@echo "Deploying with CREATE2..."
	@test -n "$(SEPOLIA_RPC_URL)" || (echo "SEPOLIA_RPC_URL not set" && exit 1)
	forge script script/Deploy.s.sol:DeployWithCreate2 --rpc-url $(SEPOLIA_RPC_URL) --broadcast --verify -vvvv

deploy-comprehensive: ## Deploy with comprehensive testing
	@echo "Deploying with tests..."
	@test -n "$(SEPOLIA_RPC_URL)" || (echo "SEPOLIA_RPC_URL not set" && exit 1)
	forge script script/DeployHelpers.s.sol:DeployAndTest --rpc-url $(SEPOLIA_RPC_URL) --broadcast -vvvv

verify-deployment: ## Verify an existing deployment
	@test -n "$(VERIFIER_ADDRESS)" || (echo "VERIFIER_ADDRESS not set" && exit 1)
	@test -n "$(SEPOLIA_RPC_URL)" || (echo "SEPOLIA_RPC_URL not set" && exit 1)
	forge script script/Deploy.s.sol:VerifyDeployment --rpc-url $(SEPOLIA_RPC_URL) -vvvv

get-info: ## Get info about deployed verifier
	@test -n "$(VERIFIER_ADDRESS)" || (echo "VERIFIER_ADDRESS not set" && exit 1)
	@test -n "$(SEPOLIA_RPC_URL)" || (echo "SEPOLIA_RPC_URL not set" && exit 1)
	forge script script/DeployHelpers.s.sol:GetDeploymentInfo --rpc-url $(SEPOLIA_RPC_URL)

# Local development
anvil: ## Start local Anvil node
	anvil

# Verification
verify-contract: ## Verify contract on Etherscan
	@test -n "$(CONTRACT_ADDRESS)" || (echo "CONTRACT_ADDRESS not set" && exit 1)
	@test -n "$(ETHERSCAN_API_KEY)" || (echo "ETHERSCAN_API_KEY not set" && exit 1)
	forge verify-contract \
		--chain-id 11155111 \
		--compiler-version v0.8.30 \
		--num-of-optimizations 200 \
		$(CONTRACT_ADDRESS) \
		src/Verifier.sol:HonkVerifier \
		--etherscan-api-key $(ETHERSCAN_API_KEY)

# Documentation
docs: ## Generate documentation
	forge doc

docs-serve: ## Serve documentation locally
	forge doc --serve --port 3000

# Gas snapshot
snapshot: ## Create gas snapshot
	forge snapshot

# Environment setup
setup-env: ## Copy .env.example to .env
	@if [ -f .env ]; then \
		echo ".env already exists"; \
	else \
		cp .env.example .env; \
		echo ".env created from .env.example"; \
		echo "Please edit .env with your settings"; \
	fi

# Full workflow
all: clean install build test ## Clean, install, build and test
