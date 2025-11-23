// SPDX-License-Identifier: Apache-2.0
pragma solidity ^0.8.27;

import "forge-std/Script.sol";
import "../src/Verifier.sol";

contract DeployScript is Script {
    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        
        vm.startBroadcast(deployerPrivateKey);
        
        HonkVerifier verifier = new HonkVerifier();
        
        console.log("HonkVerifier deployed at:", address(verifier));
        console.log("Circuit Size:", N);
        console.log("Log Circuit Size:", LOG_N);
        console.log("Number of Public Inputs:", NUMBER_OF_PUBLIC_INPUTS);
        console.log("VK Hash:", vm.toString(VK_HASH));
        
        vm.stopBroadcast();
    }
}

contract DeployWithCreate2 is Script {
    function run() external returns (address) {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        bytes32 salt = vm.envOr("SALT", bytes32(0));
        
        vm.startBroadcast(deployerPrivateKey);
        
        // Deploy with CREATE2 for deterministic address
        HonkVerifier verifier = new HonkVerifier{salt: salt}();
        
        console.log("HonkVerifier deployed at (CREATE2):", address(verifier));
        console.log("Salt used:", vm.toString(salt));
        console.log("Deployer:", vm.addr(deployerPrivateKey));
        
        vm.stopBroadcast();
        
        return address(verifier);
    }
}

contract VerifyDeployment is Script {
    function run() external {
        address verifierAddress = vm.envAddress("VERIFIER_ADDRESS");
        
        console.log("Verifying deployment at:", verifierAddress);
        
        // Check if contract exists
        uint256 codeSize;
        assembly {
            codeSize := extcodesize(verifierAddress)
        }
        
        require(codeSize > 0, "No contract found at address");
        console.log("Contract code size:", codeSize);
        
        // Try to call the contract (read-only, no broadcast needed)
        IVerifier verifier = IVerifier(verifierAddress);
        
        // Create dummy proof and public inputs to test interface
        bytes memory dummyProof = new bytes(32);
        bytes32[] memory dummyPublicInputs = new bytes32[](1);
        
        try verifier.verify(dummyProof, dummyPublicInputs) returns (bool) {
            console.log("Contract responds to verify calls");
        } catch {
            console.log("Contract reverts as expected (invalid proof)");
        }
        
        console.log("Deployment verification complete!");
    }
}
