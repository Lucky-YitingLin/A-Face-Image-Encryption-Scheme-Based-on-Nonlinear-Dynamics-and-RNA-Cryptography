function faceImage = decrypt_face_image(cipherImage, keyMaterial)
%DECRYPT_FACE_IMAGE Recover an RGB face region from cipher and key material.
%   FACEIMAGE = DECRYPT_FACE_IMAGE(CIPHERIMAGE, KEYMATERIAL) reverses
%   ENCRYPT_FACE_IMAGE exactly. KEYMATERIAL must be the structure returned by
%   the matching encryption call; a ciphertext by itself is insufficient
%   because the paper's key schedule depends on the plaintext hash.

requiredFields = {'version', 'scheme', 'plaintextHash', 'imageSize', 'blockSize'};
if ~isstruct(keyMaterial) || ~all(isfield(keyMaterial, requiredFields))
    error('decrypt_face_image:InvalidKeyMaterial', ...
        'keyMaterial must be the structure returned by encrypt_face_image.');
end

imageSize = double(keyMaterial.imageSize);
if numel(imageSize) ~= 3 || imageSize(3) ~= 3
    error('decrypt_face_image:InvalidKeyMaterial', ...
        'keyMaterial.imageSize must describe an RGB image.');
end

cipherImage = validate_rgb_uint8(cipherImage, keyMaterial.blockSize, 'cipherImage');
if ~isequal(size(cipherImage), imageSize)
    error('decrypt_face_image:SizeMismatch', ...
        'cipherImage dimensions must match keyMaterial.imageSize.');
end

material = derive_key_material( ...
    keyMaterial.plaintextHash, imageSize, keyMaterial.blockSize);

% Reverse stages in the exact opposite order of encryption.
stage = bit_diffuse(cipherImage, material.sequences.s5, 'decrypt');
for channel = 1:3
    stage(:, :, channel) = rna_transform( ...
        stage(:, :, channel), material.sequences, 'decrypt');
end
stage = value_diffuse(stage, material.sequences.s1, 'decrypt');
stage = block_scramble(stage, material.blockSeeds, keyMaterial.blockSize, 'decrypt');
stage = chaotic_plane_permute(stage, material.sequences.s2, 'decrypt');
faceImage = spatial_channel_permute(stage, material.sequences.s1, 'decrypt');
end
