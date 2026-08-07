# Algorithm Notes

This implementation follows the four-stage construction in Cheng et al., *A Face Image Encryption Scheme Based on Nonlinear Dynamics and RNA Cryptography*, while correcting implementation defects that prevented a reliable round trip.

1. A SHA-256 digest of the input RGB ROI initializes the 4D non-degenerate discrete-time chaotic system (4D-NDS). After a 5000-step burn-in, its four trajectories produce `S1` through `S6`.
2. `S1` and `S2` control per-pixel RGB permutation, intra-plane coordinate permutation, block permutation/orientation/polarity/channel ordering, and modulus-256 substitution.
3. `S3`, `S4`, and `S5` select dynamic RNA encoding rules, a chaotic RNA key image, six RNA base operations, and dynamic RNA decoding rules.
4. `S5` also controls the final bit-plane permutation, circular XOR feedback, and bit-plane shifts.

The original root script mixed the published method with an unrelated 2D map and duplicated local functions. The maintained implementation uses the paper's 4D-NDS equations and makes every stage explicitly invertible.

## Intentional Compatibility Decisions

- The paper's SHA-256 key equations index a 64-character hexadecimal string. The code therefore derives `key1`, `key2`, and `key3` from the canonical lowercase hexadecimal representation, preserving the historical helper's character-based convention.
- A literal `key1 == 0` yields the all-zero 4D initial state and therefore a degenerate orbit. The implementation changes that exceptional value to `100`; this narrow safeguard is recorded in the source and means byte-for-byte reproduction is not claimed for that edge case.
- The block stage uses a true `randperm` permutation and indexes each block linearly. The historical `randi` swapping and `i*j` indexing could repeat targets/controls and obscured inversion.
- The paper's last-stage modulo expression is not guaranteed to be a permutation. Sorting the chaotic values produces a bijection while retaining the intended chaos-controlled ordering.

## Face Detection Boundary

The article uses MTCNN to obtain face bounding boxes. No MTCNN model weights, detector code, training data, or inference dependency was present in the repository, so none is implied here. Provide a cropped RGB face ROI to `encrypt_face_image`; ensure its height and width are divisible by the block size (four by default). This separation avoids silently replacing MTCNN with the repository's former heuristic morphology script.
