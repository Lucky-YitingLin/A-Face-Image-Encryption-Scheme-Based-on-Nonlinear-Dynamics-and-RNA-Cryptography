# Security Scope

This repository is a research implementation for reproducing and studying a chaos/RNA image-encryption construction. It is not production cryptography.

- The encryption schedule is plaintext-dependent. The SHA-256 digest returned inside `keyMaterial` is required to regenerate the chaotic sequences during decryption. A ciphertext alone is deliberately insufficient for recovery.
- Treat `keyMaterial` as sensitive. It embeds a fingerprint of the original face ROI and should not be sent or stored in cleartext with the ciphertext.
- The implementation does not provide authentication, tamper detection, nonce management, or a standardized key-exchange mechanism. It has not been independently security-audited.
- Do not use this construction to protect production biometric, medical, financial, or identity data. Use a reviewed AEAD construction such as AES-GCM or ChaCha20-Poly1305 with a vetted cryptographic library, and use this project only for the paper's experimental context.

The code includes round-trip correctness tests. Such tests demonstrate functional inversion only; they are not evidence of resistance to cryptanalytic attacks.
