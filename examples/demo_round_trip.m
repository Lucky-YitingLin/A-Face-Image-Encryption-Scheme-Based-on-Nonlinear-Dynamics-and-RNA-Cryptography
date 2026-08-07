%DEMO_ROUND_TRIP Encrypt and decrypt a user-supplied RGB face ROI.
%   Replace inputPath with a face crop whose height and width are divisible
%   by four. An external detector such as MTCNN can provide that crop.

projectRoot = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(projectRoot, 'src'));

inputPath = fullfile(projectRoot, 'assets', 'example-face.tiff');
plainImage = imread(inputPath);

[cipherImage, keyMaterial] = encrypt_face_image(plainImage);
recoveredImage = decrypt_face_image(cipherImage, keyMaterial);
assert(isequal(plainImage, recoveredImage), 'Round-trip recovery failed.');

figure('Name', '4D-NDS RNA face encryption demo');
subplot(1, 3, 1); imshow(plainImage); title('Face ROI');
subplot(1, 3, 2); imshow(cipherImage); title('Cipher image');
subplot(1, 3, 3); imshow(recoveredImage); title('Recovered face ROI');
