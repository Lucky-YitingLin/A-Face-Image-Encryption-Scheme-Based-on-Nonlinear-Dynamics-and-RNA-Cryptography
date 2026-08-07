function [cipherImage, keyMaterial] = encrypt_face_image(faceImage, blockSize)
%ENCRYPT_FACE_IMAGE Encrypt one RGB face region using the published pipeline.
%   [CIPHER, KEY] = ENCRYPT_FACE_IMAGE(FACEIMAGE) applies the four stages
%   described in Cheng et al. (2025): chaotic block permutation, dynamic
%   RNA operations, and bit-level diffusion. FACEIMAGE must be an H-by-W-by-3
%   uint8 array whose first two dimensions are multiples of the block size.
%
%   The returned KEY structure is required by DECRYPT_FACE_IMAGE. It stores a
%   plaintext-derived SHA-256 digest, image dimensions, and algorithm version;
%   protect it as sensitive key material. This implementation is a research
%   reproduction, not an authenticated production encryption primitive.

if nargin < 2
    blockSize = 4;
end

faceImage = validate_rgb_uint8(faceImage, blockSize, 'faceImage');
digestHex = sha256_image(faceImage);
material = derive_key_material(digestHex, size(faceImage), blockSize);

% Stage 1: chaos-controlled spatial, intra-plane, and block permutations.
stage = spatial_channel_permute(faceImage, material.sequences.s1, 'encrypt');
stage = chaotic_plane_permute(stage, material.sequences.s2, 'encrypt');
stage = block_scramble(stage, material.blockSeeds, blockSize, 'encrypt');
stage = value_diffuse(stage, material.sequences.s1, 'encrypt');

% Stage 2: dynamic RNA encoding, operation selection, and decoding.
for channel = 1:3
    stage(:, :, channel) = rna_transform( ...
        stage(:, :, channel), material.sequences, 'encrypt');
end

% Stage 3: whole-channel bit permutation and feedback diffusion.
cipherImage = bit_diffuse(stage, material.sequences.s5, 'encrypt');

keyMaterial = struct( ...
    'version', '1.0', ...
    'scheme', '4D-NDS-RNA-face-image-encryption', ...
    'plaintextHash', digestHex, ...
    'imageSize', size(faceImage), ...
    'blockSize', blockSize);
end
