# A Face Image Encryption Scheme Based on Nonlinear Dynamics and RNA Cryptography

[简体中文](README.zh-CN.md) | [Paper PDF](docs/paper/A%20Face%20Image%20Encryption%20Scheme%20Based%20on%20Nonlinear%20Dynamics%20and%20RNA%20Cryptography.pdf) | [Algorithm notes](docs/ALGORITHM.md) | [Security scope](docs/SECURITY.md) | [Repository audit](docs/PROJECT_AUDIT.zh-CN.md)

MATLAB research implementation accompanying the paper *A Face Image Encryption Scheme Based on Nonlinear Dynamics and RNA Cryptography* (Cryptography, 2025, 9(3), 57). It encrypts a supplied RGB face region with a plaintext-dependent 4D non-degenerate discrete-time chaotic system (4D-NDS), chaos-controlled block permutation, dynamic RNA coding/operations, and bit-plane diffusion.

> This repository is for research reproduction and cryptanalysis study. It is not a production-ready replacement for reviewed authenticated encryption.

## What Is Included

- A modular, reversible MATLAB implementation of the four encryption stages described in the paper.
- Public encryption and decryption functions with input validation and stable key-material metadata.
- A self-contained round-trip test and a visual demo.
- The accompanying article PDF, citation metadata, algorithm decisions, and an explicit security-scope statement.

The paper uses MTCNN for face detection. No detector model, weights, or MTCNN implementation were included in the original repository, so this project accepts an already cropped face ROI. Obtain the ROI with MTCNN or another detector in your own application, then ensure both dimensions are divisible by four.

## Requirements

- MATLAB with a Java Virtual Machine enabled. MATLAB R2022b or later is recommended.
- No MATLAB toolbox is required by the encryption core or the test.
- The demo uses `imshow`; Image Processing Toolbox is helpful for displaying images but is not needed for encryption/decryption.

## Quick Start

Clone or download this repository, then run the test from MATLAB:

```matlab
cd('A-Face-Image-Encryption-Scheme-Based-on-Nonlinear-Dynamics-and-RNA-Cryptography')
run('tests/test_round_trip.m')
```

To encrypt a face crop and immediately verify recovery:

```matlab
addpath('src')
faceRoi = imread('assets/example-face.tiff');

[cipherImage, keyMaterial] = encrypt_face_image(faceRoi);
recoveredFace = decrypt_face_image(cipherImage, keyMaterial);

assert(isequal(faceRoi, recoveredFace));
imwrite(cipherImage, 'cipher-face.png');
save('face-key-material.mat', 'keyMaterial');  % Store separately and protect it.
```

To decrypt later, load the matching `keyMaterial` and use the cipher image without format conversion:

```matlab
load('face-key-material.mat', 'keyMaterial');
cipherImage = imread('cipher-face.png');
faceRoi = decrypt_face_image(cipherImage, keyMaterial);
```

Use lossless image formats only. JPEG compression changes bytes and prevents exact recovery.

## API

| Function | Purpose |
| --- | --- |
| `encrypt_face_image(faceImage, blockSize)` | Encrypt an `H x W x 3` `uint8` face ROI. The default block size is `4`. Returns the ciphertext and the required `keyMaterial` structure. |
| `decrypt_face_image(cipherImage, keyMaterial)` | Reverse the pipeline and return the original RGB bytes. The supplied metadata must match the encryption call. |
| `tests/test_round_trip` | Generates a deterministic RGB fixture and verifies exact encryption/decryption recovery. |
| `examples/demo_round_trip` | Displays the bundled example ROI, ciphertext, and recovered image. |

`keyMaterial` contains the plaintext-derived SHA-256 digest, dimensions, algorithm version, and block size. It is necessary to regenerate the chaotic sequences during decryption. Treat it as sensitive key material and do not co-locate it with an unprotected ciphertext.

## Repository Layout

```text
src/                         Public MATLAB API
src/private/                 Four-stage cipher implementation and helpers
examples/demo_round_trip.m   Visual usage example
tests/test_round_trip.m      Self-contained correctness test
assets/                      One historical example face ROI
docs/                        Algorithm notes, security boundary, and paper PDF
CITATION.cff                 Machine-readable paper citation
```

The former `code/` directory contained a monolithic script, an editor backup, a duplicated archive, an unused 2D chaotic map, an unconnected heuristic face-detector experiment, and 77 bundled test images without a reproducible dataset manifest. These were removed or reduced to the single documented example in favor of the maintained source tree. The article identifies the USC-SIPI image database as its experiment source; download any full evaluation data set from its authoritative source and verify its terms before redistribution.

## Method and Corrections

The maintained code follows the article's 4D-NDS construction rather than the historical script's disconnected 2D map. It also corrects the RNA operation-index gap, makes the single-plane transform inverse explicit, uses a true block permutation with collision-free block indexing, and replaces the final non-bijective modulo position map with a sorted chaotic permutation. These changes preserve the intended stages while making the pipeline auditable and exactly reversible. See [Algorithm notes](docs/ALGORITHM.md) for precise compatibility decisions.

## Security and Responsible Use

The successful round-trip test demonstrates functional correctness only. It does not establish cryptographic security or resistance to known-plaintext, chosen-plaintext, statistical, or implementation attacks. The scheme has no authentication, nonce protocol, key exchange, or independent security audit. Do not use it for production biometric, medical, financial, or identity data; use a vetted AEAD implementation such as AES-GCM or ChaCha20-Poly1305 instead. Full details are in [Security scope](docs/SECURITY.md).

## Citation

If this implementation or the accompanying method informs your work, cite:

```bibtex
@article{cheng2025face,
  title   = {A Face Image Encryption Scheme Based on Nonlinear Dynamics and RNA Cryptography},
  author  = {Cheng, Xiyuan and Cheng, Tiancong and Yang, Xinyu and Cheng, Wenbin and Lin, Yiting},
  journal = {Cryptography},
  volume  = {9},
  number  = {3},
  pages   = {57},
  year    = {2025},
  doi     = {10.3390/cryptography9030057}
}
```

## License

The source code is available under the [Apache License 2.0](LICENSE). The included paper is the authors' open-access article and is distributed under its stated CC BY 4.0 terms. Check the license of every external image or model before adding it to a derivative distribution.

## Version Note

This open-source code may contain minor version differences due to personnel changes, laboratory relocations, equipment damage, and other factors. It may be an early demo version or an intermediate version produced during iterative fixes, but the core ideas and implementation methods corresponding to the project remain consistent.
