// SPDX-License-Identifier: Apache-2.0
pragma solidity ^0.8.27;

import "forge-std/Script.sol";
import "../src/Verifier.sol";

/**
 * @title DeployAndTest
 * @notice Deploys the HonkVerifier and performs basic sanity checks
 */
contract DeployAndTest is Script {
    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        address deployer = vm.addr(deployerPrivateKey);
        
        console.log("=== HonkVerifier Deployment ===");
        console.log("Deployer address:", deployer);
        console.log("Deployer balance:", deployer.balance);
        console.log("Chain ID:", block.chainid);
        console.log("");
        
        vm.startBroadcast(deployerPrivateKey);
        
        // Deploy the verifier
        HonkVerifier verifier = new HonkVerifier();
        
        vm.stopBroadcast();
        
        console.log("=== Deployment Successful ===");
        console.log("HonkVerifier address:", address(verifier));
        console.log("");
        
        console.log("=== Verification Key Parameters ===");
        console.log("Circuit Size (N):", N);
        console.log("Log Circuit Size:", LOG_N);
        console.log("Number of Public Inputs:", NUMBER_OF_PUBLIC_INPUTS);
        console.log("VK Hash:", vm.toString(VK_HASH));
        console.log("");
        
        // Verify deployment
        uint256 codeSize;
        address verifierAddr = address(verifier);
        assembly {
            codeSize := extcodesize(verifierAddr)
        }
        console.log("=== Deployment Verification ===");
        console.log("Contract code size:", codeSize, "bytes");
        require(codeSize > 0, "Deployment failed: no code at address");
        console.log("Contract deployed successfully!");
        console.log("");
        
        // Test interface responsiveness
        console.log("=== Testing Contract Interface ===");
        bytes memory emptyProof = new bytes(0);
        bytes32[] memory emptyInputs = new bytes32[](0);
        
        try verifier.verify(emptyProof, emptyInputs) returns (bool) {
            console.log("WARNING: Empty proof verification did not revert!");
        } catch {
            console.log("Contract correctly rejects invalid proofs");
        }
        
        console.log("");
        console.log("=== Deployment Summary ===");
        console.log("Save this address for future interactions:");
        console.log(address(verifier));
    }
}

/**
 * @title MultiChainDeploy
 * @notice Deploys to multiple chains with consistent addresses using CREATE2
 */
contract MultiChainDeploy is Script {
    function run() external returns (address) {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        bytes32 salt = vm.envOr("SALT", bytes32(uint256(0x48656c6c6f))); // "Hello" in hex
        
        address deployer = vm.addr(deployerPrivateKey);
        
        console.log("=== Multi-Chain Deployment (CREATE2) ===");
        console.log("Deployer:", deployer);
        console.log("Salt:", vm.toString(salt));
        
        // Predict address before deployment
        address predictedAddress = vm.computeCreate2Address(
            salt,
            keccak256(type(HonkVerifier).creationCode)
        );
        
        console.log("Predicted address:", predictedAddress);
        console.log("");
        
        vm.startBroadcast(deployerPrivateKey);
        
        HonkVerifier verifier = new HonkVerifier{salt: salt}();
        
        vm.stopBroadcast();
        
        console.log("=== Deployment Result ===");
        console.log("Actual address:", address(verifier));
        require(
            address(verifier) == predictedAddress,
            "Address mismatch! CREATE2 prediction failed"
        );
        console.log("Address matches prediction!");
        console.log("");
        
        console.log("This address will be the same on all chains");
        console.log("when deployed with the same salt and deployer.");
        
        return address(verifier);
    }
}

/**
 * @title GetDeploymentInfo
 * @notice Retrieves information about an existing deployment
 */
contract GetDeploymentInfo is Script {
    function run() external {
        address verifierAddress = vm.envAddress("VERIFIER_ADDRESS");
        
        console.log("=== Verifier Information ===");
        console.log("Address:", verifierAddress);
        
        // Check if contract exists
        uint256 codeSize;
        assembly {
            codeSize := extcodesize(verifierAddress)
        }
        
        if (codeSize == 0) {
            console.log("ERROR: No contract at this address!");
            return;
        }
        
        console.log("Code size:", codeSize, "bytes");
        console.log("");
        
        console.log("=== Expected Configuration ===");
        console.log("Circuit Size:", N);
        console.log("Log Circuit Size:", LOG_N);
        console.log("Public Inputs:", NUMBER_OF_PUBLIC_INPUTS);
        console.log("VK Hash:", vm.toString(VK_HASH));
        console.log("");
        
        // Calculate expected proof size
        uint256 expectedProofSize = calculateProofSize(LOG_N);
        console.log("Expected proof size:", expectedProofSize * 32, "bytes");
        console.log("(", expectedProofSize, "field elements )");
    }
    
    function calculateProofSize(uint256 logN) internal pure returns (uint256) {
        uint256 NUM_WITNESS_ENTITIES = 8;
        uint256 NUM_ELEMENTS_COMM = 2;
        uint256 NUM_ELEMENTS_FR = 1;
        uint256 NUM_LIBRA_EVALUATIONS = 4;
        uint256 _ZK_BATCHED_RELATION_PARTIAL_LENGTH = 9;
        uint256 _NUMBER_OF_ENTITIES = 41;
        uint256 _PAIRING_POINTS_SIZE = 16;
        
        uint256 proofLength = NUM_WITNESS_ENTITIES * NUM_ELEMENTS_COMM;
        proofLength += NUM_ELEMENTS_COMM * 4;
        proofLength += logN * _ZK_BATCHED_RELATION_PARTIAL_LENGTH * NUM_ELEMENTS_FR;
        proofLength += _NUMBER_OF_ENTITIES * NUM_ELEMENTS_FR;
        proofLength += NUM_ELEMENTS_FR * 3;
        proofLength += logN * NUM_ELEMENTS_FR;
        proofLength += NUM_LIBRA_EVALUATIONS * NUM_ELEMENTS_FR;
        proofLength += (logN - 1) * NUM_ELEMENTS_COMM;
        proofLength += NUM_ELEMENTS_COMM * 2;
        proofLength += _PAIRING_POINTS_SIZE;
        
        return proofLength;
    }
}
