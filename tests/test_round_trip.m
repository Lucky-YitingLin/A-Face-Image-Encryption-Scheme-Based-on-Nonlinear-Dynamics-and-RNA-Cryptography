function test_round_trip()
%TEST_ROUND_TRIP Verify exact recovery and a nontrivial ciphertext result.
%   This test intentionally uses synthetic RGB bytes so it is self-contained
%   and does not depend on a bundled face data set or detector model.

projectRoot = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(projectRoot, 'src'));

rng(20250904, 'twister');
plainImage = uint8(randi([0, 255], 32, 32, 3));
[cipherImage, keyMaterial] = encrypt_face_image(plainImage, 4);
recoveredImage = decrypt_face_image(cipherImage, keyMaterial);

assert(isequal(plainImage, recoveredImage), ...
    'Decryption must recover the exact original RGB byte stream.');
assert(~isequal(plainImage, cipherImage), ...
    'Ciphertext should not equal the nonconstant plaintext fixture.');

% A second geometry guards the public blockSize parameter, not just the default.
alternateImage = uint8(randi([0, 255], 24, 40, 3));
[alternateCipher, alternateKey] = encrypt_face_image(alternateImage, 8);
assert(isequal(alternateImage, decrypt_face_image(alternateCipher, alternateKey)), ...
    'The reversible pipeline must also support a nondefault block size.');

fprintf('test_round_trip passed.\n');
end
