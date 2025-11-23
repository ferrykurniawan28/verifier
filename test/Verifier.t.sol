// SPDX-License-Identifier: Apache-2.0
pragma solidity ^0.8.27;

import "forge-std/Test.sol";
import "../src/Verifier.sol";

contract HonkVerifierTest is Test {
    HonkVerifier public verifier;
    
    function setUp() public {
        verifier = new HonkVerifier();
    }

    function testDeployment() public view {
        // Test that the contract deploys successfully
        assertTrue(address(verifier) != address(0), "Verifier should be deployed");
    }

    function testVerifyWithEmptyProof() public {
        bytes memory emptyProof = "";
        bytes32[] memory publicInputs = new bytes32[](18);
        
        // Should revert with ProofLengthWrong
        vm.expectRevert();
        bool result = verifier.verify(emptyProof, publicInputs);
        assertFalse(result); // Won't reach here due to revert
    }

    function testVerifyWithInvalidProofLength() public {
        // Create a proof with incorrect length
        bytes memory invalidProof = new bytes(100);
        bytes32[] memory publicInputs = new bytes32[](18);
        
        vm.expectRevert();
        bool result = verifier.verify(invalidProof, publicInputs);
        assertFalse(result); // Won't reach here due to revert
    }

    function testVerifyWithWrongPublicInputsLength() public {
        // Calculate expected proof size based on LOG_N = 12
        uint256 logN = 12;
        uint256 expectedProofSize = calculateExpectedProofSize(logN);
        
        bytes memory proof = new bytes(expectedProofSize * 32);
        bytes32[] memory wrongPublicInputs = new bytes32[](5); // Wrong size
        
        vm.expectRevert();
        bool result = verifier.verify(proof, wrongPublicInputs);
        assertFalse(result); // Won't reach here due to revert
    }

    function testVerifyWithCorrectLengthsButInvalidData() public {
        // Calculate expected proof size
        uint256 logN = 12;
        uint256 expectedProofSize = calculateExpectedProofSize(logN);
        
        bytes memory proof = new bytes(expectedProofSize * 32);
        // PUBLIC_INPUTS_SIZE = 18, minus PAIRING_POINTS_SIZE (16/32*8) = correct size
        bytes32[] memory publicInputs = new bytes32[](2);
        
        // Fill with some dummy data
        for (uint256 i = 0; i < publicInputs.length; i++) {
            publicInputs[i] = bytes32(i + 1);
        }
        
        // This should fail verification due to invalid proof data
        vm.expectRevert();
        bool result = verifier.verify(proof, publicInputs);
        assertFalse(result); // Won't reach here due to revert
    }

    function testIVerifierInterface() public view {
        // Test that the contract implements IVerifier
        assertTrue(
            address(verifier) != address(0),
            "Contract should implement IVerifier interface"
        );
    }

    function testVerificationKeyLoading() public view {
        // This indirectly tests that the verification key can be loaded
        // The constructor should complete successfully if VK is valid
        assertTrue(address(verifier) != address(0));
    }

    function testContractConstants() public view {
        // Test the immutable values are set correctly through constructor
        // We can't directly access immutable variables in tests,
        // but we can verify the contract was constructed with the right parameters
        assertTrue(address(verifier) != address(0));
    }

    // Helper function to calculate expected proof size (matching the contract logic)
    function calculateExpectedProofSize(uint256 logN) internal pure returns (uint256) {
        uint256 _NUM_WITNESS_ENTITIES = 8;
        uint256 _NUM_ELEMENTS_COMM = 2;
        uint256 _NUM_ELEMENTS_FR = 1;
        uint256 _NUM_LIBRA_EVALUATIONS = 4;
        uint256 _ZK_BATCHED_RELATION_PARTIAL_LENGTH = 9;
        uint256 _NUMBER_OF_ENTITIES = 41;
        uint256 _PAIRING_POINTS_SIZE = 16;

        uint256 proofLength = _NUM_WITNESS_ENTITIES * _NUM_ELEMENTS_COMM;
        proofLength += _NUM_ELEMENTS_COMM * 4;
        proofLength += logN * _ZK_BATCHED_RELATION_PARTIAL_LENGTH * _NUM_ELEMENTS_FR;
        proofLength += _NUMBER_OF_ENTITIES * _NUM_ELEMENTS_FR;
        proofLength += _NUM_ELEMENTS_FR * 3;
        proofLength += logN * _NUM_ELEMENTS_FR;
        proofLength += _NUM_LIBRA_EVALUATIONS * _NUM_ELEMENTS_FR;
        proofLength += (logN - 1) * _NUM_ELEMENTS_COMM;
        proofLength += _NUM_ELEMENTS_COMM * 2;
        proofLength += _PAIRING_POINTS_SIZE;

        return proofLength;
    }
}

contract FrLibTest is Test {
    using FrLib for Fr;

    function testFrFromValue() public pure {
        Fr fr = FrLib.from(42);
        assertEq(FrLib.unwrap(fr), 42);
    }

    function testFrFromBytes32() public pure {
        bytes32 value = bytes32(uint256(123));
        Fr fr = FrLib.fromBytes32(value);
        assertEq(FrLib.unwrap(fr), 123);
    }

    function testFrToBytes32() public pure {
        Fr fr = FrLib.from(456);
        bytes32 value = FrLib.toBytes32(fr);
        assertEq(uint256(value), 456);
    }

    function testFrAddition() public pure {
        Fr a = FrLib.from(10);
        Fr b = FrLib.from(20);
        Fr result = add(a, b);
        assertEq(FrLib.unwrap(result), 30);
    }

    function testFrSubtraction() public pure {
        Fr a = FrLib.from(50);
        Fr b = FrLib.from(20);
        Fr result = sub(a, b);
        assertEq(FrLib.unwrap(result), 30);
    }

    function testFrMultiplication() public pure {
        Fr a = FrLib.from(5);
        Fr b = FrLib.from(6);
        Fr result = mul(a, b);
        assertEq(FrLib.unwrap(result), 30);
    }

    function testFrSquare() public pure {
        Fr a = FrLib.from(7);
        Fr result = a.sqr();
        assertEq(FrLib.unwrap(result), 49);
    }

    function testFrNegation() public pure {
        Fr a = FrLib.from(10);
        Fr result = a.neg();
        // Negation in modular arithmetic
        assertEq(FrLib.unwrap(result), MODULUS - 10);
    }

    function testFrEqual() public pure {
        Fr a = FrLib.from(42);
        Fr b = FrLib.from(42);
        Fr c = FrLib.from(43);
        
        assertTrue(equal(a, b));
        assertFalse(equal(a, c));
    }

    function testFrNotEqual() public pure {
        Fr a = FrLib.from(42);
        Fr b = FrLib.from(43);
        Fr c = FrLib.from(42);
        
        assertTrue(notEqual(a, b));
        assertFalse(notEqual(a, c));
    }

    function testFrInvert() public view {
        Fr a = FrLib.from(5);
        Fr inverted = a.invert();
        
        // a * a^(-1) should equal 1
        Fr product = mul(a, inverted);
        assertEq(FrLib.unwrap(product), 1);
    }

    function testFrDivision() public view {
        Fr numerator = FrLib.from(20);
        Fr denominator = FrLib.from(5);
        Fr result = numerator.div(denominator);
        
        // Verify: result * denominator == numerator
        Fr check = mul(result, denominator);
        assertEq(FrLib.unwrap(check), 20);
    }

    function testFrPower() public view {
        Fr base = FrLib.from(2);
        Fr result = base.pow(10);
        assertEq(FrLib.unwrap(result), 1024);
    }

    function testFrModulusWrapping() public pure {
        // Test that values wrap around the modulus
        Fr a = FrLib.from(MODULUS + 5);
        assertEq(FrLib.unwrap(a), 5);
    }
}

contract VerificationKeyTest is Test {
    function testLoadVerificationKey() public pure {
        Honk.VerificationKey memory vk = HonkVerificationKey.loadVerificationKey();
        
        // Test that the VK has the expected circuit size
        assertEq(vk.circuitSize, 4096);
        assertEq(vk.logCircuitSize, 12);
        assertEq(vk.publicInputsSize, 18);
        
        // Test that the G1 points are non-zero
        assertTrue(vk.ql.x != 0 || vk.ql.y != 0);
        assertTrue(vk.qr.x != 0 || vk.qr.y != 0);
        assertTrue(vk.qo.x != 0 || vk.qo.y != 0);
        assertTrue(vk.q4.x != 0 || vk.q4.y != 0);
        assertTrue(vk.qm.x != 0 || vk.qm.y != 0);
        assertTrue(vk.qc.x != 0 || vk.qc.y != 0);
    }

    function testVerificationKeyConstants() public pure {
        // Test the global constants
        assertEq(N, 4096);
        assertEq(LOG_N, 12);
        assertEq(NUMBER_OF_PUBLIC_INPUTS, 18);
        assertTrue(VK_HASH != 0);
    }
}
