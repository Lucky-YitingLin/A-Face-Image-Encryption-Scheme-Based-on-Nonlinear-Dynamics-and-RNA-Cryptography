function material = derive_key_material(digestHex, imageSize, blockSize)
%DERIVE_KEY_MATERIAL Recreate all 4D-NDS sequences from a SHA-256 digest.
%   This is the paper's plaintext-dependent key schedule. The zero-key guard
%   prevents the published X(1)=key1/[2,3,4,5] initialization from entering
%   an all-zero, non-chaotic orbit when key1 mod 100 equals zero.

if ~(ischar(digestHex) || isstring(digestHex))
    error('derive_key_material:InvalidDigest', 'digestHex must be a SHA-256 hexadecimal string.');
end
digestHex = lower(char(digestHex));
if numel(digestHex) ~= 64 || any(~ismember(digestHex, ['0':'9', 'a':'f']))
    error('derive_key_material:InvalidDigest', ...
        'digestHex must contain the 64 hexadecimal characters of a SHA-256 digest.');
end
if numel(imageSize) ~= 3 || imageSize(3) ~= 3
    error('derive_key_material:InvalidSize', 'imageSize must be [height width 3].');
end

height = double(imageSize(1));
width = double(imageSize(2));
pixelCount = height * width;

% The paper indexes the 64-character hexadecimal SHA-256 representation.
% Keeping its character values also matches the historical MATLAB hash helper.
hashUnits = double(uint8(digestHex));
key1 = mod(sum(hashUnits(1:3:61)), 100);
key2 = mod(sum(hashUnits(2:3:62)), 100);
key3 = hashUnits(64) + sum(hashUnits(3:3:63)) / 10000;

% Equation (11) degenerates for key1 = 0; use the equivalent nonzero bound.
if key1 == 0
    key1 = 100;
end

initialState = key1 ./ [2, 3, 4, 5];
sequenceLength = 40 * pixelCount;
states = iterate_4d_nds(sequenceLength, initialState, key2, key3);

% Equations (23)-(24): combine the four state trajectories pairwise.
x2 = [states(1, :), states(2, :)];
y2 = [states(3, :), states(4, :)];

material.sequences = struct( ...
    's1', x2(1:8 * pixelCount), ...
    's2', x2(8 * pixelCount + 1:10 * pixelCount), ...
    's3', y2(1:8 * pixelCount), ...
    's4', y2(8 * pixelCount + 1:16 * pixelCount), ...
    's5', y2(16 * pixelCount + 1:40 * pixelCount), ...
    's6', x2(10 * pixelCount + 1:13 * pixelCount));
material.blockSeeds = [material.sequences.s1(1), material.sequences.s1(2), ...
    material.sequences.s2(1), material.sequences.s2(2)];
material.blockSize = blockSize;
end

function states = iterate_4d_nds(sequenceLength, initialState, key2, key3)
%ITERATE_4D_NDS Implement Equations (15)-(22) with a 5000-step burn-in.

diagonalMatrix = diag([0.1, -0.2, 0.4, -0.7]);
mixingMatrix = [0, 1, 1, 1; 1, 0, 1, 1; 1, 1, 0, 1; 1, 1, 1, 0];
systemMatrix = mixingMatrix * diagonalMatrix / mixingMatrix;
antiControlGain = 1 + key2;
denominatorGain = 1 + key3;
burnIn = 5000;

trajectory = zeros(4, sequenceLength + burnIn + 1);
trajectory(:, 1) = initialState(:);
for index = 1:(sequenceLength + burnIn)
    previous = trajectory(:, index);
    nonlinearTerm = sin(2 * pi * previous) ./ (1 + denominatorGain * previous .^ 2);
    trajectory(:, index + 1) = systemMatrix * previous + antiControlGain * nonlinearTerm;
end
states = trajectory(:, burnIn + 2:end);
end
